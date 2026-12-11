# CRAN comments — EDI 1.0.5

> **Before submitting (delete this block):** the `[TODO]` items left below are the ones I could not fill from
> files: (1) whether you are asking CRAN to archive SeqExpMatch; (2) the win-builder and mac-builder dates and R
> versions (reported as passed on 2026-12-10, no log was available); (3) a green full `R-CMD-check.yaml` run on the
> submitted commit, which the file claims below. Filled 2026-12-10 from the local `R CMD check --as-cran` log
> (`/tmp/edi_release_build.w9tXld/EDI.Rcheck/00check.log`, `Status: OK`), the local ASAN/UBSAN and valgrind run at
> f4eb9cd2, and `NEWS.md`. Drafted 2026-11-24 from CRAN's EDI 1.0.2 check page (OK on all 13 flavors that day) and
> the `DESCRIPTION` diff against tag `v1.0.2`.

## Submission

This is an update of EDI from 1.0.2, the version on CRAN, to 1.0.5. Versions 1.0.3 and 1.0.4
were not submitted to CRAN; their changes are included here and listed in `NEWS.md`.

The update is mainly a correctness release. It fixes wrong results found by an audit of the
package's algorithms and by large simulation sweeps: coverage and type I error problems in
several confidence intervals and tests, and convergence problems in several model fits. Seeded
random draws are now identical on Linux, macOS and Windows at every thread count. `NEWS.md`
lists every change; the ones that change results are under "Changes that alter results", and the
few API changes are under "Breaking changes".

* **Reverse dependencies:** EDI has none on CRAN, so no other package is affected by the API
  changes.
* **Dependencies:** no new Imports. Suggests gains `optmatch` and `clubSandwich` (both on
  CRAN, used conditionally via `requireNamespace()`), and `betareg` now requires >= 3.2-6.
* **Description:** one sentence was added, "EDI replaces the 'SeqExpMatch' package".
  'SeqExpMatch' is my earlier CRAN package (same maintainer); EDI covers everything it did.
  [TODO: say whether you are asking CRAN to archive SeqExpMatch, or that it stays on CRAN for
  now.]
* **Maintainer:** unchanged.

## R CMD check results

Local `R CMD check --as-cran` on the release tarball (EDI_1.0.5.tar.gz, 3.3 MB; built from a clean checkout):

0 ERRORs | 0 WARNINGs | 0 NOTEs

* "checking CRAN incoming feasibility" is OK.
* "checking installed package size" reports INFO, not a NOTE: installed size is 26.5 MB (R 15.0 MB, help
  3.8 MB, libs 6.7 MB). The package compiles a large C++ kernel tree (RcppEigen / RcppNumerical / LBFGSpp) covering
  every response type and design, as for 1.0.2.
* win-builder and mac-builder: passed (see Test environments).

## Tests and check time

As in 1.0.2, the test suite is skipped on CRAN (`tests/testthat.R` runs it only when
`NOT_CRAN=true`). It is large and runs on every push on the CI matrix below, including ASAN/UBSAN
and valgrind, so running it on CRAN's machines would add check time without adding coverage.
Examples, including `\donttest{}` code, run normally; every Rd file's examples outside
`\donttest{}` run in under 2.5 seconds on our machine.

The package still has no `\dontrun{}`, does not write to the global environment, and leaves
`options()`, the working directory and `.Random.seed` as it found them (the release script
checks all of these before every submission).

## Compiled code

ASAN/UBSAN (rocker/r-devel-san) and valgrind memcheck run in CI (`R-CMD-check.yaml`). I also ran both locally at the
release commit f4eb9cd2, from a full `EDI_UNITY=0 EDI_PORTABLE=1` build (one object per source file, no unity
objects): ASAN+UBSAN on R 4.7.0, valgrind 3.26.0 memcheck on R 4.5.2 (dependencies rebuilt without `-march=native`,
because valgrind cannot run AVX-512). The tests covered the native kernels' input-validation and shape-guard
contracts and the GLMM equivalence tests: 17 test blocks, 316 expectations, 0 failures, and no ASAN, UBSAN or
valgrind reports (valgrind `ERROR SUMMARY: 0 errors` on all four files). [TODO: confirm from the CI sanitizer
outputs (`tests/testthat.Rout` in each job's check directory) on the submitted commit before writing "clean" for the
full suite; on run 45403920576 the valgrind and ASAN/UBSAN legs ended with WARNINGs that this file's earlier draft
said still needed explaining, and on the latest main runs those legs were skipped because an earlier job failed.]
`rchk` and CRAN's additional checks (clang 23, gcc 16, LTO, `--no-long-double`) are also part of CI. [TODO: confirm
they passed on the submitted commit, apart from the gcc 16 item below.]

**Known gcc 16 install warning.** With the 2026-10-29 gcc 16.2.1 snapshot, the CRAN-extra gcc16 job reports
`-Warray-bounds` for an Eigen product in `src/fast_gaussian_lmm.cpp` (a vector with room for at most 2 elements,
indexed with a runtime length `m <= 2` that the compiler cannot prove). It is a false positive: groups are matched pairs
(size 2) or reservoir singletons (size 1), and the data reader rejects any group of more than 2 observations. A similar one in the same file was
removed for 1.0.5; this sibling appeared with the newer compiler snapshot, after the release was frozen. It will be
rewritten in the next release rather than change compiled code at this point.

## Test environments

* GitHub Actions (`.github/workflows/R-CMD-check.yaml`, on every push):
  * macOS (latest), R release, with and without OpenMP
  * Windows (latest), R release and R devel
  * Ubuntu (latest), R devel, release and oldrel-1; R devel with development versions of
    dependencies; R release with no Suggests installed; R release with
    `_R_CHECK_CRAN_INCOMING_` enabled
  * R devel with ASAN/UBSAN, and R devel under valgrind
  * CRAN additional checks: rchk, clang 23, gcc 16, LTO, `--no-long-double`
* win-builder: passed (owner, 2026-12-10). [TODO: date and R versions: R-devel, R-release, R-oldrelease]
* mac-builder: passed (owner, 2026-12-10). [TODO: date and R version]
* Local: `R CMD check --as-cran` (log above), R Under development (unstable) (2026-07-27 r90309),
  x86_64-pc-linux-gnu, Ubuntu 26.04.1 LTS, gcc 15.2.0; tarball built 2026-12-09 10:25 UTC; install 15 minutes
  elapsed (14 minutes CPU); the whole check took about 25 minutes.
