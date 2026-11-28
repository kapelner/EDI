"""Class-architecture audit (weekly): inheritance, components, Pattern-1 mixins and overrides.

Owner request 2026-11-26 (v1.1.0-TODO-272). Plan:
R/package_metadata/new_feature_plans/v1_1_0/class_architecture_audit.md.

Why: two bugs that cost real time had an architectural shape no test saw. A class redefined its
randomization statistic but inherited a bootstrap-worker hook that computed a different one (the
2026-10-12 KK Wilcox bug); and the 2026-09-19 wiring bugs showed the class tree's composition grows
faster than anyone reviews it by hand. The pre-push structural tests catch BROKEN wiring; this audit
reports structure that works today but could be simpler, and override patterns that have bitten.

Stage 1 (no Claude): class_architecture_export.R loads the INSTALLED EDI (the prepare stage installs
it from the commit) and writes the class graph to <work>/graph.json: each class's parent, resolved
components and the methods defined on its own level (origin own / component, body, calls).
Stage 2 (no Claude): the checks below turn the graph into candidates, each with a stable id
`arch-<12 hex>` from (check, classes, methods), so line moves do not change it.
Stage 3 (Sonnet, batches of 8): one verdict per candidate with no verdict yet and not dismissed:
`intentional`, `refactor` (target, methods that move, classes affected, tests) or `bug`. A bug
verdict needs a testthat test that fails on the current code; the finish stage (EDI installed) runs
it and keeps the bug only if it fails as claimed, else the verdict becomes a refactor suspicion.
Stage 3b (Opus, one subtree per run, 1/6 rotation by week): the subtree's graph, at most 2
restructurings with the same refactor fields.

Checks (thresholds in R/package_metadata/audits/class_architecture_rules.json):
- paired-rule (mechanical): a class redefines a statistic method of a hand-kept coupled pair
  (R/EDI/tests/testthat/class_architecture_paired_overrides.csv, also gated in pre-push by
  test-class-architecture-paired-overrides.R) and inherits a coupled method that does not call it.
- mined-pair: two methods overridden together by >= 90% of the classes that override either; a
  class that overrides one and inherits the other (and the inherited one does not call the first).
- pull-up: one method body defined on >= 2 classes but not on their lowest common ancestor.
- redundant-override: a class redefines a method with exactly the body it already inherits.
- noop-override: an override whose body is only super$<same>(<same arguments>).
- defeat-parent: a method that >= 90% of a class's (>= 3) direct children override.
- stop-override: overrides that are only stop(...), grouped by method: a capability refused by
  stop() instead of a supports_* hook.
- thin-abstract: an *Abstract* class with no children (dead) or one (collapse candidate).
- deep-chain: inheritance deeper than max_depth, grouped by the ancestor at that depth.
- component-set: the same component set declared by >= 4 classes that do not already share a
  factory helper (like define_incidence_likelihood_class()).
- large-class: more own (non-component) methods than the threshold.
- mixin hygiene: a Pattern-1 mixin spliced into one class only (candidate); contract entries no
  method uses, private$ members used but not in the contract, and EDI_MIXIN_ALLOWED_COLLISIONS
  entries that no longer collide (mechanical).
Frozen legacy IVWC classes are never candidates (they are kept unchanged and never published).

Report: one issue (label `audit-class-architecture`): bug and refactor verdicts and subtree
proposals as decisions (`class-architecture-d<hex>`, dismissed in
R/package_metadata/audits/DISMISSED_DECISIONS.md), mechanical findings, and the graph's change since
the last run. Nothing is edited; no PR. State on audit-notes: class-architecture/verdicts.json,
subtree_proposals.json, graph_summary.json, manifest.json. When no R code under R/EDI/R changed
since the last run (scripts/significant_changes.py) and nothing waits for a verdict, the Claude
stage is skipped. Stdlib only.
"""
import csv
import json
import os
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).resolve()
if str(HERE.parents[1]) not in sys.path:   # a local or CLI run: make audit_common importable
    sys.path.insert(0, str(HERE.parents[1]))
import audit_common as ac  # noqa: E402

SPEC = {
    "name": "class-architecture",
    "title": "Class architecture audit",
    "report": "issue",
    "claude": True,
    "model": ac.SONNET,
    "batch_size": 8,
    "cycle_weeks": 1,      # units() returns only candidates waiting for a verdict (+ one subtree)
    "max_batches": 8,      # at most 64 candidates a run; the rest wait, highest priority first
    "tools": "Read,Glob,Grep",
    "max_turns": 60,
}

EXPORT_R = str(HERE.parent / "class_architecture_export.R")
RULES_FILE = "R/package_metadata/audits/class_architecture_rules.json"
PAIRS_FILE = "R/EDI/tests/testthat/class_architecture_paired_overrides.csv"
RDIR = "R/EDI/R"
VERDICTS = ("intentional", "refactor", "bug")
MAX_SUBTREE_PROPOSALS = 2
CLASS_DEF = re.compile(r"^([A-Za-z]\w*)\s*(?:=|<-)\s*((?:R6::)?R6Class|define_\w+_class)\s*\(", re.M)
SUBTREE_PREFIX = "subtree-"
# A stop() whose message says the method must be implemented is an abstract-method contract, not a refused
# capability (2026-11-26 local run: `stop(class(self)[1], " must implement get_estimand_type().")`).
ABSTRACT_STOP = re.compile(r"must\s+(?:be\s+)?implement|not\s+implemented\s+in\s+(?:the\s+)?(?:abstract|base)|abstract\s+method",
                           re.I)
# A class or mixin list that components are built from (contracts_mixins.R `source_name = "X"`, or
# `inference_component_source_parts(X)`): not dead even with no subclass, and reused through the component.
COMPONENT_SOURCE = re.compile(r'source_name\s*=\s*"(\w+)"|inference_component_source_parts\(\s*(\w+)')
NOT_A_SPLICE = ("contracts_mixins.R", "inference_class_registry.R")

CHECK_TITLES = {
    "mined-pair": "Coupled overrides (mined)",
    "pull-up": "Pull-up candidate",
    "redundant-override": "Redundant override",
    "noop-override": "No-op override",
    "defeat-parent": "Parent method almost always overridden",
    "stop-override": "Capability refused with stop()",
    "thin-abstract": "Thin abstract class",
    "deep-chain": "Deep inheritance chain",
    "component-set": "Repeated component set",
    "large-class": "Large class",
    "single-host-mixin": "Single-host mixin",
}
# Lower runs first when a run is capped: the checks closest to the bugs that happened go first.
CHECK_PRIORITY = {"mined-pair": 0, "redundant-override": 1, "noop-override": 1, "stop-override": 2,
                  "pull-up": 3, "defeat-parent": 3, "single-host-mixin": 4, "component-set": 4,
                  "thin-abstract": 5, "deep-chain": 6, "large-class": 6}


# ---------------------------------------------------------------- inputs

def load_rules(repo):
    p = Path(repo) / RULES_FILE
    rules = json.loads(p.read_text())
    rules.setdefault("thresholds", {})
    return rules


def load_pairs(repo):
    p = Path(repo) / PAIRS_FILE
    if not p.is_file():
        return []
    with open(p, newline="") as f:
        rows = list(csv.DictReader(f))
    out = []
    for r in rows:
        helpers = [h.strip() for h in (r.get("delegate_helpers") or "").split(";") if h.strip()]
        out.append({"statistic": r["statistic_method"].strip(), "coupled": r["coupled_method"].strip(),
                    "helpers": helpers, "source": (r.get("source") or "").strip()})
    return out


def run_export(repo, out_json, timeout=900):
    r = subprocess.run(["Rscript", EXPORT_R, str(out_json)], cwd=repo, capture_output=True, text=True,
                       timeout=timeout)
    if r.returncode or not Path(out_json).is_file():
        raise RuntimeError("class_architecture_export.R failed: " + (r.stderr or r.stdout).strip()[-600:])
    return json.loads(Path(out_json).read_text())


def source_index(repo):
    """class -> {"file", "line", "factory", "end"} from the R sources (the generators carry no srcref),
    plus file -> [(line, class)] to place a line inside a class definition."""
    idx, by_file = {}, {}
    for p in sorted((Path(repo) / RDIR).glob("*.R")):
        text = p.read_text(encoding="utf-8", errors="replace")
        rel = f"{RDIR}/{p.name}"
        defs = []
        for m in CLASS_DEF.finditer(text):
            line = text.count("\n", 0, m.start()) + 1
            defs.append((line, m.group(1), m.group(2)))
        nlines = text.count("\n") + 1
        for i, (line, cls, fac) in enumerate(defs):
            end = defs[i + 1][0] - 1 if i + 1 < len(defs) else nlines
            idx.setdefault(cls, {"file": rel, "line": line, "factory": fac, "end": end})
        by_file[rel] = [(line, cls) for line, cls, _ in defs]
    return idx, by_file


def method_line(repo, src, cls, method, cache):
    """Line of `method = function` inside the class's definition (its own level), or None."""
    s = src.get(cls)
    if not s:
        return None
    lines = cache.get(s["file"])
    if lines is None:
        lines = cache[s["file"]] = (Path(repo) / s["file"]).read_text(errors="replace").splitlines()
    pat = re.compile(r"^\s*`?" + re.escape(method) + r"`?\s*=\s*function\b")
    for i in range(s["line"] - 1, min(s["end"], len(lines))):
        if pat.match(lines[i]):
            return i + 1
    return None


# ---------------------------------------------------------------- the graph

class Graph:
    def __init__(self, data, repo=".", rules=None):
        self.data = data
        self.repo = repo
        self.rules = rules or {"thresholds": {}}
        self.classes = data.get("classes") or {}
        self.texts = data.get("texts") or {}
        self.children = defaultdict(list)
        for c, info in self.classes.items():
            p = info.get("parent")
            if p in self.classes:
                self.children[p].append(c)
        for v in self.children.values():
            v.sort()
        self.ignored = set(self.rules.get("ignore_methods") or [])
        frozen = self.rules.get("frozen_class_pattern")
        self.frozen_re = re.compile(frozen) if frozen else None
        self.src, self.src_by_file = source_index(repo) if Path(repo, RDIR).is_dir() else ({}, {})
        self.component_sources = set()
        for rel in self.src_by_file:
            for m in COMPONENT_SOURCE.finditer((Path(repo) / rel).read_text(errors="replace")):
                self.component_sources.add(m.group(1) or m.group(2))
        self._line_cache = {}

    # -- structure
    def parent(self, c):
        p = self.classes.get(c, {}).get("parent")
        return p if p in self.classes else None

    def ancestors(self, c):
        out, p = [], self.parent(c)
        while p is not None and p not in out:
            out.append(p)
            p = self.parent(p)
        return out

    def chain(self, c):
        return [c] + self.ancestors(c)

    def depth(self, c):
        return len(self.ancestors(c))

    def descendants(self, c):
        out, todo = [], list(self.children.get(c, []))
        while todo:
            x = todo.pop()
            out.append(x)
            todo.extend(self.children.get(x, []))
        return sorted(out)

    def lca(self, cs):
        cs = list(cs)
        common = None
        for c in cs:
            ch = self.chain(c)
            common = ch if common is None else [x for x in common if x in set(ch)]
        return common[0] if common else None

    def frozen(self, c):
        return bool(self.frozen_re and self.frozen_re.search(c))

    # -- methods
    def own(self, c):
        """{(slot, name): info} for the methods defined on c's own level (info has the text's fields)."""
        out = {}
        for slot in ("public", "private"):
            for m, info in ((self.classes.get(c, {}).get("methods") or {}).get(slot) or {}).items():
                if m in self.ignored:
                    continue
                t = self.texts.get(info.get("text"), {})
                out[(slot, m)] = {**t, **info, "text_id": info.get("text")}
        return out

    def nearest(self, c, key):
        """(class that defines `key` nearest to c, info) or (None, None)."""
        for x in self.chain(c):
            info = self.own(x).get(key)
            if info is not None:
                return x, info
        return None, None

    def calls(self, info):
        return set(_aslist(info.get("calls"))) | set(_aslist(info.get("private_calls"))) | \
            set(_aslist(info.get("self_calls")))

    def written_line(self, c, key):
        """Line where c's own source writes `key`, or None (spliced in from a shared list or a component)."""
        if c not in self.src:
            return None
        return method_line(self.repo, self.src, c, key[1], self._line_cache)

    def spliced(self, c, key):
        """True when c has a source definition but `key` is not written in it: one shared list spliced in."""
        return c in self.src and self.written_line(c, key) is None

    def documented(self, c, key):
        """True when c's own source puts a roxygen block (`#'`) right above `key`."""
        ln = self.written_line(c, key)
        if ln is None or ln < 2:
            return False
        lines = self._line_cache.get(self.src[c]["file"]) or []
        return len(lines) >= ln - 1 and lines[ln - 2].strip().startswith("#'")

    def loc(self, c, key=None):
        s = self.src.get(c)
        if not s:
            return c
        if key is None:
            return f"{s['file']}:{s['line']}"
        ln = method_line(self.repo, self.src, c, key[1], self._line_cache)
        return f"{s['file']}:{ln or s['line']}"


def _aslist(x):
    """A JSON list field; jsonlite's auto_unbox writes a one-element vector as a bare string."""
    if x is None:
        return []
    return [x] if isinstance(x, str) else list(x)


def cand_id(check, classes, methods=()):
    return "arch-" + ac.text_hash(check, sorted(classes), sorted(methods))[:12]


def candidate(check, classes, methods, text, files, hints=(), extra=None):
    hints = list(hints)
    classes = sorted(set(classes))
    methods = sorted(set(methods))
    out = {"id": cand_id(check, classes, methods), "check": check, "title": CHECK_TITLES[check],
           "classes": classes, "methods": methods, "text": text, "files": list(dict.fromkeys(files)),
           "hints": hints}
    if extra:
        out.update(extra)
    return out


def _mname(key):
    return f"{key[0]}${key[1]}" if key[0] == "private" else key[1]


# ---------------------------------------------------------------- checks

def check_paired_rules(g, pairs):
    """Mechanical: the pre-push rule, also reported here so a skipped hook is still seen."""
    out = []
    for r in pairs:
        accepted = {r["statistic"], *r["helpers"]}
        for c in sorted(g.classes):
            for slot in ("private", "public"):
                a_cls, _ = g.nearest(c, (slot, r["statistic"]))
                if a_cls is None:
                    continue
                for bslot in ("private", "public"):
                    b_cls, b = g.nearest(c, (bslot, r["coupled"]))
                    if b_cls is None:
                        continue
                    if not g.depth(a_cls) > g.depth(b_cls):
                        continue   # the statistic is not redefined below the coupled method
                    if accepted & g.calls(b):
                        continue
                    out.append({"unit": c, "kind": "paired-rule",
                                "text": f"`{c}`: `{r['statistic']}` comes from `{a_cls}` but `{r['coupled']}` is "
                                        f"inherited from `{b_cls}` and does not call it ({g.loc(b_cls, (bslot, r['coupled']))}); "
                                        f"rule: {r['source']}"})
    return out


def overrides_of(g, c):
    """Own-origin methods of c that an ancestor also defines (with a different body)."""
    out = set()
    anc = g.ancestors(c)
    for key, info in g.own(c).items():
        if info.get("origin") != "own":
            continue
        for a in anc:
            ai = g.own(a).get(key)
            if ai is not None:
                if ai.get("text_id") != info.get("text_id"):
                    out.add(key)
                break
    return out


def check_mined_pairs(g, thr):
    min_n, rate = thr.get("mined_pair_min_classes", 5), thr.get("mined_pair_rate", 0.9)
    ov = {c: overrides_of(g, c) for c in g.classes if not g.frozen(c)}
    either, both = defaultdict(set), defaultdict(set)
    by_method = defaultdict(set)
    for c, keys in ov.items():
        for k in keys:
            by_method[k].add(c)
    keys = sorted(k for k, cs in by_method.items() if len(cs) >= min_n)
    out = []
    for i, a in enumerate(keys):
        for b in keys[i + 1:]:
            ca, cb = by_method[a], by_method[b]
            inter = ca & cb
            union = ca | cb
            if len(inter) < min_n or len(inter) / len(union) < rate or inter == union:
                continue
            outliers = []
            for c in sorted(union - inter):
                has, lacks = (a, b) if c in ca else (b, a)
                lc, li = g.nearest(c, lacks)
                if li is not None and has[1] in g.calls(li):
                    continue   # the inherited method delegates to the overridden one
                outliers.append((c, has, lacks, lc))
            if not outliers:
                continue
            classes = [o[0] for o in outliers]
            lines = [f"`{c}` overrides `{_mname(h)}` but inherits `{_mname(l)}` from `{lc}`"
                     for c, h, l, lc in outliers]
            out.append(candidate(
                "mined-pair", classes, [_mname(a), _mname(b)],
                f"`{_mname(a)}` and `{_mname(b)}` are overridden together by {len(inter)} of the {len(union)} classes "
                f"that override either; {len(outliers)} override only one: " + "; ".join(lines) + ".",
                [g.loc(c, h) for c, h, _, _ in outliers] + [g.loc(lc, l) for _, _, l, lc in outliers if lc]))
    return out


def check_pull_up(g, thr):
    min_lines, min_cls = thr.get("pull_up_min_lines", 6), thr.get("pull_up_min_classes", 2)
    root_min = thr.get("pull_up_root_min_classes", 3)
    groups = defaultdict(list)
    for c in g.classes:
        if g.frozen(c):
            continue
        for key, info in g.own(c).items():
            if info.get("origin") == "own" and (info.get("lines") or 0) >= min_lines:
                groups[(key, info.get("text_id"))].append(c)
    out = []
    for (key, tid), cs in sorted(groups.items()):
        # only the top-most of each line of descent (a descendant's copy is a redundant override)
        tops = [c for c in cs if not any(a in cs for a in g.ancestors(c))]
        if len(tops) < min_cls:
            continue
        target = g.lca(tops)
        if target is None:
            continue   # no common ancestor (an Inference and a Design class): code-duplication's domain
        if g.parent(target) is None and len(tops) < root_min:
            continue   # two unrelated classes sharing a body: code-duplication's domain, not the tree's
        if all(g.spliced(c, key) for c in tops):
            continue   # one shared list spliced into each class: already one copy (2026-11-26 local run: 28 of 33)
        if target is not None:
            ti = g.own(target).get(key)
            if ti is not None and ti.get("text_id") == tid:
                continue   # the ancestor already has it; descendants re-defining it are redundant-override
        lines = g.texts.get(tid, {}).get("lines", 0)
        out.append(candidate(
            "pull-up", tops, [_mname(key)],
            f"`{_mname(key)}` has the same {lines}-line body in {len(tops)} classes ({', '.join(f'`{c}`' for c in tops)}) "
            f"but not on their lowest common ancestor `{target}`: move it there or into a component.",
            [g.loc(c, key) for c in tops], extra={"target": target, "lines": lines}))
    return out


def check_redundant_and_noop(g):
    out = []
    redundant = defaultdict(list)   # (class, ancestor) -> methods: one cause (a re-spliced list) is one candidate
    for c in sorted(g.classes):
        if g.frozen(c):
            continue
        for key, info in sorted(g.own(c).items()):
            if info.get("origin") != "own":
                continue
            par = g.parent(c)
            if par is None:
                continue
            a, ai = g.nearest(par, key)
            if ai is None:
                continue
            if ai.get("text_id") == info.get("text_id"):
                # Not a hand-written copy when it is spliced in from a shared list (the legacy
                # InferenceAsympLikStdModCache* re-splice), and kept on purpose when it carries the class's own
                # roxygen block (a documented abstract stub): 7 of 7 judged intentional on 2026-11-26.
                if g.spliced(c, key) or g.documented(c, key):
                    continue
                redundant[(c, a)].append(key)
            elif info.get("super_only") and not (key[1] == "initialize" and g.documented(c, key)):
                # A documented initialize is kept for the class's own constructor help page (all 12 in the
                # 2026-11-26 local run).
                out.append(candidate(
                    "noop-override", [c], [_mname(key)],
                    f"`{c}`'s `{_mname(key)}` only calls `super${key[1]}()` with the same arguments.",
                    [g.loc(c, key)], extra={"target": a}))
    for (c, a), keys in sorted(redundant.items()):
        names = [_mname(k) for k in sorted(keys)]
        out.append(candidate(
            "redundant-override", [c, a], names,
            f"`{c}` redefines {len(names)} method(s) with exactly the body it inherits from `{a}`: "
            + ", ".join(f"`{n}`" for n in names[:15]) + (" ..." if len(names) > 15 else "") + ".",
            [g.loc(c, keys[0]), g.loc(a, keys[0])], extra={"target": a}))
    return out


def check_defeat_and_stop(g, thr):
    min_children, frac = thr.get("defeat_min_children", 3), thr.get("defeat_fraction", 0.9)
    out = []
    for p in sorted(g.classes):
        kids = [k for k in g.children.get(p, []) if not g.frozen(k)]
        if g.frozen(p) or len(kids) < min_children:
            continue
        for key, info in sorted(g.own(p).items()):
            if info.get("bare_stop"):
                continue   # an abstract-method stub: children overriding it is the point (8 of 9 on 2026-11-26)
            over = []
            for k in kids:
                ki = g.own(k).get(key)
                if ki is None or ki.get("text_id") == info.get("text_id") or key[1] in _aslist(ki.get("super_calls")):
                    continue   # inherited, identical, or the override still calls the parent's version
                over.append(k)
            if len(over) / len(kids) >= frac:
                out.append(candidate(
                    "defeat-parent", [p] + over, [_mname(key)],
                    f"{len(over)} of `{p}`'s {len(kids)} direct children override `{_mname(key)}`, so `{p}`'s own "
                    f"version is almost never used" + ("" if "Abstract" in p else f" (`{p}` itself is concrete)") + ".",
                    [g.loc(p, key)] + [g.loc(k, key) for k in over[:6]], extra={"target": p}))
    stops = defaultdict(list)
    for c in sorted(g.classes):
        if g.frozen(c):
            continue
        for key, info in g.own(c).items():
            if info.get("origin") == "own" and info.get("bare_stop") and g.parent(c) and \
                    not ABSTRACT_STOP.search(str(g.texts.get(info.get("text_id"), {}).get("text") or "")):
                a, ai = g.nearest(g.parent(c), key)
                if ai is not None and not ai.get("bare_stop"):
                    stops[key].append(c)
    for key, cs in sorted(stops.items()):
        out.append(candidate(
            "stop-override", cs, [_mname(key)],
            f"{len(cs)} class(es) override `{_mname(key)}` with a bare `stop()`: {', '.join(f'`{c}`' for c in cs)}. "
            "A capability refused this way is invisible to the capability registry; a `supports_*` hook would show it.",
            [g.loc(c, key) for c in cs]))
    return out


def check_shape(g, thr):
    max_depth = thr.get("max_depth", 5)
    out = []
    for c in sorted(g.classes):
        if "Abstract" not in c or g.frozen(c) or c in g.component_sources:
            continue   # a component source has no subclasses by design
        kids = g.children.get(c, [])
        if len(kids) == 0:
            out.append(candidate("thin-abstract", [c], [], f"`{c}` is abstract by name but no class inherits from it.",
                                 [g.loc(c)], extra={"children": 0}))
        elif len(kids) == 1:
            out.append(candidate("thin-abstract", [c, kids[0]], [],
                                 f"`{c}` is abstract by name and has one child, `{kids[0]}`: merge them?",
                                 [g.loc(c), g.loc(kids[0])], extra={"children": 1}))
    deep = defaultdict(list)
    for c in g.classes:
        ch = g.chain(c)
        if len(ch) - 1 > max_depth and not g.frozen(c):
            deep[ch[-(max_depth + 2)]].append(c)   # the first class past the limit on c's chain
    for top, cs in sorted(deep.items()):
        worst = max(cs, key=lambda x: (g.depth(x), x))
        out.append(candidate(
            "deep-chain", [top], [],
            f"{len(cs)} class(es) under `{top}` sit deeper than {max_depth} levels; the deepest, `{worst}`, is at "
            f"{g.depth(worst)}: " + " -> ".join(reversed(g.chain(worst))) + ".",
            [g.loc(top), g.loc(worst)], extra={"descendants": sorted(cs)}))
    return out


def check_components(g, thr):
    min_cls, min_comp = thr.get("component_set_min_classes", 4), thr.get("component_set_min_components", 2)
    generic = set(g.rules.get("generic_factories") or [])
    sets = defaultdict(list)
    for c, info in g.classes.items():
        comps = tuple(sorted(_aslist(info.get("declared_components"))))
        if len(comps) >= min_comp and not g.frozen(c):
            sets[comps].append(c)
    out = []
    for comps, cs in sorted(sets.items()):
        if len(cs) < min_cls:
            continue
        facs = {(g.src.get(c) or {}).get("factory") for c in cs}
        if len(facs) == 1 and next(iter(facs)) not in generic and None not in facs:
            continue   # they already share a factory helper
        out.append(candidate(
            "component-set", cs, [],
            f"{len(cs)} classes declare the same {len(comps)} components ({', '.join(comps)}): "
            f"{', '.join(f'`{c}`' for c in sorted(cs)[:12])}{' ...' if len(cs) > 12 else ''}. A named bundle or an "
            "intermediate abstract would declare them once.",
            [g.loc(c) for c in sorted(cs)[:8]], extra={"components": list(comps)}))
    big, root_big = thr.get("large_class_own_methods", 40), thr.get("large_root_own_methods", 150)
    for c in sorted(g.classes):
        if g.frozen(c):
            continue
        n = sum(1 for i in g.own(c).values() if i.get("origin") == "own")
        limit = root_big if g.parent(c) is None else big
        if n > limit:
            out.append(candidate("large-class", [c], [],
                                 f"`{c}` defines {n} methods on its own level (limit {limit}).", [g.loc(c)],
                                 extra={"own_methods": n}))
    return out


def mixin_hosts(g, name, own_file):
    """Classes whose definition (in R/EDI/R) references the mixin, outside its own file and the
    contract registry."""
    hosts = set()
    pat = re.compile(r"\b" + re.escape(name) + r"\b")
    for rel, defs in g.src_by_file.items():
        base = rel.rsplit("/", 1)[-1]
        if base == own_file or base in NOT_A_SPLICE:
            continue
        text = (Path(g.repo) / rel).read_text(errors="replace").splitlines()
        for i, line in enumerate(text, 1):
            if line.lstrip().startswith("#") or not pat.search(line):
                continue
            host = None
            for ln, cls in defs:
                if ln <= i:
                    host = cls
            hosts.add(host or f"{rel} (top level)")
    return sorted(hosts)


def check_mixins(g):
    """(candidates, mechanical findings)."""
    cands, mech = [], []
    for name, mx in sorted((g.data.get("mixins") or {}).items()):
        if not mx.get("exists"):
            mech.append({"unit": name, "kind": "mixin-contract",
                         "text": f"`EDI_MIXIN_CONTRACTS` lists `{name}`, but no such mixin list exists"})
            continue
        own_names = set(_aslist(mx.get("public"))) | set(_aslist(mx.get("private"))) | set(_aslist(mx.get("private_fields")))
        used = set(_aslist(mx.get("private_used")))
        contract = set(_aslist(mx.get("contract_methods"))) | set(_aslist(mx.get("contract_state")))
        unused = sorted(set(_aslist(mx.get("contract_methods"))) - used)
        missing = sorted(used - own_names - contract - set(_aslist(mx.get("private_guarded"))))
        f = f"{RDIR}/{mx.get('file')}"
        if unused:
            mech.append({"unit": name, "kind": "mixin-contract",
                         "text": f"`{name}` ({f}): contract requires {', '.join(f'`{x}`' for x in unused)}, which no "
                                 "method of the mixin calls; remove from `EDI_MIXIN_CONTRACTS`"})
        if missing:
            mech.append({"unit": name, "kind": "mixin-contract",
                         "text": f"`{name}` ({f}): its methods use `private$` {', '.join(f'`{x}`' for x in missing)}, "
                                 "which the mixin does not define and its contract does not list"})
        hosts = [] if name in g.component_sources else mixin_hosts(g, name, mx.get("file"))
        if len(hosts) == 1:
            cands.append(candidate("single-host-mixin", [name] + hosts, [],
                                   f"Mixin `{name}` ({f}) is spliced into one class only, `{hosts[0]}`: inline it, or "
                                   "keep it as a file split (then it need not be in `EDI_MIXIN_CONTRACTS`).",
                                   [f, g.loc(hosts[0])]))
    comps = g.data.get("compositions") or {}
    for host, allowed in sorted((g.data.get("allowed_collisions") or {}).items()):
        mixins = comps.get(host) or []
        for slot in ("public", "private"):
            names = [set(_aslist((g.data["mixins"].get(m) or {}).get(slot))) for m in _aslist(mixins)]
            actual = set()
            for i in range(len(names)):
                for j in range(i + 1, len(names)):
                    actual |= names[i] & names[j]
            stale = sorted(set(_aslist(allowed.get(slot))) - actual)
            if stale:
                mech.append({"unit": host, "kind": "mixin-collision",
                             "text": f"`EDI_MIXIN_ALLOWED_COLLISIONS${host}${slot}` allows {', '.join(f'`{x}`' for x in stale)}, "
                                     f"but its mixins ({', '.join(_aslist(mixins))}) no longer collide there; remove the entry"})
    return cands, mech


def annotate(g, cands):
    """Facts the agent should weigh, added as hints."""
    for c in cands:
        hints = c.setdefault("hints", [])
        for x in c["classes"]:
            if x in g.component_sources:
                hints.append(f"`{x}` is the source a component is built from: its methods are also spliced into "
                             "other classes through that component")
        for x in c["classes"][:6]:
            if x not in g.classes:
                continue
            for mname in c["methods"]:
                slot, name = ("private", mname[len("private$"):]) if mname.startswith("private$") else ("public", mname)
                info = g.own(x).get((slot, name))
                if info is None:
                    continue
                if info.get("origin") == "component":
                    hints.append(f"`{x}`'s `{mname}` comes from component `{info.get('component')}`")
                elif x in g.src and method_line(g.repo, g.src, x, name, g._line_cache) is None:
                    hints.append(f"`{mname}` is not written in `{x}`'s own definition: it is spliced in (a mixin "
                                 "list, a helper that builds the method list, or an unregistered component)")
        c["hints"] = list(dict.fromkeys(hints))


def detect(g, pairs):
    """(candidates by id, mechanical findings, stats)."""
    thr = g.rules.get("thresholds") or {}
    cands = []
    cands += check_mined_pairs(g, thr)
    cands += check_pull_up(g, thr)
    cands += check_redundant_and_noop(g)
    cands += check_defeat_and_stop(g, thr)
    cands += check_shape(g, thr)
    cands += check_components(g, thr)
    mix_c, mix_m = check_mixins(g)
    cands += mix_c
    mech = check_paired_rules(g, pairs) + mix_m
    by_id = {}
    for c in cands:
        by_id.setdefault(c["id"], c)
    annotate(g, by_id.values())
    stats = defaultdict(int)
    for c in by_id.values():
        stats[c["check"]] += 1
    return by_id, mech, {"classes": len(g.classes), "texts": len(g.texts), "by_check": dict(sorted(stats.items())),
                         "export_seconds": g.data.get("seconds"), "edi_version": g.data.get("edi_version")}


# ---------------------------------------------------------------- graph summary and diff

def summarize(g):
    return {c: {"parent": g.parent(c), "depth": g.depth(c),
                "own": sorted(_mname(k) for k, i in g.own(c).items() if i.get("origin") == "own"),
                "components": sorted(_aslist(g.classes[c].get("declared_components")))}
            for c in sorted(g.classes)}


def diff_summary(old, new):
    if not old:
        return []
    out = []
    added = sorted(set(new) - set(old))
    removed = sorted(set(old) - set(new))
    if added:
        out.append(f"Classes added since the last run ({len(added)}): " + ", ".join(f"`{c}`" for c in added[:30]))
    if removed:
        out.append(f"Classes removed ({len(removed)}): " + ", ".join(f"`{c}`" for c in removed[:30]))
    for c in sorted(set(new) & set(old)):
        o, n = old[c], new[c]
        if o.get("parent") != n.get("parent"):
            out.append(f"`{c}`: parent `{o.get('parent')}` -> `{n.get('parent')}`")
        elif o.get("depth") != n.get("depth"):
            out.append(f"`{c}`: depth {o.get('depth')} -> {n.get('depth')}")
        newm = sorted(set(n.get("own") or []) - set(o.get("own") or []))
        if newm:
            out.append(f"`{c}`: new own methods {', '.join(f'`{m}`' for m in newm[:10])}")
        if o.get("components") != n.get("components"):
            out.append(f"`{c}`: components {o.get('components')} -> {n.get('components')}")
    return out


# ---------------------------------------------------------------- subtrees (Opus rotation)

def subtree_of_week(rules, now):
    subs = rules.get("subtrees") or []
    return subs[ac.week_index(now) % len(subs)] if subs else None


def subtree_members(g, sub, subtrees=None):
    """Classes of one subtree. A subtree with `"rest": true` (no pattern) takes every class that no
    pattern subtree matches, so the rotation covers the whole R6 class graph by construction."""
    if sub.get("rest"):
        pats = [re.compile(s["pattern"]) for s in (subtrees or []) if s.get("pattern")]
        return [c for c in sorted(g.classes) if not g.frozen(c) and not any(p.search(c) for p in pats)]
    pat = re.compile(sub["pattern"])
    return [c for c in sorted(g.classes) if pat.search(c) and not g.frozen(c)]


def subtree_context(g, sub, cands, max_classes=60, max_methods=40):
    members = subtree_members(g, sub, (g.rules or {}).get("subtrees"))
    rows = []
    for c in members[:max_classes]:
        own = sorted((_mname(k), i.get("lines", 0)) for k, i in g.own(c).items() if i.get("origin") == "own")
        rows.append({"class": c, "where": g.loc(c), "parent": g.parent(c), "depth": g.depth(c),
                     "children": g.children.get(c, []),
                     "components": _aslist(g.classes[c].get("declared_components")),
                     "own_methods": [f"{m} ({n} lines)" for m, n in own[:max_methods]]
                     + ([f"... {len(own) - max_methods} more"] if len(own) > max_methods else [])})
    found = [f"{x['title']}: {x['text'][:200]}" for x in cands.values() if set(x["classes"]) & set(members)][:40]
    return {"kind": "subtree", "subtree": sub["name"], "pattern": sub.get("pattern") or "(every class no other subtree matches)", "classes": rows,
            "classes_total": len(members), "candidates_already_listed": found}


# ---------------------------------------------------------------- stages

def _graph(ctx):
    if getattr(ctx, "_arch", None) is not None:
        return ctx._arch
    res = {"error": None, "graph": None, "cands": {}, "mech": [], "stats": {}}
    path = Path(ctx.workdir) / "graph.json"
    try:
        rules = load_rules(ctx.repo)
        pre = os.environ.get("CLASS_ARCH_GRAPH")   # a graph exported earlier (tests, local runs)
        if pre:
            data = json.loads(Path(pre).read_text())
        elif path.is_file():
            data = json.loads(path.read_text())   # finish: the prepare stage's export
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            data = run_export(ctx.repo, path)
        g = Graph(data, ctx.repo, rules)
        res["graph"] = g
        res["cands"], res["mech"], res["stats"] = detect(g, load_pairs(ctx.repo))
    except (RuntimeError, OSError, ValueError, KeyError, subprocess.TimeoutExpired) as e:
        res["error"] = str(e)
    ctx._arch = res
    return res


def decision_id_of(uid):
    return ac.decision_id(SPEC["name"], uid, "arch", "")


def load_json(ctx, name):
    try:
        v = json.loads((ctx.notes.dir / name).read_text())
        return v if isinstance(v, dict) else {}
    except (OSError, ValueError):
        return {}


def save_json(ctx, name, v):
    (ctx.notes.dir / name).write_text(json.dumps(v, indent=1, sort_keys=True) + "\n")


def code_changed_since(ctx, sha):
    if not sha:
        return True
    sys.path.insert(0, str(Path(ctx.repo) / "scripts"))
    try:
        import significant_changes as sc
        return bool(sc.significant_changes(str(ctx.repo), sha, "HEAD", [f":(glob){RDIR}/**"]))
    except Exception:   # unknown commit, no git: fail open
        return True


def mechanical(ctx):
    d = _graph(ctx)
    if d["error"]:
        return [{"unit": "export", "kind": "tool", "text": f"The class graph was not built: {d['error']}"}]
    return d["mech"]


def _waiting(ctx, d, verdicts):
    dismissed = ac.dismissed_decisions(ctx.repo)
    return [c for c in d["cands"].values() if c["id"] not in verdicts and decision_id_of(c["id"]) not in dismissed]


def units(ctx):
    d = _graph(ctx)
    if d["error"]:
        return {}
    verdicts = load_json(ctx, "verdicts.json")
    waiting = _waiting(ctx, d, verdicts)
    last = ctx.manifest.get("code_sha")
    changed = code_changed_since(ctx, last)
    if ctx.scope != "all" and not changed and not ctx.manifest.get("backlog"):
        d["skipped"] = f"no R code change under {RDIR} since {str(last)[:8]} and no backlog"
        return {}
    out = {}
    for c in waiting:
        out[c["id"]] = {"hash": c["id"], "priority": CHECK_PRIORITY.get(c["check"], 9) * 1000 - len(c["classes"]),
                        "context": {k: c[k] for k in ("check", "title", "classes", "methods", "text", "files", "hints")
                                    if k in c} | {k: c[k] for k in ("target",) if k in c}}
    sub = subtree_of_week(d["graph"].rules, ctx.now)
    if sub:
        sid = SUBTREE_PREFIX + sub["name"]
        out[sid] = {"hash": f"{sid}:{ac.week_index(ctx.now)}", "model": ac.OPUS, "priority": -1,
                    "context": subtree_context(d["graph"], sub, d["cands"])}
    return out


def _clean(s):
    return re.sub(r"\s+", " ", str(s or "")).strip()


def _verify_bug(ctx, uid, f, state):
    """(confirmed, reason, test_text). Runs the agent's test when R and EDI are available."""
    import audits._testthat_verify as tv
    code = (f.get("test_code") or "").strip()
    if not code:
        return False, "no test given", ""
    if state.get("r_ok") is None:
        state["r_ok"], state["r_reason"] = tv.r_available(load_edi=True)
    if not state["r_ok"]:
        return False, f"not verified ({state['r_reason']})", tv.test_text(_clean(f.get("text"))[:120], code)
    run = tv.run_test(ctx.workdir, uid, _clean(f.get("text"))[:120], code)
    ok, why = tv.judge(run, f)
    return ok, why, tv.test_text(_clean(f.get("text"))[:120], code)


def _verdict_text(uid, v, cand, label=None):
    label = label or {"bug": "Bug (test fails)", "refactor": "Refactor candidate"}[v["verdict"]]
    head = f"**{label}** · {cand['title'] if cand else v.get('title', '')}: {v.get('text', '')}"
    bits = []
    if v.get("target"):
        bits.append(f"target `{v['target']}`")
    if v.get("moves"):
        bits.append("moves " + ", ".join(f"`{m}`" for m in v["moves"][:10]))
    if v.get("affected"):
        bits.append("affects " + ", ".join(f"`{c}`" for c in v["affected"][:12])
                    + (f" (+{len(v['affected']) - 12})" if len(v["affected"]) > 12 else ""))
    if v.get("tests"):
        bits.append("tests: " + ", ".join(v["tests"][:5]))
    if v.get("evidence"):
        bits.append("evidence: " + "; ".join(v["evidence"][:6]))
    if v.get("unconfirmed"):
        bits.append(f"bug claim not confirmed: {v['unconfirmed']}")
    out = head + (" (" + "; ".join(bits) + ")" if bits else "")
    if v.get("test") and v["verdict"] == "bug":
        test = "\n".join("  " + l for l in v["test"].rstrip().splitlines())
        out += "\n  <details><summary>failing test</summary>\n\n  ```r\n" + test + "\n  ```\n  </details>"
    return out


def apply(ctx, results, mech):
    d = _graph(ctx)
    cands = d["cands"]
    verdicts = load_json(ctx, "verdicts.json")
    proposals = load_json(ctx, "subtree_proposals.json")
    stamp = ac.now_utc().isoformat(timespec="seconds")
    run = os.environ.get("GITHUB_RUN_ID", "")
    counts, verify_state = defaultdict(int), {}
    for r in results:
        checked = set(r.get("units_checked") or r.get("_units") or [])
        new_props = defaultdict(list)
        for f in r.get("findings") or []:
            u, v = f.get("unit"), f.get("verdict")
            if v not in VERDICTS:
                continue
            rec = {"verdict": v, "text": _clean(f.get("text")), "evidence": f.get("evidence") or [],
                   "target": _clean(f.get("target")), "moves": f.get("moves") or [],
                   "affected": f.get("affected") or [], "tests": f.get("tests") or [], "judged_at": stamp, "run": run}
            if u and u.startswith(SUBTREE_PREFIX):
                if v == "refactor" and len(new_props[u]) < MAX_SUBTREE_PROPOSALS:
                    new_props[u].append(rec)
                continue
            if u not in cands:
                continue
            if v == "bug":
                ok, why, test = _verify_bug(ctx, u, f, verify_state)
                rec["test"] = test
                if not ok:
                    rec["verdict"], rec["unconfirmed"] = "refactor", why
            rec["title"] = cands[u]["title"]
            verdicts[u] = rec
            counts[rec["verdict"]] += 1
        for u in checked:
            if u.startswith(SUBTREE_PREFIX):
                proposals[u] = {"judged_at": stamp, "run": run, "proposals": new_props.get(u, [])}
    save_json(ctx, "verdicts.json", verdicts)
    save_json(ctx, "subtree_proposals.json", proposals)

    waiting = _waiting(ctx, d, verdicts) if not d["error"] else []
    m = ctx.notes.manifest()
    diff = []
    if not d["error"]:
        m["code_sha"] = ctx.sha or ac.git("rev-parse", "HEAD", cwd=ctx.repo, check=False).strip()
        m["backlog"] = len(waiting)
        m["stats"] = d["stats"]
        new_sum = summarize(d["graph"])
        diff = diff_summary(load_json(ctx, "graph_summary.json"), new_sum)
        save_json(ctx, "graph_summary.json", new_sum)
    ctx.notes.save_manifest(m)

    # A bug or refactor verdict stays a decision while its candidate is still detected; when detection
    # failed, every one is listed again, so an export failure resolves nothing.
    order = {"bug": 0, "refactor": 1}
    listed = [u for u, v in verdicts.items() if v.get("verdict") in order and (d["error"] or u in cands)]
    listed.sort(key=lambda u: (order[verdicts[u]["verdict"]], CHECK_PRIORITY.get((cands.get(u) or {}).get("check"), 9), u))
    human = [ac.decision(_verdict_text(u, verdicts[u], cands.get(u)), unit=u, key="arch") for u in listed]
    for sid, p in sorted(proposals.items()):
        for rec in p.get("proposals") or []:
            key = "subtree:" + ac.text_hash(_clean(rec.get("target")), sorted(rec.get("moves") or []))[:8]
            human.append(ac.decision(_verdict_text(sid, rec, {"title": f"{sid[len(SUBTREE_PREFIX):]} subtree (Opus)"},
                                                   label="Restructuring proposal"), unit=sid, key=key))

    summary = []
    if d["error"]:
        summary.append(f"**The class graph was not built**: {d['error']}")
    else:
        st = d["stats"]
        summary.append(f"EDI {st.get('edi_version')}: {st['classes']} R6 classes, {st['texts']} distinct method bodies "
                       f"(export {st.get('export_seconds')} s). Candidates: {sum(st['by_check'].values())} "
                       f"({', '.join(f'{v} {k}' for k, v in st['by_check'].items()) or 'none'}).")
        intentional = sum(1 for u in cands if verdicts.get(u, {}).get("verdict") == "intentional")
        summary.append(f"Judged this run: {sum(counts.values())} "
                       f"({', '.join(f'{v} {k}' for k, v in sorted(counts.items())) or 'none'}); waiting: {len(waiting)}; "
                       f"judged intentional: {intentional}.")
        if d.get("skipped"):
            summary.append(f"Claude stage skipped: {d['skipped']}.")
    info = []
    if diff:
        info.append("Graph changes since the last run: " + "; ".join(diff[:40])
                    + (f"; ... ({len(diff)} in all)" if len(diff) > 40 else ""))
    info += [f"Waiting for a verdict: {c['title']}: {c['text'][:300]}"
             for c in sorted(waiting, key=lambda c: (CHECK_PRIORITY.get(c["check"], 9), c["id"]))[:10]]
    return {"summary": "\n".join(summary), "applied": [], "mechanical": [x["text"] for x in mech],
            "human": human, "info": info, "proposed": []}


# ---------------------------------------------------------------- CLI (Phase 0 measurement, local runs)

def main(argv=None):
    import argparse
    ap = argparse.ArgumentParser(description="Class-architecture audit: detection only (no Claude).")
    ap.add_argument("--repo", default=".")
    ap.add_argument("--graph", help="a graph.json exported earlier (else run class_architecture_export.R)")
    ap.add_argument("--out", help="write the candidates as JSON here")
    a = ap.parse_args(argv)
    data = json.loads(Path(a.graph).read_text()) if a.graph else run_export(a.repo, Path(a.repo) / "class_graph.json")
    g = Graph(data, a.repo, load_rules(a.repo))
    cands, mech, stats = detect(g, load_pairs(a.repo))
    print(json.dumps(stats, indent=1))
    print(f"{len(mech)} mechanical finding(s)")
    for f in mech:
        print("  -", f["text"])
    if a.out:
        Path(a.out).write_text(json.dumps({"stats": stats, "mechanical": mech,
                                           "candidates": sorted(cands.values(), key=lambda c: (c["check"], c["id"]))},
                                          indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
