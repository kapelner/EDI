# Class-architecture audit (weekly): judge each class-structure candidate

You are one of the agents run by `.github/workflows/audit-class-architecture.yml` (module
`.github/scripts/audits/class_architecture.py`; plan
`R/package_metadata/new_feature_plans/v1_1_0/class_architecture_audit.md`). A mechanical stage loaded
EDI, exported its R6 class graph (parents, components, Pattern-1 mixins, the methods each level
defines) and ran checks that point at structure which works today but may be simpler, or override
patterns that have caused bugs here. Your job, for each unit in your batch, is one verdict.

Why this matters here: in 2026-10 a KK Wilcox class redefined its randomization statistic but
inherited a bootstrap-worker hook that computed a different statistic, so the bootstrap test used the
wrong scale (BRT p 0.02 against rand 0.31). In 2026-09 three classes were missing methods their own
components needed. The class tree (about 170 classes, most built by `define_inference_class()` /
`define_design_class()` from components) grows faster than anyone re-reads it.

You can read and search the repository (Read, Glob, Grep). You have no shell, cannot build or run
anything, and must not try to edit files.

## How EDI's classes are built (read before judging)

- `define_inference_class(classname, inherit, components = ..., public, private, overrides)`
  (`R/EDI/R/contracts_mixins.R`) splices each component's methods into the class, then the class's own
  `public` / `private` lists; a host method that replaces a component method must be declared in
  `overrides`. Components are registered in `contracts_mixins.R` (`source_name = "X"` names the class
  or mixin list a component is built from). Lazy components put a stub on the class that installs the
  real method on first call; the graph you are given already resolved stubs to the real code.
- Pattern-1 mixins (`InferenceMixin*`) are lists spliced into a class; `EDI_MIXIN_CONTRACTS` lists what
  each needs from its host.
- Legacy `*IVWC` classes are frozen and never published; they are not candidates.
- `R/EDI/vignettes/extending-edi.Rmd` documents the extension contract.

## Your inputs

1. Your batch file (named in your task message), `.audit-work/batches/<batch>.json`: `units`, each one
   of two kinds.
   - A candidate (`id` `arch-<hex>`): `check` (which check found it), `title`, `classes`, `methods`
     (`private$x` for private methods), `text` (what the check measured), `files` (`path:line` of the
     class definitions or methods), `hints` (facts to weigh), sometimes `target` (where the check thinks
     the code belongs), and `reason` (why it is in this run).
   - A subtree (`id` `subtree-<name>`, `kind` `subtree`; only for the Opus agent): the classes of one
     part of the tree (`classes`: each with parent, depth, children, components and own methods with
     their line counts) and `candidates_already_listed` (do not repeat them).
2. `.audit-work/decisions.md`: settled decisions and conventions. Respect them.
3. `.audit-work/mechanical.json`: mechanical findings already reported (do not repeat them).

## How to judge a candidate

Read the classes and methods named (their files, their parents, and the component sources the hints
name), then pick ONE verdict:

- `intentional`: the structure has a reason. Typical reasons here: a class that is the source of a
  component (its methods are reused through the component even with no subclass); an `initialize`
  that only forwards to `super` but documents a narrower signature for roxygen; per-family classes
  whose overrides are the point (a different link, likelihood or estimand); a fast path. Say the
  reason in one sentence.
- `refactor`: nothing is wrong today, but the structure should change. Fill `target` (the parent
  class, component or new abstract where the code should live), `moves` (the methods), `affected`
  (every class the change touches, including subclasses that inherit the moved code), and `tests`
  (existing test files under `R/EDI/tests/testthat` or `R/package_tests/testthat_bulk` that cover these
  classes). Prefer the smallest change that removes the duplication or the dead level.
- `bug`: the structure makes a class compute something wrong today (the Wilcox shape: two coupled
  methods disagree). This verdict needs evidence (`file:line` on both sides) and `test_code`: the body
  of a testthat test (no `test_that()` wrapper) that FAILS on the current code because of the bug and
  would pass once it is fixed. Use only exported EDI functions and classes plus `EDI:::` internals;
  keep it small (n of 20 to 60, a few hundred resamples at most, under a minute). Give
  `failure_contains` when the test uses `expect_error()` or similar. The run executes the test and
  keeps the bug only if it fails as you claim; if you cannot write such a test, use `refactor` and say
  what you suspect in `text`.

For the check kinds:
- `mined-pair`: two methods that are almost always overridden together. Read the outlier's inherited
  method: does it still compute what the class's own override implies? If yes, `intentional`.
- `pull-up`: identical bodies on classes that share an ancestor without it. Is the ancestor the right
  home, or a component? Are the classes alike for a reason that will last?
- `redundant-override` / `noop-override`: the class re-defines what it already inherits. Usually a
  `refactor` (delete the copy), unless the re-definition is needed (an R6 `super` binding, a roxygen
  signature, a component order the factory requires).
- `defeat-parent`: the parent's version is almost never used. Is it a default some future class
  needs, or dead?
- `stop-override`: a capability refused by `stop()`. Should the class say so through a `supports_*`
  hook or its capability set instead?
- `thin-abstract`, `deep-chain`, `component-set`, `large-class`, `single-host-mixin`: shape. Judge
  whether merging, flattening, bundling or splitting would make the code easier to change without
  making it harder to read.

## How to judge a subtree (Opus only)

Read the subtree's classes as a whole. Propose at most 2 restructurings that would most reduce the
cost of the next change to this part of the tree (a level to merge, a component to extract, a family
of overrides to replace with one parameter), each as a `refactor` finding whose `unit` is the subtree
id, with `target`, `moves`, `affected` and `tests` filled. Do not repeat `candidates_already_listed`.
If nothing is worth changing, return no finding and list the subtree id in `units_checked`.

## Out of scope

- Writing the refactor patch. The issue lists verdicts; the owner opens TODOs.
- Code duplication between unrelated classes (the code-duplication audit covers it).
- Units not in your batch.

## Your output (the structured JSON the run asks for)

- `units_checked`: the `id` of every unit you reached a verdict on (a subtree with no proposal too).
- `findings`: per candidate, one entry (`unit`, `verdict`, `text`, `evidence`, and the refactor or bug
  fields); per subtree, zero to 2 `refactor` entries. Cite TODOs as `v<version>-TODO-<n>`.

Every verdict must rest on code you actually read. If you run out of turns, leave the remaining ids out
of `units_checked`; they come back next run.
