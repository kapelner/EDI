#!/usr/bin/env python3
"""Static gate: R/EDI/src parallel regions stay R-free and exception-safe; no raw ownership.

v1.1.0-TODO-275 (R/package_metadata/new_feature_plans/v1_1_0/cpp_thread_and_memory_safety_lint.md),
Phase 2 method per DECISION-v1.1.0-TODO-275 (owner, 2026-11-29): text name resolution.

R's API is single-threaded: allocating an R object, Rcpp::stop / warning, printing, R's RNG,
an R callback or a user interrupt check from an OpenMP worker can corrupt R's heap or garbage
collector. A C++ exception that leaves an OpenMP region calls std::terminate and kills R with
no message. Neither is caught by the compiler, so this script looks for them.

Rules:
  r-api-in-omp     an unsafe R API use written inside an OpenMP region          (never allowlistable)
  throw-in-omp     `throw` or `.at(` inside a region, outside a try block that
                   catches `...` or std::exception within the same region       (allowlistable)
  r-api-via-call   a function called from a region (followed by name, through
                   any depth of calls in R/EDI/src) uses the unsafe R API       (allowlistable)
                   A function whose R API use follows `if (omp_get_level() > 0) return;`
                   is safe. omp_in_parallel() / omp_get_thread_num() guards are not:
                   GCC terminates on an exception escaping a serialized region too, and
                   the master thread is inside an active one.
  throw-via-call   a function called from a region throws, and neither it nor
                   the call site catches the exception                           (allowlistable)
  raw-alloc        new / delete / malloc / calloc / realloc / free / R_Calloc /
                   R_Realloc / R_Free anywhere in R/EDI/src                     (allowlistable)

Phase 2 limits (text resolution, by design): calls are matched to definitions by name and
argument count, so an overload or a same-named function elsewhere can give a false positive
(allowlist it with a reason) and calls through function pointers, virtual dispatch, functors
and template parameters are not followed. Only the R build's view of the source is read:
`#ifdef EDI_CORE_ONLY` branches are skipped. Rmath functions (R::pnorm, Rf_dnorm4, ...) and
R's numeric constants (R_NaN, R_PosInf, ISNAN, ...) are thread-safe and are not flagged;
R's RNG (R::runif, unif_rand, ...) is.

Allowlist: scripts/check_cpp_safety_allowlist.csv, columns file,rule,match,reason, the same
semantics as check_thread_determinism_allowlist.csv: `match` is a substring of the reported
text (source line, or for *-via-call the call chain), every entry needs a reason, and an
entry that matches nothing fails the check.

Usage: check_cpp_safety.py [SRC_DIR] [--allowlist PATH] [--verbose]
Exit status 0 = clean, 1 = violations or allowlist errors.
"""
import argparse
import bisect
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check_thread_determinism import collapse, iter_sources, logical_pragmas, strip  # noqa: E402
import check_thread_determinism as _ctd  # noqa: E402

ALWAYS_BANNED = {"r-api-in-omp"}
ALLOWLISTABLE = {"throw-in-omp", "r-api-via-call", "throw-via-call", "raw-alloc"}
MAX_DEPTH = 25

# ---------------------------------------------------------------------------------------------
# What counts as unsafe R API use.
R_TYPES = (
    "NumericVector", "IntegerVector", "LogicalVector", "CharacterVector", "StringVector",
    "ComplexVector", "RawVector", "GenericVector", "ExpressionVector",
    "NumericMatrix", "IntegerMatrix", "LogicalMatrix", "CharacterMatrix", "StringMatrix",
    "List", "DataFrame", "Function", "Environment", "RObject", "XPtr", "S4", "Language",
    "Formula", "Shield", "Armor", "Rcpp_precious_preserve", "Rcpp_precious_remove",
)
R_CALLS = (
    "stop", "warning", "Rcout", "Rcerr", "wrap", "checkUserInterrupt", "Rprintf", "REprintf",
    "Rvprintf", "REvprintf", "R_CheckUserInterrupt", "R_alloc", "R_PreserveObject",
    "R_ReleaseObject", "GetRNGstate", "PutRNGstate", "unif_rand", "norm_rand", "exp_rand",
    "R_unif_index", "PROTECT", "UNPROTECT", "PROTECT_WITH_INDEX", "REPROTECT",
    "SET_VECTOR_ELT", "SET_STRING_ELT", "SETCAR", "SETCDR", "SET_TAG", "mkChar", "mkString",
    "allocVector", "allocMatrix", "allocList", "lang1", "lang2", "lang3", "lang4", "eval",
    "install", "duplicate", "ScalarReal", "ScalarInteger", "ScalarLogical", "ScalarString",
    "coerceVector", "setAttrib", "getAttrib", "findVar", "findFun", "error", "errorcall",
    "warningcall", "R_tryEval", "R_ToplevelExec", "R_ParseVector", "R_do_slot",
)
# Rf_ prefixed forms of the above (Rf_allocVector, Rf_error, ...): any Rf_ name in R_CALLS.
RNG_FUNS = ("runif", "rnorm", "rbinom", "rpois", "rexp", "rgamma", "rbeta", "rchisq", "rt",
            "rcauchy", "rweibull", "rlogis", "rlnorm", "rgeom", "rhyper", "rnbinom", "rmultinom",
            "rsignrank", "rwilcox", "rf", "sample")
UNSAFE_UNQUALIFIED_OK = {  # names that are R API only when qualified by Rcpp:: / R:: / ::
    "stop", "warning", "wrap", "error", "eval", "install", "duplicate", "Function", "List",
    "Environment", "Language", "Formula", "Shield", "Armor", "S4", "sample", "runif", "rnorm",
    "rbinom", "rpois", "rexp", "rgamma", "rbeta", "rchisq", "rt", "rcauchy", "rweibull", "rlogis",
    "rlnorm", "rgeom", "rhyper", "rnbinom", "rmultinom", "rsignrank", "rwilcox", "rf",
    "getAttrib", "setAttrib", "lang1", "lang2", "lang3", "lang4",
}
# Names that are R API even without a qualifier (distinctive enough not to be EDI's own).
DISTINCT = (set(R_TYPES) | set(R_CALLS)) - UNSAFE_UNQUALIFIED_OK
ALL_NAMES = set(R_TYPES) | set(R_CALLS) | set(RNG_FUNS)
NAME_RE = re.compile(r"\b(?:Rf_)?(" + "|".join(sorted(ALL_NAMES, key=len, reverse=True)) + r")\b")
QUAL_RE = re.compile(r"((?:[A-Za-z_]\w*\s*::\s*)*)(::)?\s*$")

KEYWORDS = {
    "if", "for", "while", "switch", "catch", "return", "sizeof", "alignof", "decltype",
    "static_cast", "dynamic_cast", "reinterpret_cast", "const_cast", "throw", "new", "delete",
    "do", "else", "case", "default", "typeid", "noexcept", "static_assert", "alignas", "defined",
    "operator", "template", "typename", "using", "namespace", "struct", "class", "union", "enum",
    "void", "int", "double", "float", "char", "bool", "long", "short", "unsigned", "signed",
    "auto", "const", "volatile", "constexpr", "inline", "static", "extern", "virtual",
    "explicit", "friend", "mutable", "register", "thread_local", "try", "goto", "break",
    "continue", "asm", "__attribute__", "_Pragma", "EDI_PRAGMA",
}
SKIP_QUALIFIERS = {"std", "Eigen", "boost", "Rcpp", "R", "arma", "internal", "numext"}

CALL_RE = re.compile(r"(?<![\w])((?:[A-Za-z_]\w*\s*::\s*)*)([A-Za-z_]\w*)\s*(?:<[^;(){}<>]*(?:<[^;(){}<>]*>[^;(){}<>]*)*>)?\s*\(")
THROW_RE = re.compile(r"\bthrow\b(?!\s*\(\s*\))|\.\s*at\s*\(")
TRY_RE = re.compile(r"\btry\s*\{")
CATCH_RE = re.compile(r"\s*catch\s*\(([^)]*)\)\s*\{")
REGION_WORDS = {"parallel", "for", "task", "taskloop", "sections"}

ALLOC_RULES = [
    (re.compile(r"(?<![\w.>])new\b(?!\s*\()"), "raw `new`: own it with std::unique_ptr / a container (release() into an XPtr)"),
    (re.compile(r"(?<![\w.>=])(?<!=\s)delete\b(?!\s*;)"), "raw `delete`: let a std::unique_ptr / container own the memory"),
    (re.compile(r"(?<![\w.>])(?:std\s*::\s*)?(?:malloc|calloc|realloc|free)\s*\("), "C allocation: use std::vector / std::unique_ptr"),
    (re.compile(r"\b(?:R_Calloc|R_Realloc|R_Free|Calloc|Realloc)\s*\("), "R C-level allocation: use std::vector / std::unique_ptr"),
]


# ---------------------------------------------------------------------------------------------
# Source preparation.
def skip_core_only(code):
    """Blank `#ifdef EDI_CORE_ONLY` / `#if defined(EDI_CORE_ONLY)` branches (not compiled in the
    R build), keeping their `#else` branches. Line count is preserved."""
    out, stack = [], []  # stack of [kind, active]; kind 'core' for the EDI_CORE_ONLY if
    for line in code:
        m = re.match(r"\s*#\s*(if|ifdef|ifndef|elif|else|endif)\b(.*)", line)
        if m:
            d, rest = m.group(1), m.group(2)
            if d in ("if", "ifdef", "ifndef"):
                core_true = (d == "ifdef" and re.match(r"\s*EDI_CORE_ONLY\b", rest)) or \
                            (d == "if" and re.match(r"\s*defined\s*\(?\s*EDI_CORE_ONLY\s*\)?\s*$", rest))
                stack.append(["core" if core_true else "other", not core_true])
            elif d in ("else", "elif") and stack and stack[-1][0] == "core":
                stack[-1][1] = True
            elif d == "endif" and stack:
                stack.pop()
            out.append("")
            continue
        active = all(a for k, a in stack if k == "core")
        out.append(line if active else "")
    return out


class Source:
    def __init__(self, path, rel):
        with open(path, encoding="utf-8", errors="replace") as fh:
            raw = fh.read()
        self.rel = rel
        self.display = strip(raw, keep_strings=True).split("\n")
        code = skip_core_only(strip(raw, keep_strings=False).split("\n"))
        self.lines = code
        self.text = "\n".join(code)
        self.line_starts = [0]
        for ln in code:
            self.line_starts.append(self.line_starts[-1] + len(ln) + 1)

    def line_of(self, pos):
        return bisect.bisect_right(self.line_starts, pos)  # 1-based

    def show(self, line):
        return collapse(self.display[line - 1]) if 0 < line <= len(self.display) else ""


def match_brace(text, i):
    """i at '{' (or '('); return index of the matching closer."""
    open_c = text[i]
    close_c = {"{": "}", "(": ")", "[": "]"}[open_c]
    depth = 0
    for k in range(i, len(text)):
        c = text[k]
        if c == open_c:
            depth += 1
        elif c == close_c:
            depth -= 1
            if depth == 0:
                return k
    return len(text) - 1


def statement_end(text, i):
    """End index (inclusive) of the statement starting at or after i: a brace block, a
    for/while/if statement with its body, or a simple statement up to ';'."""
    n = len(text)
    while i < n and text[i].isspace():
        i += 1
    if i >= n:
        return n - 1
    if text[i] == "{":
        return match_brace(text, i)
    m = re.match(r"(for|while|if|switch)\b\s*", text[i:])
    if m:
        p = i + m.end()
        if p < n and text[p] == "(":
            close = match_brace(text, p)
            end = statement_end(text, close + 1)
            if m.group(1) == "if":
                e = re.match(r"\s*else\b", text[end + 1:])
                if e:
                    end = statement_end(text, end + 1 + e.end())
            return end
    m = re.match(r"do\b", text[i:])
    if m:
        end = statement_end(text, i + 2)
        semi = text.find(";", end)
        return semi if semi >= 0 else n - 1
    if text.startswith("#", i):  # a pragma line: skip it
        nl = text.find("\n", i)
        return statement_end(text, nl + 1 if nl >= 0 else n)
    depth = 0
    for k in range(i, n):
        c = text[k]
        if c in "({[":
            depth += 1
        elif c in ")}]":
            depth -= 1
        elif c == ";" and depth <= 0:
            return k
    return n - 1


def regions(src):
    """Outermost OpenMP region bodies: list of (pragma_line, start, end) offsets."""
    out = []
    for idx, pragma in logical_pragmas(src.lines):
        if not re.match(r"omp\b", pragma):
            continue
        words = set(re.findall(r"[a-z_]+", pragma.split("(")[0]))
        if not (words & REGION_WORDS):
            continue
        if "simd" in words and not (words & (REGION_WORDS - {"for"})) and "for" in words and "parallel" not in words:
            pass  # `omp for simd` is still a worksharing loop: keep it
        if words == {"omp", "simd"} or (words <= {"omp", "simd", "declare"}):
            continue
        # the body starts on the line after the pragma (continuations included)
        j = idx
        while src.lines[j].rstrip().endswith("\\") and j + 1 < len(src.lines):
            j += 1
        start = src.line_starts[j + 1] if j + 1 < len(src.line_starts) else len(src.text)
        end = statement_end(src.text, start)
        out.append((idx + 1, start, end))
    out.sort(key=lambda r: (r[1], -r[2]))
    outer = []
    for r in out:
        if outer and r[1] >= outer[-1][1] and r[2] <= outer[-1][2]:
            continue
        outer.append(r)
    return outer


def try_spans(text, start, end):
    """(block_start, block_end) of try blocks in [start, end] whose catch clauses include
    `...` or std::exception (these catch Rcpp, Eigen and std exceptions)."""
    spans = []
    for m in TRY_RE.finditer(text, start, end):
        b = m.end() - 1
        e = match_brace(text, b)
        k, catches_all = e + 1, False
        while True:
            c = CATCH_RE.match(text, k)
            if not c:
                break
            arg = c.group(1)
            if "..." in arg or re.search(r"\bstd\s*::\s*exception\b|\bexception\s*&", arg):
                catches_all = True
            k = match_brace(text, c.end() - 1) + 1
        if catches_all:
            spans.append((b, e))
    return spans


def inside(pos, spans):
    return any(a < pos < b for a, b in spans)


LEVEL_GUARD_RE = re.compile(r"\bif\s*\(\s*omp_get_level\s*\(\s*\)\s*(?:>\s*0|!=\s*0|>=\s*1)\s*\)\s*return\b")


def r_api_uses(src, start, end):
    """(pos, token) of unsafe R API uses in text[start:end]. A use after an
    `if (omp_get_level() > 0) return` guard in the same span is safe: it runs only outside
    every OpenMP region. (omp_in_parallel() and omp_get_thread_num() guards are NOT enough:
    a serialized region, and the master thread inside an active one, still reach R.)"""
    out = []
    g = LEVEL_GUARD_RE.search(src.text, start, end + 1)
    guard_pos = g.start() if g else None
    for m in NAME_RE.finditer(src.text, start, end + 1):
        if guard_pos is not None and m.start() > guard_pos:
            break
        name = m.group(1)
        before = src.text[max(0, m.start() - 80):m.start()]
        b = before.rstrip()
        if b.endswith(".") or b.endswith("->"):
            continue  # a member: rng.unif_rand(), obj.stop()
        q = QUAL_RE.search(before)
        quals = re.sub(r"\s+", "", q.group(1)) if q else ""
        is_global = bool(q and q.group(2)) or (quals == "" and b.endswith("::"))
        rf = src.text.startswith("Rf_", m.start())
        if quals:
            head = quals.split("::")[0]
            if head not in ("Rcpp", "R") and not quals.endswith("Rcpp::"):
                continue  # another namespace's function of the same name
            if head == "R" and name not in RNG_FUNS:
                continue  # R:: is Rmath: thread-safe except the RNG
        elif not rf and not is_global:
            if name not in DISTINCT:
                continue  # unqualified stop/warning/List/... are too generic to be R's
        if name in RNG_FUNS and not (quals or rf or is_global):
            continue
        after = src.text[m.end():m.end() + 3]
        if name in R_CALLS and name not in ("Rcout", "Rcerr") and not re.match(r"\s*[(<]", after) \
                and name not in R_TYPES:
            continue  # a name, not a call
        out.append((m.start(), ("Rf_" if rf else "") + (quals or "") + name))
    return out


def throws(src, start, end):
    guarded = try_spans(src.text, start, end)
    return [(m.start(), collapse(m.group(0))) for m in THROW_RE.finditer(src.text, start, end + 1)
            if not inside(m.start(), guarded)]


def count_args(text, open_paren):
    close = match_brace(text, open_paren)
    inner = text[open_paren + 1:close]
    if not inner.strip():
        return 0, close
    depth, n = 0, 1
    for c in inner:
        if c in "([{<":
            depth += 1 if c != "<" else 0
        if c in "([{":
            pass
        if c in ")]}":
            depth -= 1
        elif c == "," and depth == 0:
            n += 1
    # recount with proper nesting
    depth, n = 0, 1
    for c in inner:
        if c in "([{":
            depth += 1
        elif c in ")]}":
            depth -= 1
        elif c == "," and depth == 0:
            n += 1
    return n, close


# ---------------------------------------------------------------------------------------------
# Function definitions, by name.
class Def:
    __slots__ = ("name", "src", "start", "end", "min_args", "max_args", "line")

    def __init__(self, name, src, start, end, min_args, max_args):
        self.name, self.src, self.start, self.end = name, src, start, end
        self.min_args, self.max_args = min_args, max_args
        self.line = src.line_of(start)


def param_counts(params):
    params = params.strip()
    if not params or params == "void":
        return 0, 0
    if "..." in params:
        return 0, 10 ** 6
    parts, depth, cur = [], 0, ""
    for c in params:
        if c in "([{<":
            depth += 1
        elif c in ")]}>":
            depth -= 1
        if c == "," and depth == 0:
            parts.append(cur); cur = ""
        else:
            cur += c
    parts.append(cur)
    required = sum(1 for p in parts if "=" not in p)
    return required, len(parts)


HEADER_FN_RE = re.compile(r"(?:^|[\s*&:~>])(~?[A-Za-z_]\w*)\s*\(")


def find_defs(src, defs):
    text = src.text
    stack = []  # block kinds: 'scope' (namespace/class/extern) or 'body'
    last = 0    # start of the current header (after the previous ; { or })
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if c == "#":  # preprocessor line: not part of any header
            nl = text.find("\n", i)
            i = nl + 1 if nl >= 0 else n
            last = i
            continue
        if c == ";":
            last = i + 1
        elif c == "}":
            if stack:
                stack.pop()
            last = i + 1
        elif c == "{":
            header = text[last:i]
            in_scope = all(k == "scope" for k in stack)
            kind = "body"
            if in_scope:
                h = header.strip()
                if re.search(r"\b(namespace|class|struct|union|enum)\b", h) and "(" not in h.split("{")[0].split(":")[0] \
                        or re.match(r"extern\b", h):
                    kind = "scope"
                else:
                    fm = None
                    for cand in HEADER_FN_RE.finditer(h):
                        if cand.group(1).lstrip("~") not in KEYWORDS:
                            fm = cand
                            break
                    if fm and "=" not in h[:fm.start()].replace("==", "").replace("operator=", ""):
                        p_open = fm.end() - 1
                        p_close = match_brace(h, p_open)
                        rest = h[p_close + 1:]
                        # trailing qualifiers / ctor init list / trailing return type only
                        if re.match(r"\s*(const|noexcept(\s*\([^)]*\))?|override|final|volatile|&|&&|->[^{]*|:[^{]*|\s)*$", rest):
                            end = match_brace(text, i)
                            mn, mx = param_counts(h[p_open + 1:p_close])
                            defs.setdefault(fm.group(1).lstrip("~"), []).append(Def(fm.group(1).lstrip("~"), src, i, end, mn, mx))
            stack.append(kind)
            last = i + 1
        i += 1


def calls_in(src, start, end):
    """(pos, name, nargs) of calls in text[start:end], skipping std/Eigen/Rcpp-qualified ones."""
    out = []
    text = src.text
    for m in CALL_RE.finditer(text, start, end + 1):
        name = m.group(2)
        if name in KEYWORDS:
            continue
        quals = re.sub(r"\s+", "", m.group(1))
        if quals and quals.split("::")[0] in SKIP_QUALIFIERS:
            continue
        p = m.end() - 1
        nargs, _ = count_args(text, p)
        out.append((m.start(2), name, nargs))
    return out


# ---------------------------------------------------------------------------------------------
class Analyzer:
    def __init__(self, sources):
        self.defs = {}
        for s in sources:
            find_defs(s, self.defs)
        self.memo = {}

    def resolve(self, name, nargs):
        return [d for d in self.defs.get(name, []) if d.min_args <= nargs <= d.max_args]

    def witness(self, d, kind, stack):
        """First (chain, src, pos, token) by which def `d` reaches `kind` ('r' or 'throw')."""
        key = (id(d), kind)
        if key in self.memo:
            return self.memo[key]
        if len(stack) > MAX_DEPTH or key in stack:
            return None
        stack = stack | {key}
        found = None
        if kind == "r":
            uses = r_api_uses(d.src, d.start, d.end)
            if uses:
                found = ([d], d.src, uses[0][0], uses[0][1])
        else:
            t = throws(d.src, d.start, d.end)
            if t:
                found = ([d], d.src, t[0][0], t[0][1])
        if found is None:
            guarded = try_spans(d.src.text, d.start, d.end) if kind == "throw" else []
            for pos, name, nargs in calls_in(d.src, d.start + 1, d.end):
                if kind == "throw" and inside(pos, guarded):
                    continue
                for callee in self.resolve(name, nargs):
                    if callee is d:
                        continue
                    w = self.witness(callee, kind, stack)
                    if w:
                        found = ([d] + w[0], w[1], w[2], w[3])
                        break
                if found:
                    break
        self.memo[key] = found
        return found


def chain_text(chain, src, pos, token):
    names = " -> ".join("%s()" % d.name for d in chain)
    return "%s: `%s` at %s:%d" % (names, token, src.rel, src.line_of(pos))


def scan(sources):
    an = Analyzer(sources)
    hits = []  # (file, line, rule, text, msg)
    for s in sources:
        for k, line in enumerate(s.lines):
            for rx, msg in ALLOC_RULES:
                if rx.search(line):
                    hits.append((s.rel, k + 1, "raw-alloc", s.show(k + 1), msg))
        for pline, start, end in regions(s):
            for pos, tok in r_api_uses(s, start, end):
                ln = s.line_of(pos)
                hits.append((s.rel, ln, "r-api-in-omp", s.show(ln),
                             "`%s` inside the OpenMP region at line %d: R's API is single-threaded" % (tok, pline)))
            for pos, tok in throws(s, start, end):
                ln = s.line_of(pos)
                hits.append((s.rel, ln, "throw-in-omp", s.show(ln),
                             "`%s` inside the OpenMP region at line %d with no try/catch(...) in the region: "
                             "an escaping exception calls std::terminate" % (tok, pline)))
            guarded = try_spans(s.text, start, end)
            seen = set()
            for pos, name, nargs in calls_in(s, start, end):
                for kind in ("r", "throw"):
                    if kind == "throw" and inside(pos, guarded):
                        continue
                    if (name, kind) in seen:
                        continue
                    for callee in an.resolve(name, nargs):
                        w = an.witness(callee, kind, frozenset())
                        if w:
                            seen.add((name, kind))
                            ln = s.line_of(pos)
                            text = chain_text(*w)
                            if kind == "r":
                                hits.append((s.rel, ln, "r-api-via-call", text,
                                             "called from the OpenMP region at line %d; reaches R's API" % pline))
                            else:
                                hits.append((s.rel, ln, "throw-via-call", text,
                                             "called from the OpenMP region at line %d outside a try/catch(...); "
                                             "an escaping exception calls std::terminate" % pline))
                            break
    return hits


def load_allowlist(path):
    old_always, old_allow = _ctd.ALWAYS_BANNED, _ctd.ALLOWLISTABLE
    _ctd.ALWAYS_BANNED, _ctd.ALLOWLISTABLE = ALWAYS_BANNED, ALLOWLISTABLE
    try:
        return _ctd.load_allowlist(path)
    finally:
        _ctd.ALWAYS_BANNED, _ctd.ALLOWLISTABLE = old_always, old_allow


def main(argv=None):
    here = os.path.dirname(os.path.abspath(__file__))
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("src_dir", nargs="?", default=os.path.join(here, "..", "R", "EDI", "src"))
    ap.add_argument("--allowlist", default=os.path.join(here, "check_cpp_safety_allowlist.csv"))
    ap.add_argument("--verbose", action="store_true", help="also print allowlisted hits")
    args = ap.parse_args(argv)

    entries, errors = load_allowlist(args.allowlist)
    sources = [Source(p, r) for p, r in iter_sources(args.src_dir)]
    violations, allowed = [], 0
    for hit in scan(sources):
        f, line, rule, text, msg = hit
        entry = next((e for e in entries if e["file"] == f and e["rule"] == rule and e["match"] in collapse(text)), None)
        if entry is not None and rule in ALLOWLISTABLE:
            entry["used"] = True
            allowed += 1
            if args.verbose:
                print("allowed %s:%d: [%s] %s" % (f, line, rule, text))
        else:
            violations.append(hit)
    for e in entries:
        if not e["used"]:
            errors.append("allowlist row %d (%s %s %r) matches nothing: remove the stale entry"
                          % (e["row"], e["file"], e["rule"], e["match"]))
    for f, line, rule, text, msg in violations:
        print("%s:%d: [%s] %s\n    %s" % (f, line, rule, msg, text), file=sys.stderr)
    for err in errors:
        print("allowlist: " + err, file=sys.stderr)
    if violations or errors:
        print("check_cpp_safety: FAILED (%d violation(s), %d allowlist error(s)). "
              "Allowlistable rules (%s) go in %s with a reason."
              % (len(violations), len(errors), ", ".join(sorted(ALLOWLISTABLE)), args.allowlist), file=sys.stderr)
        return 1
    print("check_cpp_safety: OK (%d allowlisted hit(s))." % allowed)
    return 0


if __name__ == "__main__":
    sys.exit(main())
