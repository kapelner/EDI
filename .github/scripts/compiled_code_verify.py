#!/usr/bin/env python3
"""Benchmark check for the compiled-code audit's proposals (stage 4).

Plan: R/package_metadata/new_feature_plans/v1_0_6/audit_jobs_framework.md (Part 5). Workflow:
the verify-* jobs in .github/workflows/audit-compiled-code.yml, run after the audit's finish job.

The audit's finish job applies every clean proposal to a draft PR (branch audit/compiled-code)
and uploads `followup/proposals.json`. Then, on GitHub's runners only (no Claude):

  plan    which builds to make: the run's commit ("base") and, per proposal, that commit plus
          only that proposal ("p1", "p2", ...).
  patch   apply one or more proposals to a checkout (exact text replacement, once each).
  select  which tests a build runs: a proposal's build, the tests related to its changed file
          (select_pr_coverage_tests.py, 900 s budget); base, the union of every proposal's
          selection, so that a test that already fails on the run's commit is known.
  build   (workflow) R CMD INSTALL each build into its own library and run its selected tests;
  tests-json  turns the run's exit code, timings.csv and failed_files.txt into tests.json.
  bench   for one proposal: the proposal's bench code (bench_setup / bench_run, written by the
          agent) runs on base and on the proposal's build. Results must agree under the D2
          closed-form tier (integers, logicals and strings exact; doubles within
          1e-10 * max(1, |base|)). Then BLOCKS blocks of four fresh processes, A B B A, on one
          runner; each block gives log(B) - log(A) from the means of its two A and two B
          per-call medians, which cancels a linear drift in runner speed within the block.
          The estimate is the median block difference; its 95% interval is a seeded bootstrap.
          Last, the assembly check (reported, not a gate): the stage-2 disassembly detectors
          (allocation, R API, assert, libm and indirect calls inside loops) run on the changed
          function in both builds' EDI.so, so the table says whether the finding the proposal
          names is gone; and the compiler-remark detectors (missed vectorization or inlining),
          from the `remarks` step of each build.
  remarks (workflow, each build) recompiles the changed function's source file alone, with the
          build's own compile command (taken from its install log) plus -fopt-info-vec-inline-missed
          (Clang: -Rpass-missed), and counts the remarks inside the function's lines.
  report  keep a proposal only if no related test fails that passes on base, its results agree and the upper end of the
          interval is at least MIN_GAIN faster than base. The PR branch is rebuilt from the
          run's commit with the kept proposals only, each gets a row in
          R/package_metadata/audits/further_optimizations.md (in the same commit, so on main only
          if the PR is merged), the result table goes into the PR body, and the PR is marked ready; with nothing kept the PR is closed, which the next audit
          run's harvest records as rejected (so the agent does not propose it again).
"""
import argparse
import json
import math
import os
import random
import re
import shlex
import statistics
import subprocess
import sys
from pathlib import Path

BLOCKS = 20             # ABBA blocks per proposal (80 timed processes)
MIN_GAIN = 0.02         # keep only if the 95% upper bound is at least 2% faster
BOOT = 4000
SEED = 20261117
FLOAT_TIER = 1e-10      # D2 closed-form tier
HERE = Path(__file__).resolve().parent
BENCH_R = HERE / "compiled_code_bench.R"
BOT_NAME = "github-actions[bot]"
BOT_EMAIL = "41898282+github-actions[bot]@users.noreply.github.com"
BRANCH = "audit/compiled-code"


def out(path, **kv):
    if not path:
        return
    with open(path, "a") as fh:
        for k, v in kv.items():
            fh.write(f"{k}={v}\n")


def load_proposals(path):
    try:
        return json.loads(Path(path).read_text())
    except (OSError, ValueError):
        return []


# ---------------------------------------------------------------- plan / patch

def cmd_plan(a):
    props = load_proposals(Path(a.followup) / "proposals.json")
    ids = [p["id"] for p in props]
    out(a.github_output, has="true" if ids else "false", builds=json.dumps(["base"] + ids),
        proposals=json.dumps(ids))
    print(f"{len(ids)} proposal(s): {', '.join(ids) or 'none'}")
    return 0


def apply_proposals(repo, props):
    """Apply proposals in order; returns [(id, error or None)]. A proposal whose old code does
    not occur exactly once (after the earlier ones) is skipped."""
    res = []
    for p in props:
        f = Path(repo) / p["file"]
        try:
            text = f.read_text()
        except OSError:
            res.append((p["id"], f"{p['file']} does not exist"))
            continue
        n = text.count(p["old_code"]) if p.get("old_code") else 0
        if n != 1:
            res.append((p["id"], f"the old code occurs {n} times in {p['file']}"))
            continue
        f.write_text(text.replace(p["old_code"], p["new_code"], 1))
        res.append((p["id"], None))
    return res


def cmd_patch(a):
    props = {p["id"]: p for p in load_proposals(a.proposals)}
    want = [props[i] for i in a.ids.split(",") if i in props]
    bad = [(i, e) for i, e in apply_proposals(a.repo, want) if e]
    for i, e in bad:
        print(f"{i}: {e}", file=sys.stderr)
    return 1 if bad else 0


def select_tests(root, files, out_dir, budget=900):
    """Run select_pr_coverage_tests.py once per changed file and write the union of the
    selections (in first-seen order) to out_dir/shard-0.json. One run per file, not one run for
    all files, so base's list for a file is exactly the proposal build's list for it."""
    out_dir = Path(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    seen, files_out = set(), []
    for k, f in enumerate(dict.fromkeys(files)):
        d = out_dir / f"sel-{k}"
        d.mkdir(exist_ok=True)
        (d / "changed.txt").write_text(f + "\n")
        subprocess.run([sys.executable, str(Path(root) / "R/package_tests/ci/select_pr_coverage_tests.py"),
                        "--root", str(root), "--changed-files-from", str(d / "changed.txt"),
                        "--output", str(d), "--budget-seconds", str(budget)], check=True)
        for t in json.loads((d / "shard-0.json").read_text()).get("test_files", []):
            if t not in seen:
                seen.add(t)
                files_out.append(t)
    (out_dir / "shard-0.json").write_text(json.dumps({"shard": 0, "test_files": files_out}, indent=1) + "\n")
    return files_out


def cmd_select(a):
    props = load_proposals(a.proposals)
    if a.build == "base":
        files = [p["file"] for p in props]
    else:
        files = [p["file"] for p in props if p["id"] == a.build]
    got = select_tests(a.root, files, a.out, a.budget)
    print(f"{a.build}: {len(got)} test file(s) for {', '.join(files) or 'nothing'}")
    return 0


def tests_status(exit_code, timings_csv, failed_txt):
    """{status: pass|fail|none, files, failed: [test files]} from one run_shard.R run."""
    import csv
    try:
        rows = list(csv.DictReader(open(timings_csv)))
    except OSError:
        rows = []
    try:
        failed = [l.strip() for l in Path(failed_txt).read_text().splitlines() if l.strip()]
    except OSError:
        failed = None
    if not rows:
        return {"status": "none", "files": 0, "failed": []}
    if failed is None:     # an older runner without failed_files.txt
        failed = [r["test_file"] for r in rows if r.get("status") != "complete"]
    # A file left "running" was killed mid-run (timeout or crash): count it as failed.
    failed += [r["test_file"] for r in rows if r.get("status") == "running" and r["test_file"] not in failed]
    if exit_code != 0 and not failed:
        failed = ["(the test run exited with an error before naming a file)"]
    return {"status": "fail" if failed else "pass", "files": len(rows), "failed": failed}


def cmd_tests_json(a):
    t = tests_status(a.exit_code, Path(a.results) / "timings.csv", Path(a.results) / "failed_files.txt")
    Path(a.out).write_text(json.dumps(t, indent=1))
    print(t["status"], t["files"], "files", t["failed"][:5])
    return 0


# ---------------------------------------------------------------- assembly check

DISASM_DETECTORS = ("allocation_in_loop", "r_api_in_loop", "assert_reachable_in_loop", "libm_in_loop",
                    "indirect_call_in_loop")
REMARK_DETECTORS = ("loop_not_vectorized", "call_not_inlined")


def _count(det, kind):
    return sum((det or {}).get(kind, {}).values())


def assembly_verdict(before, after, removes, remarks_before=None, remarks_after=None):
    """Compare the detectors on the changed function at base and with the change.
    before / after: detect() output (after None: the symbol is not in the new build).
    remarks_before / remarks_after: {"loop_not_vectorized": n, "call_not_inlined": n} from the
    `remarks` step, or None when that recompile did not run.
    Returns {"named": [...], "gone": True|False|None, "detail": str}. gone is None when the
    proposal names no detector this check could measure."""
    named = [k for k in DISASM_DETECTORS + REMARK_DETECTORS if k in (removes or "")]
    have_remarks = remarks_before is not None and remarks_after is not None
    rb, ra = remarks_before or {}, remarks_after or {}
    seen, parts = [], []
    for k in named:
        if k in REMARK_DETECTORS:
            if have_remarks:
                seen.append(k)
                parts.append(f"{k} {rb.get(k, 0)} -> {ra.get(k, 0)}")
            else:
                parts.append(f"{k} not checked (the remark recompile did not run)")
        elif after is not None:
            seen.append(k)
            parts.append(f"{k} {_count(before, k)} -> {_count(after, k)}")
    if after is None:
        parts.insert(0, "the function's symbol is not in the new build (inlined into its callers or renamed)")
    if not seen:
        if after is not None:
            tb = sum(_count(before, k) for k in DISASM_DETECTORS)
            ta = sum(_count(after, k) for k in DISASM_DETECTORS)
            parts.append(f"all loop-call detectors {tb} -> {ta}")
        if have_remarks:
            parts.append("compiler remarks " + ", ".join(f"{k} {rb.get(k, 0)} -> {ra.get(k, 0)}"
                                                          for k in REMARK_DETECTORS))
        return {"named": named, "gone": None, "detail": "; ".join(parts)}

    def now_count(k):
        return ra.get(k, 0) if k in REMARK_DETECTORS else _count(after, k)

    def was_count(k):
        return rb.get(k, 0) if k in REMARK_DETECTORS else _count(before, k)
    gone = all(now_count(k) < was_count(k) or now_count(k) == 0 for k in seen)
    return {"named": named, "gone": gone, "detail": "; ".join(parts)}


def assembly_check(base_so, new_so, symbol, removes, remarks_before=None, remarks_after=None):
    from audits import compiled_code as cc
    if not symbol:
        return {"named": [], "gone": None, "detail": "no symbol recorded for the function"}
    b = cc.parse_objdump(cc.disassemble(base_so, symbol))
    if not b:
        return {"named": [], "gone": None, "detail": "the function's symbol is not in the base build"}
    n = cc.parse_objdump(cc.disassemble(new_so, symbol))
    return assembly_verdict(cc.detect(b), cc.detect(n) if n else None, removes, remarks_before, remarks_after)


# ---------------------------------------------------------------- compiler remarks

COMPILE_LINE = re.compile(r"(?:^|\s)-c\s+(\S+\.cpp)(?:\s|$)")


def any_compile_command(log):
    """(argv, the .cpp it compiles) for the first C++ compile line in an R CMD INSTALL log; the
    unity build compiles unity_NN.cpp with the same flags every member file gets."""
    for line in (log or "").splitlines():
        m = COMPILE_LINE.search(line)
        if m:
            try:
                return shlex.split(line.strip()), m.group(1)
            except ValueError:
                continue
    return None, None


def function_range(p, patched_text):
    """The changed function's lines in the tree the remarks are counted in: the stage-2 range at
    base; with the change, shifted by the edit's change in line count."""
    start, end = int(p.get("start_line") or 1), int(p.get("end_line") or 1)
    if patched_text is None:
        return start, end
    new = p.get("new_code") or ""
    k = patched_text.find(new) if new else -1
    if k < 0:
        return start, end
    edit_line = patched_text[:k].count("\n") + 1
    delta = new.count("\n") - (p.get("old_code") or "").count("\n")
    if edit_line < start:
        return start + delta, end + delta
    if edit_line <= end:
        return start, end + delta
    return start, end


def count_remarks(cmd, cpp, src_dir, source_name, start, end, work):
    from audits import compiled_code as cc
    clang = "clang" in Path(cmd[0]).name
    argv, old = list(cmd), None
    for i, t in enumerate(argv):
        if t.endswith(".cpp") and i > 0 and argv[i - 1] == "-c":
            old = i
    if old is None:
        raise RuntimeError("no -c <file>.cpp in the compile command")
    argv[old] = cpp
    info = Path(work) / "opt-info.txt"
    info.unlink(missing_ok=True)
    r = subprocess.run(cc.with_opt_info(argv, Path(work) / "x.o", info, clang), cwd=src_dir,
                       capture_output=True, text=True, timeout=1800)
    if r.returncode:
        raise RuntimeError(f"the recompile of {cpp} failed: {(r.stderr or '').strip()[-300:]}")
    text = (info.read_text() if info.exists() else "") + ("\n" + (r.stderr or "") if clang else "")
    vec, inl = cc.split_opt_info(cc.parse_opt_info(text, source_name, start, end, limit=400))
    return {"loop_not_vectorized": len(vec), "call_not_inlined": len(inl), "lines": (vec + inl)[:20],
            "range": [start, end]}


def cmd_remarks(a):
    props = load_proposals(a.proposals)
    want = props if a.build == "base" else [p for p in props if p["id"] == a.build]
    try:
        log = Path(a.log).read_text(errors="replace")
    except OSError:
        log = ""
    cmd, _ = any_compile_command(log)
    work = Path(a.work)
    work.mkdir(parents=True, exist_ok=True)
    res = {}
    for p in want:
        try:
            if not cmd:
                raise RuntimeError("no compile command in the install log")
            if not p.get("object"):
                raise RuntimeError("no object file recorded for the function")
            cpp = Path(p["object"]).with_suffix(".cpp").name
            src = p.get("source_file") or f"R/EDI/src/{cpp}"
            patched = None if a.build == "base" else (Path(a.repo) / src).read_text()
            start, end = function_range(p, patched)
            res[p["id"]] = count_remarks(cmd, cpp, Path(a.repo) / "R/EDI/src", Path(src).name, start, end, work)
        except (RuntimeError, OSError, subprocess.TimeoutExpired) as e:
            res[p["id"]] = {"error": str(e)[:400]}
    Path(a.out).write_text(json.dumps(res, indent=1))
    print(json.dumps({k: {x: v.get(x) for x in ("loop_not_vectorized", "call_not_inlined", "error") if x in v}
                      for k, v in res.items()}))
    return 0


# ---------------------------------------------------------------- bench

def abba_order(blocks):
    """[(block, build)] in run order: A B B A per block."""
    return [(b, x) for b in range(blocks) for x in ("A", "B", "B", "A")]


def block_diffs(times):
    """times: {block: {"A": [t, t], "B": [t, t]}} -> [log(mean B) - log(mean A)] per complete block."""
    d = []
    for b in sorted(times):
        A, B = times[b].get("A", []), times[b].get("B", [])
        if len(A) == 2 and len(B) == 2 and min(A + B) > 0:
            d.append(math.log(sum(B) / 2) - math.log(sum(A) / 2))
    return d


def summarize(diffs, boot=BOOT, seed=SEED):
    """Median block difference and its 95% bootstrap interval, as time ratios new/base."""
    if not diffs:
        return None
    rng = random.Random(seed)
    meds = sorted(statistics.median(rng.choices(diffs, k=len(diffs))) for _ in range(boot))
    lo, hi = meds[int(0.025 * boot)], meds[min(boot - 1, int(0.975 * boot))]
    return {"ratio": math.exp(statistics.median(diffs)), "lo": math.exp(lo), "hi": math.exp(hi),
            "blocks": len(diffs)}


def new_failures(tests, base_tests):
    """The proposal build's failed test files that pass on base. Without base results every
    failure counts."""
    failed = list((tests or {}).get("failed", []))
    if not base_tests or base_tests.get("status") not in ("pass", "fail"):
        return failed
    old = set(base_tests.get("failed", []))
    return [f for f in failed if f not in old]


def decide(v):
    """Verdict dict -> (keep, reason)."""
    if v.get("error"):
        return False, v["error"]
    t = v.get("tests", {})
    if t.get("status") == "fail":
        new = new_failures(t, v.get("base_tests"))
        if new:
            return False, "related tests failed: " + ", ".join(new[:5])
    elif t.get("status") not in ("pass", "none"):
        return False, "the related tests did not run"
    if not v.get("equal"):
        return False, "results changed: " + v.get("equal_detail", "not equal under D2")
    s = v.get("timing")
    if not s:
        return False, "no complete ABBA block"
    pct = lambda r: f"{(1 - r) * 100:+.1f}%"
    span = f"{pct(s['ratio'])} faster (95% interval {pct(s['hi'])} to {pct(s['lo'])})"
    if s["hi"] <= 1 - MIN_GAIN:
        return True, span
    if s["lo"] >= 1:
        return False, "slower: " + span
    return False, f"not clearly faster (needs {MIN_GAIN:.0%} at the interval's upper end): " + span


COMPARE_R = r"""
a = readRDS(commandArgs(TRUE)[1]); b = readRDS(commandArgs(TRUE)[2]); tol = as.numeric(commandArgs(TRUE)[3])
worst = 0; msg = character()
walk = function(x, y, path) {
	if (!identical(class(x), class(y)) || length(x) != length(y)) { msg <<- c(msg, paste0(path, ": type or length differs")); return() }
	if (is.list(x)) { for (i in seq_along(x)) walk(x[[i]], y[[i]], paste0(path, "[[", i, "]]")); return() }
	if (is.environment(x) || is.function(x)) return()
	if (is.double(x) || is.complex(x)) {
		fx = is.finite(x); fy = is.finite(y)
		if (!identical(fx, fy) || !identical(x[!fx], y[!fy])) { msg <<- c(msg, paste0(path, ": non-finite values differ")); return() }
		r = abs(x[fx] - y[fy]) / pmax(1, abs(x[fx]))
		if (length(r)) worst <<- max(worst, r)
		if (length(r) && max(r) > tol) msg <<- c(msg, sprintf("%s: moved by %.3g (relative)", path, max(r)))
	} else if (!identical(unclass(x), unclass(y))) msg <<- c(msg, paste0(path, ": differs (must be exact)"))
}
invisible(walk(a, b, "result"))
cat(if (length(msg)) paste(head(msg, 3), collapse = "; ") else sprintf("OK %.3g", worst))
"""


def compare_results(a_rds, b_rds, tol=FLOAT_TIER):
    r = subprocess.run(["Rscript", "-e", COMPARE_R, a_rds, b_rds, str(tol)], capture_output=True, text=True,
                       timeout=600)
    txt = (r.stdout or "").strip() or (r.stderr or "").strip()[-300:]
    return (r.returncode == 0 and txt.startswith("OK")), txt


def run_once(lib, code, outj, rds=None, timeout=900):
    cmd = ["Rscript", str(BENCH_R), lib, code, outj] + ([rds] if rds else [])
    env = {**os.environ, "OMP_NUM_THREADS": "1", "OPENBLAS_NUM_THREADS": "1", "MKL_NUM_THREADS": "1"}
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, env=env)
    if r.returncode:
        raise RuntimeError((r.stderr or r.stdout or "").strip()[-600:])
    return json.loads(Path(outj).read_text())["per_call"]


def _remarks_for(path, pid):
    """The remark counts a build's `remarks` step wrote for one proposal, or None."""
    try:
        r = json.loads(Path(path).read_text()).get(pid)
    except (OSError, ValueError, AttributeError):
        return None
    return r if r and "error" not in r else None


def cmd_bench(a):
    props = {p["id"]: p for p in load_proposals(a.proposals)}
    p = props[a.id]
    work = Path(a.work)
    work.mkdir(parents=True, exist_ok=True)
    v = {"id": a.id, "unit": p.get("unit"), "finding_id": p.get("finding_id")}
    try:
        v["tests"] = json.loads(Path(a.tests).read_text())
    except (OSError, ValueError):
        v["tests"] = {"status": "missing"}
    try:
        v["base_tests"] = json.loads(Path(a.base_tests).read_text()) if a.base_tests else None
    except (OSError, ValueError):
        v["base_tests"] = None
    if v["tests"].get("status") == "fail" and v["base_tests"]:
        v["tests_also_fail_on_base"] = [f for f in v["tests"].get("failed", [])
                                        if f in set(v["base_tests"].get("failed", []))]
    code = work / "bench.R"
    code.write_text(p.get("bench_code") or "")
    libs = {"A": a.base_lib, "B": a.new_lib}
    try:
        if not (p.get("bench_code") or "").strip():
            raise RuntimeError("the proposal has no bench code")
        if not Path(libs["B"]).is_dir():
            raise RuntimeError("the build with the change failed (see the verify-build job)")
        try:
            run_once(libs["A"], str(code), str(work / "a.json"), str(work / "a.rds"))
        except RuntimeError as e:
            raise RuntimeError(f"the bench code fails on base: {e}") from None
        try:
            run_once(libs["B"], str(code), str(work / "b.json"), str(work / "b.rds"))
        except RuntimeError as e:
            raise RuntimeError(f"the bench code fails with the change: {e}") from None
        v["equal"], v["equal_detail"] = compare_results(str(work / "a.rds"), str(work / "b.rds"))
        times = {}
        if v["equal"]:
            for k, (b, x) in enumerate(abba_order(a.blocks)):
                t = run_once(libs[x], str(code), str(work / f"t{k}.json"))
                times.setdefault(b, {}).setdefault(x, []).append(t)
        v["times"] = {str(b): t for b, t in times.items()}
        v["timing"] = summarize(block_diffs(times))
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        v["error"] = str(e)[:800]
    so = lambda lib: str(Path(lib) / "EDI" / "libs" / "EDI.so")
    if Path(so(libs["A"])).is_file() and Path(so(libs["B"])).is_file():
        try:
            rem = lambda lib: _remarks_for(Path(lib) / "remarks.json", a.id)
            v["assembly"] = assembly_check(so(libs["A"]), so(libs["B"]), p.get("symbol"), p.get("removes"),
                                           rem(libs["A"]), rem(libs["B"]))
        except Exception as e:     # reported, never a gate
            v["assembly"] = {"named": [], "gone": None, "detail": f"not checked: {e}"[:300]}
    v["keep"], v["reason"] = decide(v)
    Path(a.out).write_text(json.dumps(v, indent=1))
    print(json.dumps({k: v.get(k) for k in ("id", "keep", "reason")}))
    return 0


# ---------------------------------------------------------------- report

def render(props, verdicts, run_url=""):
    kept = [p for p in props if verdicts.get(p["id"], {}).get("keep")]
    lines = ["## Compiled-code audit: benchmark check", "",
             f"Each proposal was built on its own on top of the run's commit, its related tests were run, "
             f"its bench code was checked for equal results under the D2 closed-form tier "
             f"(doubles within {FLOAT_TIER:g} relative, everything else exact) and timed in {BLOCKS} "
             f"ABBA blocks against the unchanged build on one runner. A proposal is kept only if the "
             f"upper end of the 95% interval is at least {MIN_GAIN:.0%} faster. A related test that also "
             f"fails on the unchanged build does not drop a proposal. The assembly column reruns the "
             f"disassembly detectors and the compiler's missed-vectorization and missed-inlining remarks on "
             f"the changed function in both builds; it is reported, not a gate.", "",
             "| | Function | File | Verdict | Detail | Assembly |", "|---|---|---|---|---|---|"]
    for p in props:
        v = verdicts.get(p["id"], {"reason": "no verdict (the bench job did not finish)"})
        fn = (p.get("function") or p.get("unit") or "").replace("|", "\\|")[:80]
        asm = v.get("assembly") or {}
        mark = {True: "finding gone: ", False: "finding still there: "}.get(asm.get("gone"), "")
        reason = v.get("reason", "")
        if v.get("tests_also_fail_on_base"):
            reason += " (also failing on base, not counted: " + ", ".join(v["tests_also_fail_on_base"][:3]) + ")"
        lines.append(f"| {p['id']} | `{fn}` | `{p.get('file', '')}` | "
                     f"{'kept' if v.get('keep') else 'dropped'} | {reason.replace('|', '/')} | "
                     f"{(mark + asm.get('detail', 'not checked')).replace('|', '/')} |")
    lines += ["", f"{len(kept)} of {len(props)} kept."]
    if kept:
        lines += ["", "### Kept changes", ""]
        for p in kept:
            lines += [f"- **{p['id']}** `{p.get('file')}`: {p.get('text', '').strip()}",
                      f"  - Removes: {p.get('removes', '')}. Risk to results: {p.get('risk_to_results', '')}"]
    if run_url:
        lines += ["", f"Run: {run_url}"]
    return "\n".join(lines) + "\n", kept


OPT_DOC = "R/package_metadata/audits/further_optimizations.md"
OPT_HEADING = "## Compiled-code audit: kept changes"
OPT_INTRO = (
    "Changes the compiled-code audit (`.github/workflows/audit-compiled-code.yml`) kept after its "
    "benchmark check: no related test newly failed, results agreed under the D2 closed-form tier, and the "
    "upper end of the 95% interval of the time ratio (new / base, 20 ABBA blocks on one runner) was at "
    "least 2% faster. The verify job adds a row in the audit's PR, so a row reaches `main` only if the PR "
    "is merged. Plan: `new_feature_plans/v1_0_6/audit_jobs_framework.md` (Part 5).")
OPT_TABLE = ["| Date | Function | File | Change | Time new / base (95% interval) | Removes | Assembly | PR |",
             "|---|---|---|---|---|---|---|---|"]


def opt_rows(kept, verdicts, date, pr_url):
    cell = lambda x: " ".join(str(x or "").split()).replace("|", "/")
    rows = []
    for p in kept:
        v = verdicts.get(p["id"], {})
        t = v.get("timing") or {}
        time = (f"{t['ratio']:.3f} ({t['lo']:.3f} to {t['hi']:.3f})" if t else "")
        asm = (v.get("assembly") or {}).get("detail", "not checked")
        fn = cell(p.get("function") or p.get("unit"))[:80]
        rows.append(f"| {date} | `{fn}` | `{cell(p.get('file'))}` | {cell(p.get('text'))[:300]} | {time} | "
                    f"{cell(p.get('removes'))[:200]} | {cell(asm)[:200]} | {pr_url} |")
    return rows


def record_kept(doc_path, kept, verdicts, date, pr_url):
    """Add one row per kept change to the compiled-code section of further_optimizations.md,
    creating the section at the end of the file the first time."""
    path = Path(doc_path)
    text = path.read_text() if path.is_file() else "# Further Optimizations\n"
    rows = opt_rows(kept, verdicts, date, pr_url)
    if not rows:
        return False
    if OPT_HEADING not in text:
        text = text.rstrip("\n") + "\n\n" + OPT_HEADING + "\n\n" + OPT_INTRO + "\n\n" + "\n".join(OPT_TABLE) + "\n"
    head, _, rest = text.partition(OPT_HEADING)
    nxt = rest.find("\n## ")
    section, tail = (rest, "") if nxt < 0 else (rest[:nxt + 1], rest[nxt + 1:])
    section = section.rstrip("\n") + "\n" + "\n".join(rows) + "\n"
    path.write_text(head + OPT_HEADING + section + ("\n" + tail if tail else ""))
    return True


def gh(*args, check=True):
    r = subprocess.run(["gh", *args], capture_output=True, text=True)
    if check and r.returncode:
        raise RuntimeError(f"gh {' '.join(args[:3])}: {r.stderr.strip()}")
    return r.stdout.strip()


def cmd_report(a):
    props = load_proposals(a.proposals)
    verdicts = {}
    for f in Path(a.verdicts).glob("**/verdict-*.json"):
        try:
            v = json.loads(f.read_text())
            verdicts[v["id"]] = v
        except (OSError, ValueError, KeyError):
            continue
    run_url = os.environ.get("GITHUB_SERVER_URL", "") and (
        f"{os.environ['GITHUB_SERVER_URL']}/{os.environ.get('GITHUB_REPOSITORY')}/actions/runs/"
        f"{os.environ.get('GITHUB_RUN_ID')}")
    body, kept = render(props, verdicts, run_url)
    Path(a.out).write_text(body)
    if not a.publish:
        print(body)
        return 0
    pr = gh("pr", "list", "--head", BRANCH, "--state", "open", "--json", "number", "--jq",
            ".[0].number // empty", check=False)
    if not pr:
        print("no open PR for the branch; the result is in the job summary only")
        return 0
    authors = gh("pr", "view", pr, "--json", "commits", "--jq",
                 "[.commits[].authors[].login] | unique | join(\",\")", check=False)
    humans = [x for x in authors.split(",") if x and x not in ("github-actions", "github-actions[bot]",
                                                               "app/github-actions")]
    if humans:
        gh("pr", "comment", pr, "--body", body + "\nThe branch has commits by " + ", ".join(humans)
           + ", so it was not rewritten.")
        return 0
    if not kept:
        gh("pr", "comment", pr, "--body", body)
        gh("pr", "close", pr)
        print(f"PR #{pr} closed: nothing kept")
        return 0
    g = lambda *x: subprocess.run(["git", *x], cwd=a.repo, check=True, capture_output=True, text=True)
    g("config", "user.name", BOT_NAME)
    g("config", "user.email", BOT_EMAIL)
    g("switch", "-C", BRANCH, a.sha)
    bad = [e for _, e in apply_proposals(a.repo, kept) if e]
    if bad:
        raise RuntimeError("kept proposals no longer apply together: " + "; ".join(bad))
    repo_url = f"{os.environ.get('GITHUB_SERVER_URL', 'https://github.com')}/{os.environ.get('GITHUB_REPOSITORY', '')}"
    import datetime as _dt
    record_kept(Path(a.repo) / OPT_DOC, kept, verdicts, _dt.datetime.now(_dt.timezone.utc).date().isoformat(),
                f"[#{pr}]({repo_url}/pull/{pr})")
    g("add", "-A")
    g("commit", "-qm", f"Compiled-code audit: {len(kept)} benchmarked change(s)\n\n{run_url}")
    g("push", "--force", "origin", f"{BRANCH}:{BRANCH}")
    old = gh("pr", "view", pr, "--json", "body", "--jq", ".body", check=False)
    gh("pr", "edit", pr, "--body", (body + "\n---\n\n" + old)[:60000])
    gh("pr", "ready", pr, check=False)
    print(f"PR #{pr}: {len(kept)} of {len(props)} kept, marked ready")
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("plan")
    s.add_argument("--followup", required=True)
    s.add_argument("--github-output", default=os.environ.get("GITHUB_OUTPUT"))
    s = sub.add_parser("patch")
    s.add_argument("--proposals", required=True)
    s.add_argument("--ids", required=True)
    s.add_argument("--repo", required=True)
    s = sub.add_parser("select")
    s.add_argument("--proposals", required=True)
    s.add_argument("--build", required=True, help="base or a proposal id")
    s.add_argument("--root", required=True)
    s.add_argument("--out", required=True)
    s.add_argument("--budget", type=int, default=900)
    s = sub.add_parser("tests-json")
    s.add_argument("--exit-code", type=int, required=True)
    s.add_argument("--results", required=True, help="the run_shard.R artifact directory")
    s.add_argument("--out", required=True)
    s = sub.add_parser("remarks")
    s.add_argument("--proposals", required=True)
    s.add_argument("--build", required=True, help="base or a proposal id")
    s.add_argument("--repo", required=True, help="the checkout (patched for a proposal build)")
    s.add_argument("--log", required=True, help="the build's R CMD INSTALL output")
    s.add_argument("--work", required=True)
    s.add_argument("--out", required=True)
    s = sub.add_parser("bench")
    s.add_argument("--proposals", required=True)
    s.add_argument("--id", required=True)
    s.add_argument("--base-lib", required=True)
    s.add_argument("--new-lib", required=True)
    s.add_argument("--tests", required=True)
    s.add_argument("--base-tests", default="", help="base's tests.json (failures there are not counted)")
    s.add_argument("--work", required=True)
    s.add_argument("--out", required=True)
    s.add_argument("--blocks", type=int, default=BLOCKS)
    s = sub.add_parser("report")
    s.add_argument("--proposals", required=True)
    s.add_argument("--verdicts", required=True)
    s.add_argument("--repo", required=True)
    s.add_argument("--sha", required=True)
    s.add_argument("--out", required=True)
    s.add_argument("--publish", action="store_true")
    a = ap.parse_args(argv)
    return {"plan": cmd_plan, "patch": cmd_patch, "select": cmd_select, "tests-json": cmd_tests_json,
            "remarks": cmd_remarks,
            "bench": cmd_bench, "report": cmd_report}[a.cmd](a)


if __name__ == "__main__":
    sys.exit(main())
