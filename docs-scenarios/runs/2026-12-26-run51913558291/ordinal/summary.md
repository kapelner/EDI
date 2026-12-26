# Summary: ordinal outcomes, EDI 1.0.7 (docs-only run, 2026-12-26)

## What I set out to do
A pain trial with a 5-level ordinal outcome (1 = none … 5 = severe), n = 90, unequal arms
(DesignFixedBernoulli, prob_T = 0.6, so 27 control / 63 treated), level 5 unused in the treated arm, three baseline
covariates. A careful applied statistician wants: the proportional-odds (PO) log-OR with a correct SE (and knows
which SE is the default), LR/score alternatives, a check of the PO assumption (partial PO), other link
functions as sensitivity analyses, a marginal estimand (g-computation mean-score difference), assumption-light
rank estimands (ridit / Mann-Whitney / JT / Wilcoxon), design-based p-values, and every number cross-checked against
a reference package.

This is the first run on the 1.0.7 unified API (`compute_estimate/se/ci/pval(procedure = edi_wald()/edi_asymp()/
edi_bootstrap()/...)`). Earlier runs used the 1.0.x `compute_asymp_*` methods, which are gone.

## What I finished
- **End to end (analysis.R)**: 15 analyses, each with estimate, CI, p. All CIs contain their estimate and all p are in [0, 1].
- **Cross-checks, all OK to ≥ 4 digits** (analysis.R, a2–a4, a7):
  - PO estimate vs `MASS::polr` and `ordinal::clm`.
  - Model SE vs polr. HC0 vs `sandwich::sandwich(clm)`. HC1 = HC0·n/(n−8), where p counts the cutpoints too.
  - Wald CI/p, also at delta = −1, one-sided, and alpha = 0.1.
  - LR p vs the clm LR, also at delta = −1 via an offset. LR CI vs polr profile CI.
  - Cloglog/probit/cauchit vs clm (same sign convention). AdjCat vs `VGAM::acat`. ContRatio vs `VGAM::cratio` / stacked glm.
  - PPO (`nonparallel = "base_pain"`) vs `clm(nominal = ~base_pain)`; VGAM gives an invalid fit there, so EDI's cascade to clm is right.
  - GComp vs clm plus a numerical delta method. Ridit vs a manual DeLong SE (also pooled reference = n_C/N × MW).
  - JT: asymptotic p vs the manual formula; exact one-sided p vs `coin::wilcox_test(distribution = "exact")`.
  - Wilcoxon vs `wilcox.test`.
  - Cluster design: CR0a/CR0b/CR1 vs `sandwich::vcovCL`, with the t(G−1) CI/p.
  - InferenceSuite combined evidence vs a manual Cauchy combination: equal and custom weights match exactly.
- **Options exercised**:
  - `edi_wald(se =)`: class_default, classical, HC0, HC1, HC2 (refused, clear), CR*, jackknife. Also `df` (number, Inf, normal) and `information = "fisher"`.
  - `edi_asymp(test =)`: lik_ratio, score, gradient, bartlett_approx, bartlett_exact (refused, F2). Also `variance` model/robust (robust gradient refused, clear) and `information` fisher/observed.
  - `estimate_type` param_bootstrap / jackknife_bc.
  - Bootstrap types: bca, percentile, basic, studentized with HC1/classical, Bayesian, m-out-of-n (NA with a clear warning), subsampling.
  - Jackknife SE, observation/cluster/block units.
  - Randomization: score and estimate statistics, one-sided, exact enumeration on iBCRD/blocked/cluster designs, delta ≠ 0 (refused, clear), CI (refused, clear), studentized (refused, clear).
  - rand_bootstrap, and the parametric bootstrap (LR and estimate). Its CI at B = 39 gave NA; following the message, B = 199 worked.
  - PPO `nonparallel` empty / one / two covariates, "treatment" (warns), bogus name (now errors), `harden = FALSE`.
  - Designs: DesignFixedBernoulli, DesignFixedCluster (18 unequal clinics), DesignFixedBlocking with unequal sites (`equal_block_sizes = FALSE`, as the error said; it worked), DesignFixediBCRD.
  - InferenceSuite `combined_evidence_weighting` estimand_grouped/equal/custom with bad inputs, and `formulas`.
- **Edge cases**: constant y, quasi-separation in every link class, an empty lowest level.

## New findings (findings.md)
- F1: ContRatio docs say it is fit by conditional logistic regression. The numbers are the unconditional MLE.
- F2: The Bartlett-exact refusal tells you to set `testing_type =`, which no 1.0.7 verb accepts.
- F3: Under separation, AdjCat, ContRatio and PPO silently report a finite narrow CI with p = 0. PO, cloglog, probit and cauchit warn and return NA.
- F4: The out-of-range alpha messages say the legal range is [2.2e-308, 1], which contradicts "strictly between 0 and 1".
- F5: GComp on a single-category response gives estimate 0, is not flagged non-estimable, and blames "sandwich_parts_unavailable".
- F6: The exact-enumeration refusal for large N_W says "DesignFixedBlocking is not one" instead of naming N_W.

## What I could not do / did not reach
- KK designs (covered by the 2026-12-05 run) and sequential designs. Stereotype with full covariates: EDI dropped age and female with a warning.
- Missing covariates, HTML/plots output of InferenceSuite, `estimand` other than conditional (no ordinal class supports a marginal estimand).
- Score-CI cross-check: no reference implementation at hand.

## Places I had to guess
- Blocking design: EDI enters the integer `site` covariate linearly (its estimate matches `clm(y ~ w + site + …)` with numeric site, not `factor(site)`). I assumed this is intended (design formula `~ .`). A statistician would usually want block fixed effects; the docs do not say how blocks enter the ordinal model.
- In F3 I treated "classes warn about separation" (?Inference) as applying to every ordinal class.
- The Wilcoxon CI on these data is [−1, 0] with p = 1.2e-4. `wilcox.test` gives upper −2.8e-5, so EDI's endpoint is rounded to 0. ?InferenceAllSimpleWilcox documents endpoints sitting on jumps, so I did not report it.

## Rule note
Once, by mistake, I printed the body of the trivial internal operator `EDI:::%||%` (a one-line null-coalescing operator) while checking an unrelated thing. Nothing from it was used. No other source or function body was read.

## Known findings re-checked
- `ds-ordinal-44883784401-f1` (closed): fixed. PPO with empty `nonparallel` gives the same CI and p as PO (−2.5954, −0.7965; p 2.19e-4).
- `ds-ordinal-44883784401-f2` (closed): fixed. `nonparallel = "bogus"` errors with "Unknown covariates in `nonparallel`: bogus".
- `ds-ordinal-44883784401-f3` (closed): `benchmark_asymp_two_sided_pval_breakdown()` no longer exists on the object, so this can't be re-checked.
- `ds-ordinal-44883784401-f5` (closed): fixed. R6 estimates now match clm to 6–7 digits for logit/probit/cloglog; cauchit is −1.399726 vs −1.399722.
- `ds-ordinal-44883784401-f6` (closed): fixed. alpha 1.5 / −0.1 / 0 are refused (message issue → new F4).
- `ds-ordinal-44883784401-f7` (closed): fixed for alpha = 1 ("strictly between 0 and 1"). Other values still give the "Element 1 is not <= 1" style (new F4).
- `ds-ordinal-44883784401-f8` (closed): fixed for Ridit and PO (NA, reason `ordinal_single_category`, non-estimable). Not fixed for GComp (new F5). JT returns 0, CI ±0.131, p 1 (its documented no-tie-correction variance).
- `ds-ordinal-44883784401-f9` (closed): fixed for PO (separation warning, Wald and LR CI NA with reason). Not for AdjCat/ContRatio/PPO (new F3).
- `ds-ordinal-44883784401-f10` (closed): fixed. The combined p (1.285e-4) equals the manual Liu–Xie CCT, and the 3.6e-5 Ridit p is not floored.
- `ds-ordinal-44883784401-f4` / `f12` (dismissed): not re-argued. The JT docs now describe the cap in count vectors.
- `ds-ordinal-47501632286-f1`…`f5` (open, KK classes): not re-checked (no KK design this run).

## Packages
MASS, ordinal, sandwich, VGAM, coin, survival, numDeriv, clubSandwich, multgee were all installed.
