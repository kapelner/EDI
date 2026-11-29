"""Planted-violation tests for scripts/check_cpp_safety.py (v1.1.0-TODO-275).

Each rule must fail on its planted violation and pass the allowed patterns, and the allowlist
must stay honest. Snippets are written to a scratch directory under $TMPDIR, never into
R/EDI/src.

Run: python3 scripts/test_check_cpp_safety.py
"""
import contextlib
import io
import os
import sys
import tempfile
import textwrap
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check_cpp_safety as checker  # noqa: E402

HEADER = "file,rule,match,reason\n"


class CppSafetyCheckTests(unittest.TestCase):

    def run_checker(self, files, allowlist=HEADER):
        if isinstance(files, str):
            files = {"planted.cpp": files}
        with tempfile.TemporaryDirectory(dir=os.environ.get("TMPDIR")) as tmp:
            src = os.path.join(tmp, "src")
            os.mkdir(src)
            for name, body in files.items():
                with open(os.path.join(src, name), "w") as fh:
                    fh.write(textwrap.dedent(body))
            allow = os.path.join(tmp, "allow.csv")
            with open(allow, "w") as fh:
                fh.write(allowlist)
            err = io.StringIO()
            with contextlib.redirect_stderr(err), contextlib.redirect_stdout(io.StringIO()):
                status = checker.main([src, "--allowlist", allow])
            return status, err.getvalue()

    def assert_flags(self, source, rule):
        status, err = self.run_checker(source)
        self.assertEqual(status, 1, err)
        self.assertIn("[%s]" % rule, err)
        return err

    def assert_clean(self, source):
        status, err = self.run_checker(source)
        self.assertEqual(status, 0, err)

    # --- r-api-in-omp -------------------------------------------------------------------
    def test_rcpp_stop_in_region(self):
        self.assert_flags("""
            void f(int n) {
            #pragma omp parallel for
                for (int i = 0; i < n; i++) { if (i < 0) Rcpp::stop("bad"); }
            }""", "r-api-in-omp")

    def test_r_vector_in_region_with_if_clause_and_nested_braces(self):
        self.assert_flags("""
            void f(int n, int nc) {
            #pragma omp parallel for schedule(dynamic) if(nc > 1) num_threads(nc)
                for (int i = 0; i < n; i++) {
                    if (i) { { NumericVector v(3); } }
                }
            }""", "r-api-in-omp")

    def test_omp_for_inside_parallel_block(self):
        self.assert_flags("""
            void f(int n) {
            #pragma omp parallel
              {
                double s = 0;
            #pragma omp for
                for (int i = 0; i < n; i++) s += i;
                Rcpp::Rcout << s;
              }
            }""", "r-api-in-omp")

    def test_global_unif_rand_in_region(self):
        self.assert_flags("""
            void f(int n, double* out) {
            #pragma omp parallel for
                for (int i = 0; i < n; i++) out[i] = ::unif_rand();
            }""", "r-api-in-omp")

    def test_r_rng_in_region(self):
        self.assert_flags("""
            void f(int n, double* out) {
            #pragma omp parallel for
                for (int i = 0; i < n; i++) out[i] = R::runif(0, 1);
            }""", "r-api-in-omp")

    def test_member_unif_rand_rmath_and_constants_are_fine(self):
        self.assert_clean("""
            void f(int n, double* out, edi_rng::RRng& rng) {
            #pragma omp parallel for
                for (int i = 0; i < n; i++) {
                    out[i] = rng.unif_rand() + R::pnorm(0.0, 0.0, 1.0, 1, 0);
                    if (ISNAN(out[i])) out[i] = R_NaN;
                    std::vector<double> warning(2); int stop = 0; (void)stop;
                }
            }""")

    def test_r_api_in_region_cannot_be_allowlisted(self):
        src = """
            void f(int n) {
            #pragma omp parallel for
                for (int i = 0; i < n; i++) Rcpp::checkUserInterrupt();
            }"""
        status, err = self.run_checker(src, HEADER + "planted.cpp,r-api-in-omp,checkUserInterrupt,because\n")
        self.assertEqual(status, 1)
        self.assertIn("cannot be allowlisted", err)

    # --- throw-in-omp -------------------------------------------------------------------
    def test_throw_in_region(self):
        self.assert_flags("""
            void f(int n) {
            #pragma omp parallel for
                for (int i = 0; i < n; i++) { if (i > n) throw std::runtime_error("x"); }
            }""", "throw-in-omp")

    def test_vector_at_in_region(self):
        self.assert_flags("""
            void f(std::vector<double>& v, int n) {
            #pragma omp parallel for
                for (int i = 0; i < n; i++) v.at(i) = 1.0;
            }""", "throw-in-omp")

    def test_throw_caught_inside_region_is_fine(self):
        self.assert_clean("""
            void f(std::vector<double>& v, int n) {
            #pragma omp parallel for
                for (int i = 0; i < n; i++) {
                    try { v.at(i) = 1.0; } catch (...) { v[0] = 0.0; }
                }
            }""")

    # --- *-via-call ---------------------------------------------------------------------
    def test_r_api_reached_through_two_calls(self):
        err = self.assert_flags({
            "a.h": """
                inline void poll() { Rcpp::checkUserInterrupt(); }
                inline double step(double x) { poll(); return x; }
                """,
            "b.cpp": """
                #include "a.h"
                void f(int n, double* out) {
                #pragma omp parallel for
                    for (int i = 0; i < n; i++) out[i] = step(out[i]);
                }"""}, "r-api-via-call")
        self.assertIn("step() -> poll()", err)

    def test_level_guard_makes_a_callee_safe(self):
        self.assert_clean({
            "a.h": """
                inline void poll() {
                #ifdef _OPENMP
                    if (omp_get_level() > 0) return;
                #endif
                    Rcpp::checkUserInterrupt();
                }""",
            "b.cpp": """
                #include "a.h"
                void f(int n) {
                #pragma omp parallel for
                    for (int i = 0; i < n; i++) poll();
                }"""})

    def test_in_parallel_and_thread_num_guards_are_not_enough(self):
        for guard in ("if (omp_in_parallel()) return;", "if (omp_get_thread_num() != 0) return;"):
            with self.subTest(guard=guard):
                self.assert_flags({
                    "a.h": "inline void poll() { %s Rcpp::checkUserInterrupt(); }\n" % guard,
                    "b.cpp": """
                        void f(int n) {
                        #pragma omp parallel for
                            for (int i = 0; i < n; i++) poll();
                        }"""}, "r-api-via-call")

    def test_throw_reached_through_a_call(self):
        self.assert_flags({
            "a.h": "inline int check(int x) { if (x < 0) throw std::invalid_argument(\"neg\"); return x; }\n",
            "b.cpp": """
                void f(int n, int* out) {
                #pragma omp parallel for
                    for (int i = 0; i < n; i++) out[i] = check(i);
                }"""}, "throw-via-call")

    def test_callee_that_catches_its_own_throw_is_fine(self):
        self.assert_clean({
            "a.h": """
                inline int check(int x) {
                    try { if (x < 0) throw std::invalid_argument("neg"); } catch (const std::exception& e) { return 0; }
                    return x;
                }""",
            "b.cpp": """
                void f(int n, int* out) {
                #pragma omp parallel for
                    for (int i = 0; i < n; i++) out[i] = check(i);
                }"""})

    def test_argument_count_picks_the_overload(self):
        # The one-argument overload uses R; the region calls the two-argument one.
        self.assert_clean({
            "a.h": """
                inline double fit(Rcpp::NumericVector y) { return y[0]; }
                inline double fit(const double* y, int n) { return y[n - 1]; }
                """,
            "b.cpp": """
                void f(int n, double* out, const double* y) {
                #pragma omp parallel for
                    for (int i = 0; i < n; i++) out[i] = fit(y, n);
                }"""})

    def test_core_only_branch_is_not_the_r_build(self):
        self.assert_clean("""
            #ifdef EDI_CORE_ONLY
            inline void poll() { Rcpp::checkUserInterrupt(); }
            #else
            inline void poll() {}
            #endif
            void f(int n) {
            #pragma omp parallel for
                for (int i = 0; i < n; i++) poll();
            }""")

    def test_via_call_allowlist_and_stale_entry(self):
        files = {
            "a.h": "inline int check(int x) { if (x < 0) throw std::invalid_argument(\"neg\"); return x; }\n",
            "b.cpp": """
                void f(int n, int* out) {
                #pragma omp parallel for
                    for (int i = 0; i < n; i++) out[i] = check(i);
                }"""}
        ok = HEADER + "b.cpp,throw-via-call,check(): `throw`,i is never negative here\n"
        self.assertEqual(self.run_checker(files, ok)[0], 0)
        stale = ok + "b.cpp,raw-alloc,new int,gone\n"
        status, err = self.run_checker(files, stale)
        self.assertEqual(status, 1)
        self.assertIn("matches nothing", err)
        no_reason = HEADER + "b.cpp,throw-via-call,check(): `throw`,\n"
        self.assertEqual(self.run_checker(files, no_reason)[0], 1)

    # --- raw-alloc ----------------------------------------------------------------------
    def test_raw_new_delete_malloc(self):
        for line in ("int* p = new int[3];", "delete p;", "void* q = malloc(8);", "free(q);",
                     "double* r = R_Calloc(3, double);"):
            with self.subTest(line=line):
                self.assert_flags("void f(int* p, void* q) { %s }\n" % line, "raw-alloc")

    def test_allowed_allocation_shapes(self):
        self.assert_clean("""
            struct S { S(const S&) = delete; S& operator=(const S&) = delete; };
            void f(void* buf) {
                auto p = std::make_unique<int>(3);
                auto* q = new (buf) int(4);  // placement new
                // new int; delete p; malloc(3) in a comment
                const char* s = "new int; free(x)";
                obj.free(); h->delete_all();
            }""")


if __name__ == "__main__":
    unittest.main()
