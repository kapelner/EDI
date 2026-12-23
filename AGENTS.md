# EDI: Experimental Design and Inference

EDI (Experimental Design and Inference — a statistics package, not
Electronic Data Interchange) marries randomized experimental designs, both
fixed (block, stratified, matched-pair, cluster, factorial, rerandomization,
MILP-based optimal) and sequential (matching-on-the-fly and
covariate-adaptive: Atkinson, Efron, Pocock-Simon, urn), with inference
procedures (exact, asymptotic, distribution-free, resampling-based) matched
to each design and response type: continuous, incidence, count, proportion,
survival with censoring, and ordinal. Core estimation kernels are C++
(Eigen + LBFGS++).

Repo layout:

- `R/EDI/` — the R package (R6 classes; `src/` holds the C++ kernels).
- `python/` — the separate `edi_kernels` PyPI package: pybind11 bindings to
  the same C++ kernels, no R dependency.
- `R/dev_tests/` — the R package's extended (non-CRAN) test suites.
- `metadata/` — project-wide plans, audits, release checklists, and dataset catalogs.
- `R/metadata/` — R-only notes, benchmarks, and mirai lifecycle specifications.

Canonical entry points: design classes (`DesignFixed*`, `DesignSeqOneByOne*`,
e.g. `DesignFixedBlocking`, `DesignSeqOneByOneKK21`), matched inference
classes (`Inference<ResponseType><Method>`, e.g. `InferenceContinKKOLSOneLik`),
`InferenceSuite` (runs every applicable procedure, Cauchy-combined p-value),
`SimulationFramework` (power/operating-characteristic studies), and the
`fast_*` C++ kernel wrappers. Docs: https://kapelner.github.io/EDI/

## Installing

EDI is on CRAN (https://CRAN.R-project.org/package=EDI):

```r
install.packages("EDI")
```

Prebuilt binaries of the latest tagged release are also on R-universe
(Linux/macOS/Windows, no compiler needed):

```r
install.packages("EDI", repos = c("https://kapelner.r-universe.dev", "https://cloud.r-project.org"))
```

Fallback, straight from GitHub (needs a C++ toolchain; the R package is the
`R/EDI` subdirectory, so `subdir` is required):

```r
remotes::install_github("kapelner/EDI", subdir = "R/EDI")
```

Python: `pip install edi_kernels` (on PyPI). Neither install is subject to
the compilation rule below — that rule is about rebuilding the *checkout*
you are working in, not about installing a released package.

<!-- trail:start -->
## Trail — repo context graph

This repo is indexed in `graft/`: small linked markdown nodes that explain each
system and carry exact file:line spans, kept in sync with the code through git.

For ANY task here — understanding how something works, finding where code lives,
or scoping a change — get context from the graph before grepping or opening
source files. Re-ask freely (it's cheap) and reuse literal identifiers you
already have (symbol, error string, file name) as the query. New to this repo?
Run `trail map` first — a token-budgeted orientation (dir clusters, hubs,
hotspots), no LLM, no key.

- Run `trail ask "<your question>" --source` → ranked nodes with the relevant
  code spans inlined (each hit's ≤8-line crux by default; `--full` for whole
  definitions when the crux isn't enough). Match the tool to the task shape:
  for understanding or editing, the top node IS the answer — cite its
  `covers:` file:line spans and edit straight from `--source`. For
  exhaustive tasks ("every occurrence / every caller of this pattern"), ranked
  results are top-N, not complete — run `trail grep "<literal>"` instead
  (exhaustive over indexed files, grouped by enclosing symbol), falling back
  to raw `grep -rn` only for unindexed files.
- `trail skeleton <file>` → every definition's signature + span, ~10× cheaper
  than reading the file; use it to skim an API surface.
- `trail callers <symbol>` gives precomputed, exact edges — who calls this.
  Add `--direction out` for what it calls, or `--depth N` to walk
  transitively for the full blast radius. For structural questions, skip
  ranking and use this directly.
- Or browse: `graft/INDEX.md` lists every node; follow the links.
- Monorepos and folders of multiple repos rank fairly across sub-projects —
  hits carry `[scope/]` labels naming which one they're from. Narrow with
  `trail ask "<task>" --in <scope>/` once you know where you're working.

If a returned span is truncated ("+N more lines"), open the file at that exact
range before finalizing. Only open source files when a node genuinely lacks a
needed detail, and then at the exact file:line the node points to — never
re-read whole files.

After big code changes, refresh the graph with `trail build` (deterministic,
no API key, $0).
<!-- trail:end -->

## Compilation requires explicit permission

Never run a command that compiles, builds, rebuilds, or installs code without
the user's explicit permission in the current conversation. Ask first, even
when compilation would only be an implicit side effect of testing, checking,
loading, or verification commands (including `devtools::test()` and
`devtools::load_all()`).

## Always compile with `EDI_UNITY=0`

Every compile an agent runs (Codex, Gemini, Antigravity, Claude, any other)
uses `EDI_UNITY=0`, which builds one object file per `.cpp` so a touched file
recompiles alone. Set it on the command line every time, because nothing in
your environment sets it for you:

```sh
EDI_UNITY=0 R CMD INSTALL --no-multiarch R/EDI   # only when the user asked for an install
(cd R/EDI && EDI_UNITY=0 ./configure)            # likewise
```

This applies to targeted compiles and relinks too, and to an install the user
explicitly asked for. Never pass `EDI_UNITY=1` or leave the variable unset:
unity (merged `unity_NN.o` groups) is the default, and it is reserved for the
user's own builds. If the per-file `.o` files a targeted relink needs are
missing (a unity or `--preclean` build removes them), stop and ask rather
than rebuilding them.

## Working in this repo

- The user runs their own build/install tooling for `R/EDI` independently —
  a full rebuild takes minutes, pegs the CPU, and can race their build. This
  is why the compilation rule above exists; when in doubt whether a command
  compiles, treat it as if it does and ask.
- Tests: `R/EDI/tests/` is the CRAN-shipped testthat suite;
  `R/dev_tests/` holds the extended non-CRAN suites. Run individual
  files (e.g. `testthat::test_file("R/EDI/tests/testthat/test-<name>.R")`)
  against the already-installed package rather than anything that
  compiles or reinstalls.
- Writing or extending tests for code that already exists (new functions,
  refactors, bug fixes, coverage-registry rows) follows
  `metadata/contracts/coverage_test_writing.md`: classify the gap
  first, broaden an existing fixture before adding a file, assert against an
  independent reference, pick the fast vs. bulk tier by its §4.1 rule, and
  treat coverage as confirmed only by a real instrumented CI measurement —
  never by a test that merely looks relevant. Adding a whole new
  `Inference*`/`Design*` class follows `contracts/new_model_creation.md`
  instead. Both are wired into `CONTRIBUTING.md` §3b and the PR template.
- Feature plans, audits, and release checklists live in
  `metadata/` (active work in `new_feature_plans/`, completed in
  `finished_features/`).
