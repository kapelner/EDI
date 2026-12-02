**Product:** gcc   **Component:** tree-optimization   **Keywords:** wrong-code
**Version:** 15.2.0 (also trunk, 16.0.1 20260322 r16-8246-g569ace1fa50)   **Target:** x86_64-linux-gnu

**Summary:** [15/16 Regression?] wrong code at -O2 with -fno-math-errno: std::log(0.5*erfc-like(x)) inlined into a loop

**Description**

At `-O2 -fno-math-errno` (also `-O3`) the attached program prints wrong values and exits 1.
With `-O0`, `-O1`, or `-O2` without `-fno-math-errno` it prints the correct values
(-4.164852955, -10.136300500, -10.594935532).

    $ g++ -O2 -fno-math-errno repro.cpp && ./a.out
    4.491482422 expected -4.16485296
    -nan expected -10.13630051
    -nan expected -10.59493555

The program has no undefined behaviour that I can find: it is clean under `-fsanitize=undefined`
(and valgrind), and no value is ever outside the domain of `std::log` or `std::exp`.

Observations:
- Correct with: `-O0`, `-O1`, `-O2` (errno on), `-fno-inline`, `-fno-tree-pre`, `-fno-tree-forwprop`,
  `-fno-thread-jumps`, `-fno-builtin`, `-fsanitize=undefined`; clang 19.1.7 and 21.1.8 at all levels.
- Wrong with GCC 15.2.0 (Ubuntu 15.2.0-16ubuntu1) and GCC 16 trunk snapshot 2026-03-22.
- Both `log_pnorm_lower` and `log_pnorm_upper` must be called in the loop body; removing the unused
  `lp` call hides the bug, as does dropping the `fast_log_pnorm` fallback, so it looks like
  an interaction between the two inlined copies of the erfc code and the `std::log` calls
  (-fno-math-errno lets log be treated as const, so the guarded calls can be moved/merged).
- Not yet bisected to a commit; I have only GCC 15.2 and a 16 snapshot here.

Real-world impact: this is a reduction of a probit-regression likelihood in the R package EDI;
the unreduced code gave log(1-Phi(4.055)) = -9.698 instead of -10.595 and the optimizer ended at NaN.

Attachment: repro.cpp (70 lines, one file, no includes beyond <cmath>/<cstdio>).
