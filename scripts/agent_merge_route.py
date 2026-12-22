#!/usr/bin/env python3
"""Which merge route an agent's PR takes, from what it touches (v1.1.0-TODO-284..287).

Routes, checked in this order:

  owner        Never auto-merged; the owner reviews and merges. Any of:
               - a changed path is protected: it matches a pattern in the BASE
                 commit's .github/CODEOWNERS (tests, reference outputs, the
                 exact-match harness, workflows, .github/, scripts/, CLAUDE.md,
                 AGENTS.md, .claude/, R/EDI/DESCRIPTION, the owner's rulings);
                 v1.1.0-TODO-286 and v1.1.0-TODO-287;
               - the export list in R/EDI/NAMESPACE changed (v1.1.0-TODO-287);
               - python/ changed: the exact-match harness runs the R package
                 only, so nothing checks a Python change bit for bit.
  no-ci        Every package file is byte-identical between the base and the PR
               (`git diff --quiet <base> <head> -- R/EDI python`, no exception for
               comments or whitespace) and no protected path changed. Merges
               without CI. Owner ruling 2026-12-01: this uses the exact
               comparison, never scripts/significant_changes.py, whose
               comments-and-whitespace judgment only skips CI jobs.
  help-pages   The only package changes are help text: roxygen lines (#') in
               R/EDI/R/*.R and files in R/EDI/man/. Gets the cheap check
               (tools::checkRd on the changed pages, check_rd_usage_for_cran.R,
               check_examples_for_cran.R), not a bypass: @examples become code
               that R CMD check runs, and an Rd error fails CRAN.
  exact-match  Any other package change (code, a comment that is not roxygen,
               NAMESPACE lines other than exports, src/, inst/, vignettes/,
               configure, Makevars...). Needs the exact-match check of
               v1.1.0-TODO-284; help text changed alongside also gets the
               cheap check.

"Package" means everything under R/EDI/ and python/, a wider set than the
R/EDI/{R,src,tests,man}, DESCRIPTION, NAMESPACE list in v1.1.0-TODO-287, so that
configure, Makevars, inst/ and vignettes/ never merge without CI.

The protected paths come from the base commit, never the PR's head, so a PR
cannot unprotect a path by editing .github/CODEOWNERS (which is itself
protected). CODEOWNERS patterns understood here: a leading / anchors at the repo
root, as does a / inside the pattern; a trailing / means the directory and
everything under it; * matches within one path segment, ** across segments, ?
one character; a pattern with no / matches that name at any depth; a pattern
naming a directory without the trailing / also covers everything under it.

CLI:
  agent_merge_route.py [-C DIR] [--codeowners-from REV] [--github-output FILE]
                       BASE HEAD

BASE and HEAD are commits; the route is computed for HEAD against their merge
base, as GitHub shows a PR's diff. Prints the decision as JSON. With
--github-output appends route=..., gates=... (space-separated) and
cheap_check=/exact_match=true|false to FILE (GitHub Actions step outputs).
Exits 2 if git fails: callers must then treat the PR as route owner.
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys

PACKAGE_ROOTS = ("R/EDI/", "python/")
ROXYGEN_RE = re.compile(r"^\s*#'")
EXPORT_RE = re.compile(r"^\s*(export|exportPattern|exportClasses|exportClassPattern|exportMethods)\s*\(")


class GitError(RuntimeError):
    pass


def git(repo: str, *args: str) -> str:
    res = subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True)
    if res.returncode != 0:
        raise GitError(f"git {' '.join(args)}: {res.stderr.strip()}")
    return res.stdout


def git_show(repo: str, rev: str, path: str) -> str | None:
    res = subprocess.run(["git", "-C", repo, "show", f"{rev}:{path}"], capture_output=True, text=True)
    return res.stdout if res.returncode == 0 else None


def glob_to_regex(glob: str) -> str:
    out = []
    i = 0
    while i < len(glob):
        c = glob[i]
        if glob.startswith("**", i):
            out.append(".*")
            i += 2
            if i < len(glob) and glob[i] == "/":
                i += 1
                out[-1] = "(?:.*/)?"
            continue
        if c == "*":
            out.append("[^/]*")
        elif c == "?":
            out.append("[^/]")
        else:
            out.append(re.escape(c))
        i += 1
    return "".join(out)


def codeowners_patterns(text: str) -> list[tuple[str, re.Pattern[str]]]:
    patterns = []
    for raw in text.splitlines():
        line = raw.split("#", 1)[0].strip() if not raw.lstrip().startswith("\\#") else raw.strip()
        if not line:
            continue
        parts = line.split()
        pat, owners = parts[0], parts[1:]
        if not owners:
            # A pattern with no owner removes ownership in GitHub's semantics; this
            # file must never do that (see .github/CODEOWNERS). Treat it as protected
            # anyway: the safe reading.
            pass
        dir_only = pat.endswith("/")
        core = pat.strip("/")
        anchored = pat.startswith("/") or "/" in core
        body = glob_to_regex(core)
        prefix = "^" if anchored else "^(?:.*/)?"
        suffix = "/.*$" if dir_only else "(?:/.*)?$"
        patterns.append((pat, re.compile(prefix + body + suffix)))
    return patterns


def protected_matches(paths: list[str], patterns: list[tuple[str, re.Pattern[str]]]) -> dict[str, str]:
    hits = {}
    for p in paths:
        for pat, rx in patterns:
            if rx.match(p):
                hits[p] = pat
                break
    return hits


def export_lines(text: str | None) -> list[str]:
    if text is None:
        return []
    return sorted(re.sub(r"\s+", "", line) for line in text.splitlines() if EXPORT_RE.match(line))


def changed_lines_are_roxygen(repo: str, base: str, head: str, path: str) -> bool:
    diff = git(repo, "diff", "--no-renames", "--no-ext-diff", "-U0", base, head, "--", path)
    saw_change = False
    for line in diff.splitlines():
        if line.startswith(("diff --git", "index ", "--- ", "+++ ", "@@", "new file mode", "deleted file mode",
                            "old mode", "new mode", "similarity", "\\ No newline")):
            continue
        if line.startswith("Binary files"):
            return False
        if line.startswith(("+", "-")):
            saw_change = True
            if not ROXYGEN_RE.match(line[1:]):
                return False
            continue
        return False
    return saw_change


def decide(repo: str, base: str, head: str, codeowners_rev: str | None = None) -> dict:
    merge_base = git(repo, "merge-base", base, head).strip()
    changed = [p for p in git(repo, "diff", "--no-renames", "--name-only", "-z", merge_base, head).split("\0") if p]
    owners_text = git_show(repo, codeowners_rev or base, ".github/CODEOWNERS")
    reasons: list[str] = []
    decision = {"base": merge_base, "head": git(repo, "rev-parse", head).strip(), "changed": changed,
                "protected": {}, "package_changes": [], "help_changes": [], "code_changes": [],
                "gates": [], "route": None, "reasons": reasons}
    if owners_text is None:
        # No CODEOWNERS on the base: nothing can be shown safe.
        decision["route"] = "owner"
        reasons.append("the base commit has no .github/CODEOWNERS, so no path can be shown unprotected")
        return decision

    hits = protected_matches(changed, codeowners_patterns(owners_text))
    decision["protected"] = hits
    package = [p for p in changed if p.startswith(PACKAGE_ROOTS)]
    decision["package_changes"] = package

    if hits:
        reasons.append(f"{len(hits)} protected path(s) changed (base .github/CODEOWNERS), e.g. "
                       + ", ".join(f"{p} ({pat})" for p, pat in list(hits.items())[:5]))
    python_changes = [p for p in package if p.startswith("python/")]
    if python_changes:
        reasons.append("python/ changed; the exact-match harness checks the R package only: "
                       + ", ".join(python_changes[:5]))
    if "R/EDI/NAMESPACE" in changed:
        before = export_lines(git_show(repo, merge_base, "R/EDI/NAMESPACE"))
        after = export_lines(git_show(repo, head, "R/EDI/NAMESPACE"))
        if before != after:
            added = sorted(set(after) - set(before))
            removed = sorted(set(before) - set(after))
            reasons.append("the export list in R/EDI/NAMESPACE changed"
                           + (f"; added {', '.join(added[:5])}" if added else "")
                           + (f"; removed {', '.join(removed[:5])}" if removed else ""))
    if reasons:
        decision["route"] = "owner"
        return decision

    if not package:
        decision["route"] = "no-ci"
        reasons.append("every file under R/EDI/ and python/ is byte-identical to the base, and no protected path changed")
        return decision

    for p in package:
        if p.startswith("R/EDI/man/"):
            decision["help_changes"].append(p)
        elif re.match(r"^R/EDI/R/[^/]+\.[Rr]$", p) and changed_lines_are_roxygen(repo, merge_base, head, p):
            decision["help_changes"].append(p)
        else:
            decision["code_changes"].append(p)
    if decision["help_changes"]:
        decision["gates"].append("cheap_check")
    if decision["code_changes"]:
        decision["gates"].append("exact_match")
        decision["route"] = "exact-match"
        reasons.append(f"{len(decision['code_changes'])} package file(s) changed beyond roxygen help text, e.g. "
                       + ", ".join(decision["code_changes"][:5]))
    else:
        decision["route"] = "help-pages"
        reasons.append("the only package changes are roxygen lines and man/ pages")
    return decision


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("-C", dest="repo", default=".")
    ap.add_argument("--codeowners-from", default=None,
                    help="commit whose .github/CODEOWNERS lists the protected paths (default: BASE)")
    ap.add_argument("--github-output", default=None)
    ap.add_argument("base")
    ap.add_argument("head")
    args = ap.parse_args(argv)
    try:
        decision = decide(args.repo, args.base, args.head, args.codeowners_from)
    except GitError as e:
        print(f"agent_merge_route: {e}", file=sys.stderr)
        return 2
    print(json.dumps(decision, indent=2))
    if args.github_output:
        with open(args.github_output, "a") as fh:
            fh.write(f"route={decision['route']}\n")
            fh.write(f"gates={' '.join(decision['gates'])}\n")
            fh.write(f"cheap_check={'true' if 'cheap_check' in decision['gates'] else 'false'}\n")
            fh.write(f"exact_match={'true' if 'exact_match' in decision['gates'] else 'false'}\n")
            fh.write(f"help_pages={' '.join(p for p in decision['help_changes'] if p.startswith('R/EDI/man/'))}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
