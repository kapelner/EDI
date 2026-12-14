"""Tests for compiled_code_verify.py (the compiled-code audit's benchmark check). No network, no EDI.

Run: cd .github/scripts && python3 test_compiled_code_verify.py
"""
import json
import math
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

import compiled_code_verify as cv

HAVE_R = shutil.which("Rscript") is not None


def prop(pid, old="a = 1;", new="a = 2;", file="R/EDI/src/x.cpp", **kw):
    return {"id": pid, "unit": f"{file}::f", "function": "f(int)", "file": file, "old_code": old,
            "new_code": new, "bench_code": "bench_setup = function() 1\nbench_run = function(d) d\n",
            "text": "hoist", "removes": "libm_in_loop exp", "risk_to_results": "none", **kw}


class PlanAndPatch(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        (self.tmp / "R/EDI/src").mkdir(parents=True)
        (self.tmp / "R/EDI/src/x.cpp").write_text("int f() {\n  a = 1;\n  b = 1;\n}\n")

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def test_plan_outputs(self):
        fu = self.tmp / "fu"
        fu.mkdir()
        (fu / "proposals.json").write_text(json.dumps([prop("p1"), prop("p2", old="b = 1;")]))
        gho = self.tmp / "out.txt"
        cv.main(["plan", "--followup", str(fu), "--github-output", str(gho)])
        kv = dict(l.split("=", 1) for l in gho.read_text().splitlines())
        self.assertEqual(kv["has"], "true")
        self.assertEqual(json.loads(kv["builds"]), ["base", "p1", "p2"])
        self.assertEqual(json.loads(kv["proposals"]), ["p1", "p2"])

    def test_plan_without_artifact(self):
        gho = self.tmp / "out.txt"
        cv.main(["plan", "--followup", str(self.tmp / "missing"), "--github-output", str(gho)])
        self.assertIn("has=false", gho.read_text())

    def test_patch_one_and_two(self):
        pj = self.tmp / "p.json"
        pj.write_text(json.dumps([prop("p1"), prop("p2", old="b = 1;", new="b = 3;")]))
        self.assertEqual(cv.main(["patch", "--proposals", str(pj), "--ids", "p2", "--repo", str(self.tmp)]), 0)
        text = (self.tmp / "R/EDI/src/x.cpp").read_text()
        self.assertIn("a = 1;", text)          # only the named proposal
        self.assertIn("b = 3;", text)
        self.assertEqual(cv.main(["patch", "--proposals", str(pj), "--ids", "p1", "--repo", str(self.tmp)]), 0)
        self.assertIn("a = 2;", (self.tmp / "R/EDI/src/x.cpp").read_text())

    def test_patch_that_does_not_apply(self):
        res = cv.apply_proposals(self.tmp, [prop("p1", old="zzz"), prop("p2", file="R/EDI/src/none.cpp")])
        self.assertIn("occurs 0 times", res[0][1])
        self.assertIn("does not exist", res[1][1])
        # two proposals with overlapping old code: the second no longer applies after the first
        res = cv.apply_proposals(self.tmp, [prop("p1"), prop("p2")])
        self.assertIsNone(res[0][1])
        self.assertIn("occurs 0 times", res[1][1])


class Stats(unittest.TestCase):
    def test_abba_order(self):
        self.assertEqual(cv.abba_order(2), [(0, "A"), (0, "B"), (0, "B"), (0, "A"),
                                            (1, "A"), (1, "B"), (1, "B"), (1, "A")])

    def test_block_diffs_cancel_linear_drift(self):
        # runner slows down linearly; B is truly 10% faster: A B B A cancels the drift exactly
        times, k = {}, 0
        for b, x in cv.abba_order(5):
            drift = 1 + 0.01 * k
            times.setdefault(b, {}).setdefault(x, []).append((1.0 if x == "A" else 0.9) * drift)
            k += 1
        for d in cv.block_diffs(times):
            self.assertAlmostEqual(math.exp(d), 0.9, places=2)

    def test_incomplete_block_is_skipped(self):
        self.assertEqual(cv.block_diffs({0: {"A": [1, 1], "B": [1]}}), [])

    def test_summarize_and_decide(self):
        ok = {"tests": {"status": "pass"}, "equal": True}
        fast = cv.summarize([math.log(0.9) + e for e in (-0.01, 0.0, 0.01, -0.005, 0.005) * 4])
        self.assertLess(fast["hi"], 0.98)
        keep, why = cv.decide({**ok, "timing": fast})
        self.assertTrue(keep, why)
        self.assertIn("faster", why)
        noise = cv.summarize([e for e in (-0.05, 0.04, -0.03, 0.05, 0.0) * 4])
        keep, why = cv.decide({**ok, "timing": noise})
        self.assertFalse(keep)
        self.assertIn("not clearly faster", why)
        slow = cv.summarize([math.log(1.1) + e for e in (-0.01, 0.0, 0.01) * 6])
        keep, why = cv.decide({**ok, "timing": slow})
        self.assertFalse(keep)
        self.assertTrue(why.startswith("slower"))

    def test_decide_gates(self):
        t = cv.summarize([math.log(0.8)] * 10)
        self.assertFalse(cv.decide({"error": "boom"})[0])
        self.assertIn("tests failed", cv.decide({"tests": {"status": "fail", "failed": ["t.R"]},
                                                 "equal": True, "timing": t})[1])
        self.assertIn("did not run", cv.decide({"tests": {"status": "missing"}, "equal": True, "timing": t})[1])
        self.assertIn("results changed", cv.decide({"tests": {"status": "pass"}, "equal": False,
                                                    "equal_detail": "moved", "timing": t})[1])
        self.assertTrue(cv.decide({"tests": {"status": "none"}, "equal": True, "timing": t})[0])

    def test_summarize_is_deterministic(self):
        d = [0.01 * i for i in range(-5, 6)]
        self.assertEqual(cv.summarize(d), cv.summarize(d))
        self.assertIsNone(cv.summarize([]))


class Report(unittest.TestCase):
    def test_render(self):
        props = [prop("p1"), prop("p2", old="b = 1;")]
        verdicts = {"p1": {"keep": True, "reason": "+9.8% faster"},
                    "p2": {"keep": False, "reason": "slower: -3.0% faster"}}
        body, kept = cv.render(props, verdicts, "https://x/run")
        self.assertEqual([p["id"] for p in kept], ["p1"])
        self.assertIn("| p1 | `f(int)` | `R/EDI/src/x.cpp` | kept |", body)
        self.assertIn("| p2 |", body)
        self.assertIn("dropped", body)
        self.assertIn("1 of 2 kept", body)

    def test_missing_verdict_is_dropped(self):
        body, kept = cv.render([prop("p1")], {})
        self.assertEqual(kept, [])
        self.assertIn("did not finish", body)

    def test_report_without_publish_writes_the_body(self):
        tmp = Path(tempfile.mkdtemp())
        try:
            (tmp / "p.json").write_text(json.dumps([prop("p1")]))
            (tmp / "v").mkdir()
            (tmp / "v" / "verdict-p1.json").write_text(json.dumps({"id": "p1", "keep": True, "reason": "fast"}))
            cv.main(["report", "--proposals", str(tmp / "p.json"), "--verdicts", str(tmp / "v"),
                     "--repo", str(tmp), "--sha", "HEAD", "--out", str(tmp / "o.md")])
            self.assertIn("1 of 1 kept", (tmp / "o.md").read_text())
        finally:
            shutil.rmtree(tmp)


class BaseTests(unittest.TestCase):
    """Run 46159677888: p1 and p3 were dropped for an R-source guardrail test that already failed on
    main. A failure that also happens on base must not drop a proposal."""
    t = cv.summarize([math.log(0.8)] * 10)

    def test_failure_also_on_base_is_not_counted(self):
        v = {"tests": {"status": "fail", "failed": ["guard.R"]},
             "base_tests": {"status": "fail", "failed": ["guard.R"]}, "equal": True, "timing": self.t}
        keep, why = cv.decide(v)
        self.assertTrue(keep, why)

    def test_new_failure_still_drops(self):
        v = {"tests": {"status": "fail", "failed": ["guard.R", "kernel.R"]},
             "base_tests": {"status": "fail", "failed": ["guard.R"]}, "equal": True, "timing": self.t}
        keep, why = cv.decide(v)
        self.assertFalse(keep)
        self.assertIn("kernel.R", why)
        self.assertNotIn("guard.R", why)

    def test_without_base_results_every_failure_counts(self):
        for base in (None, {"status": "none", "failed": []}, {"status": "missing"}):
            v = {"tests": {"status": "fail", "failed": ["guard.R"]}, "base_tests": base, "equal": True,
                 "timing": self.t}
            self.assertFalse(cv.decide(v)[0], base)

    def test_render_notes_base_failures(self):
        v = {"p1": {"keep": True, "reason": "fast", "tests_also_fail_on_base": ["guard.R"]}}
        body, _ = cv.render([prop("p1")], v)
        self.assertIn("also failing on base, not counted: guard.R", body)


class TestsStatus(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def write(self, rows, failed=None):
        lines = ['"test_file","runtime_tier","elapsed_seconds","status"']
        lines += [f'"{f}","correctness",1,"{st}"' for f, st in rows]
        (self.tmp / "timings.csv").write_text("\n".join(lines) + "\n")
        if failed is not None:
            (self.tmp / "failed_files.txt").write_text("".join(f + "\n" for f in failed))
        return self.tmp / "timings.csv", self.tmp / "failed_files.txt"

    def test_failed_files_named(self):
        # a failed expectation leaves status "complete"; failed_files.txt names the file
        t = cv.tests_status(1, *self.write([("a.R", "complete"), ("b.R", "complete")], ["b.R"]))
        self.assertEqual(t, {"status": "fail", "files": 2, "failed": ["b.R"]})

    def test_pass(self):
        t = cv.tests_status(0, *self.write([("a.R", "complete")], []))
        self.assertEqual(t["status"], "pass")

    def test_killed_file_counts(self):
        t = cv.tests_status(137, *self.write([("a.R", "complete"), ("b.R", "running")], []))
        self.assertEqual(t["failed"], ["b.R"])

    def test_no_rows(self):
        self.assertEqual(cv.tests_status(1, self.tmp / "none.csv", self.tmp / "none.txt")["status"], "none")

    def test_old_runner_without_failed_files(self):
        t = cv.tests_status(1, *self.write([("a.R", "complete"), ("b.R", "error")]))
        self.assertEqual(t["failed"], ["b.R"])

    def test_nonzero_exit_without_a_named_file_fails(self):
        t = cv.tests_status(1, *self.write([("a.R", "complete")], []))
        self.assertEqual(t["status"], "fail")


class Select(unittest.TestCase):
    def test_base_is_the_union_of_the_proposal_selections(self):
        root = Path(__file__).resolve().parents[2]
        if not (root / "R/package_tests/ci/select_pr_coverage_tests.py").is_file():
            self.skipTest("not in the EDI checkout")
        tmp = Path(tempfile.mkdtemp())
        try:
            pj = tmp / "p.json"
            pj.write_text(json.dumps([prop("p1", file="R/EDI/src/generate_permutations.cpp"),
                                      prop("p2", file="R/EDI/src/fast_zero_augmented_poisson.cpp")]))
            sel = {}
            for b in ("p1", "p2", "base"):
                cv.main(["select", "--proposals", str(pj), "--build", b, "--root", str(root),
                         "--out", str(tmp / b)])
                sel[b] = json.loads((tmp / b / "shard-0.json").read_text())["test_files"]
            self.assertEqual(set(sel["base"]), set(sel["p1"]) | set(sel["p2"]))
            self.assertEqual(len(sel["base"]), len(set(sel["base"])))
        finally:
            shutil.rmtree(tmp)


class Assembly(unittest.TestCase):
    before = {"libm_in_loop": {"exp@plt": 2}, "allocation_in_loop": {"_Znwm@plt": 1}}

    def test_named_finding_gone(self):
        after = {"allocation_in_loop": {"_Znwm@plt": 1}}
        v = cv.assembly_verdict(self.before, after, "libm_in_loop: exp called per iteration")
        self.assertTrue(v["gone"])
        self.assertIn("libm_in_loop 2 -> 0", v["detail"])

    def test_named_finding_still_there(self):
        v = cv.assembly_verdict(self.before, self.before, "allocation_in_loop _Znwm")
        self.assertFalse(v["gone"])
        self.assertIn("allocation_in_loop 1 -> 1", v["detail"])

    def test_remark_detector_not_checked(self):
        v = cv.assembly_verdict(self.before, self.before, "loop_not_vectorized at line 40")
        self.assertIsNone(v["gone"])
        self.assertIn("loop_not_vectorized not checked", v["detail"])
        self.assertIn("all loop-call detectors 3 -> 3", v["detail"])

    def test_symbol_gone(self):
        v = cv.assembly_verdict(self.before, None, "libm_in_loop")
        self.assertIsNone(v["gone"])
        self.assertIn("not in the new build", v["detail"])

    def test_render_column(self):
        v = {"p1": {"keep": True, "reason": "fast",
                    "assembly": {"gone": True, "detail": "libm_in_loop 2 -> 0"}}}
        body, _ = cv.render([prop("p1")], v)
        self.assertIn("| Assembly |", body)
        self.assertIn("finding gone: libm_in_loop 2 -> 0 |", body)

    @unittest.skipUnless(shutil.which("objdump") and shutil.which("g++"), "needs objdump and g++")
    def test_on_real_objects(self):
        """Two builds of one function: libm call inside the loop, then hoisted out of it."""
        tmp = Path(tempfile.mkdtemp())
        try:
            src = {"a": "#include <cmath>\nextern \"C\" double f(const double* x, int n, double s)"
                        "{ double t = 0; for (int i = 0; i < n; ++i) t += x[i] * std::exp(s); return t; }\n",
                   "b": "#include <cmath>\nextern \"C\" double f(const double* x, int n, double s)"
                        "{ double e = std::exp(s), t = 0; for (int i = 0; i < n; ++i) t += x[i] * e; return t; }\n"}
            so = {}
            for k, code in src.items():
                (tmp / f"{k}.cpp").write_text(code)
                so[k] = tmp / f"{k}.so"
                # -O0 keeps the exp call where the source puts it
                subprocess.run(["g++", "-O0", "-fPIC", "-shared", "-o", str(so[k]), str(tmp / f"{k}.cpp")], check=True)
            v = cv.assembly_check(str(so["a"]), str(so["b"]), "f", "libm_in_loop exp")
            self.assertTrue(v["gone"], v)
            self.assertIn("libm_in_loop 1 -> 0", v["detail"])
            same = cv.assembly_check(str(so["a"]), str(so["a"]), "f", "libm_in_loop exp")
            self.assertFalse(same["gone"], same)
            self.assertIn("not in the base build", cv.assembly_check(str(so["a"]), str(so["b"]), "nope", "")["detail"])
        finally:
            shutil.rmtree(tmp)


class FurtherOptimizations(unittest.TestCase):
    def test_section_created_then_appended_and_next_section_kept(self):
        tmp = Path(tempfile.mkdtemp())
        try:
            doc = tmp / "fo.md"
            doc.write_text("# Further Optimizations\n\nintro\n\n## Suggested order\n\n1. x\n")
            v = {"p1": {"timing": {"ratio": 0.9, "lo": 0.88, "hi": 0.93},
                        "assembly": {"detail": "libm_in_loop 2 -> 0"}}}
            self.assertTrue(cv.record_kept(doc, [prop("p1")], v, "2026-12-26", "[#9](u)"))
            t = doc.read_text()
            self.assertTrue(t.rstrip().endswith("| 2026-12-26 | `f(int)` | `R/EDI/src/x.cpp` | hoist | 0.900 (0.880 to 0.930) | "
                                                "libm_in_loop exp | libm_in_loop 2 -> 0 | [#9](u) |"))
            self.assertIn("## Suggested order\n\n1. x\n", t)
            # a section added later in the file: rows still go into the compiled-code section
            doc.write_text(t + "\n## Later\n\ntext\n")
            cv.record_kept(doc, [prop("p2", text="second")], {}, "2027-01-23", "[#10](u)")
            t = doc.read_text()
            sec = t.split(cv.OPT_HEADING)[1].split("\n## ")[0]
            self.assertIn("second", sec)
            self.assertIn("2026-12-26", sec)
            self.assertTrue(t.rstrip().endswith("## Later\n\ntext"))
            self.assertEqual(t.count(cv.OPT_HEADING), 1)
            self.assertFalse(cv.record_kept(doc, [], {}, "d", "u"))
        finally:
            shutil.rmtree(tmp)


class Remarks(unittest.TestCase):
    def test_any_compile_command(self):
        log = ("installing\ng++ -std=gnu++17 -I\"/usr/share/R/include\" -DNDEBUG -fpic -O2 -c unity_01.cpp -o unity_01.o\n"
               "g++ -shared -o EDI.so unity_01.o\n")
        cmd, cpp = cv.any_compile_command(log)
        self.assertEqual(cpp, "unity_01.cpp")
        self.assertEqual(cmd[0], "g++")
        self.assertIn("-I/usr/share/R/include", cmd)
        self.assertEqual(cv.any_compile_command("nothing here"), (None, None))

    def test_function_range(self):
        p = prop("p1", old="a = 1;", new="a = 1;\nb = 2;\nc = 3;", start_line=10, end_line=20)
        self.assertEqual(cv.function_range(p, None), (10, 20))                     # base: unchanged
        inside = "\n" * 14 + p["new_code"]                                         # edit at line 15
        self.assertEqual(cv.function_range(p, inside), (10, 22))
        before = "\n" * 2 + p["new_code"]                                          # edit at line 3
        self.assertEqual(cv.function_range(p, before), (12, 22))
        after = "\n" * 30 + p["new_code"]
        self.assertEqual(cv.function_range(p, after), (10, 20))

    def test_verdict_with_remarks(self):
        det = {"libm_in_loop": {"exp": 1}}
        v = cv.assembly_verdict(det, det, "loop_not_vectorized at line 12",
                                {"loop_not_vectorized": 3, "call_not_inlined": 1},
                                {"loop_not_vectorized": 0, "call_not_inlined": 1})
        self.assertTrue(v["gone"])
        self.assertIn("loop_not_vectorized 3 -> 0", v["detail"])
        v = cv.assembly_verdict(det, det, "libm_in_loop exp", {"loop_not_vectorized": 1}, {"loop_not_vectorized": 1})
        self.assertFalse(v["gone"])
        v = cv.assembly_verdict(det, det, "something else", {"loop_not_vectorized": 2}, {"loop_not_vectorized": 1})
        self.assertIsNone(v["gone"])
        self.assertIn("compiler remarks loop_not_vectorized 2 -> 1", v["detail"])

    @unittest.skipUnless(shutil.which("g++"), "needs g++")
    def test_remarks_step_on_a_real_compile(self):
        """A loop with an early exit is not vectorized; the patched loop is. The count is taken from
        the build's own compile line (a unity wrapper here), with the file swapped in."""
        tmp = Path(tempfile.mkdtemp())
        try:
            src = tmp / "repo/R/EDI/src"
            src.mkdir(parents=True)
            pad = "// pad\n" * 3
            old = ("for (int i = 0; i < n; ++i) { if (x[i] < 0) break; y[i] = x[i] * 2; }")
            new = ("for (int i = 0; i < n; ++i) { y[i] = x[i] * 2; }")
            code = pad + "void f(const int* __restrict x, int* __restrict y, int n) {\n  " + old + "\n}\n"
            (src / "k.cpp").write_text(code)
            log = tmp / "install.log"
            log.write_text("g++ -O3 -fPIC -c unity_01.cpp -o unity_01.o\n")
            p = prop("p1", file="R/EDI/src/k.cpp", old=old, new=new, object="k.o",
                     source_file="R/EDI/src/k.cpp", start_line=4, end_line=6)
            pj = tmp / "p.json"
            pj.write_text(json.dumps([p]))
            outs = {}
            for build in ("base", "p1"):
                if build == "p1":
                    cv.apply_proposals(tmp / "repo", [p])
                cv.main(["remarks", "--proposals", str(pj), "--build", build, "--repo", str(tmp / "repo"),
                         "--log", str(log), "--work", str(tmp / f"w-{build}"), "--out", str(tmp / f"{build}.json")])
                outs[build] = json.loads((tmp / f"{build}.json").read_text())["p1"]
            self.assertNotIn("error", outs["base"], outs["base"])
            self.assertGreater(outs["base"]["loop_not_vectorized"], 0, outs["base"])
            self.assertLess(outs["p1"]["loop_not_vectorized"], outs["base"]["loop_not_vectorized"], outs)
            # no compile line in the log: an error per proposal, never a crash
            log.write_text("nothing\n")
            cv.main(["remarks", "--proposals", str(pj), "--build", "base", "--repo", str(tmp / "repo"),
                     "--log", str(log), "--work", str(tmp / "w3"), "--out", str(tmp / "e.json")])
            self.assertIn("no compile command", json.loads((tmp / "e.json").read_text())["p1"]["error"])
            self.assertIsNone(cv._remarks_for(tmp / "e.json", "p1"))
            self.assertIsNotNone(cv._remarks_for(tmp / "base.json", "p1"))
        finally:
            shutil.rmtree(tmp)


@unittest.skipUnless(HAVE_R, "Rscript not installed")
class CompareResults(unittest.TestCase):
    def rds(self, expr):
        f = tempfile.NamedTemporaryFile(suffix=".rds", delete=False).name
        subprocess.run(["Rscript", "-e", f"saveRDS({expr}, {json.dumps(f)})"], check=True)
        return f

    def test_tiers(self):
        base = self.rds("list(est = c(1.5, 2e6), n = 10L, ok = TRUE, lab = 'a', ci = c(-Inf, NA))")
        same = self.rds("list(est = c(1.5 + 1e-12, 2e6 * (1 + 1e-12)), n = 10L, ok = TRUE, lab = 'a', ci = c(-Inf, NA))")
        moved = self.rds("list(est = c(1.5 + 1e-6, 2e6), n = 10L, ok = TRUE, lab = 'a', ci = c(-Inf, NA))")
        other_int = self.rds("list(est = c(1.5, 2e6), n = 11L, ok = TRUE, lab = 'a', ci = c(-Inf, NA))")
        other_na = self.rds("list(est = c(1.5, 2e6), n = 10L, ok = TRUE, lab = 'a', ci = c(-Inf, 0))")
        self.assertTrue(cv.compare_results(base, same)[0])
        ok, why = cv.compare_results(base, moved)
        self.assertFalse(ok)
        self.assertIn("moved by", why)
        self.assertIn("must be exact", cv.compare_results(base, other_int)[1])
        self.assertIn("non-finite", cv.compare_results(base, other_na)[1])

    def test_bench_script_parses(self):
        r = subprocess.run(["Rscript", "-e", f"invisible(parse({json.dumps(str(cv.BENCH_R))}))"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)


if __name__ == "__main__":
    unittest.main(verbosity=1)
