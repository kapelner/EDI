## Covered
- New unified API: `compute_se/ci/pval(procedure = edi_wald(se=, df=) | edi_asymp(test=, information=) | edi_bootstrap(type=, B=, weights=, m=) | edi_subsampling() | edi_randomization(r=, statistic=, permutations=, seed=) | edi_rand_bootstrap() | edi_param_bootstrap(statistic=) | edi_jackknife())`. `procedure_used(result)` shows what "auto" resolved to.
- OLS `se` = classical/HC0–HC5/HC4m vs `sandwich::vcovHC`: exact. Lin classical/HC0–HC3: exact. df = residual/bell_mccaffrey/imbens_kolesar/Inf. Pairing rule (HC0 + bell_mccaffrey refused).
- Robust M `se = "HC0"/"HC1"` vs `sandwich::sandwich(rlm)`: agree to 4 digits. Robust `class_default` uses t(n−p); the `auto` default uses HC1 + normal.
- Quantile `class_default` = rq nid with t(n−p) (the page says "asymptotic normal").
- Score, gradient, LR, Bartlett(-approx) tests on OLS/Lin/KK OLS OneLik, incl. one-sided and `information` = fisher/observed/adaptive.
- Score randomization p and exact score CI; supplied draws as matrix or `list(w_mat=)`; seed argument and `set_seed()` reproducibility; `.Random.seed` untouched.
- All 10 bootstrap CI types and 5 p types; Bayesian bootstrap; subsampling; m-out-of-n (m must be in [5, n/2]); rand_bootstrap; param_bootstrap.
- `include_is_missing_as_a_new_feature` TRUE/FALSE; NA response refused.
- KK21 with `lambda`, `t_0_pct`: all KK continuous classes, Wald + randomization p.

## Not reached
- Randomization CIs for every KK class with covariates (does F2 of the last run still happen?).
- Blocking/cluster designs with the CR types (CR0–CR3 and the Parente–Santos Silva quantile CR with `quantile_kernel`/`quantile_bandwidth`).
- `edi_exact()` enumeration (`enumeration = "exact"`) on a small complete-randomization design.
- `estimate_type` / `estimand` arguments, `get_summary(procedure = edi_bootstrap())` covariate rows, `select_optimal_m_out_of_n_bootstrap()`.
- KK IVWC classes when the reservoir is empty, or has more subjects than columns: does the F6 dominance also hit KK OLS/robust IVWC? (They also warn "treatment not identified".)
- `edi_asymp(variance = "robust")` refusal on OLS; `nuisance = "estimated"` refusal.

## Workarounds
- Two-sided randomization p = 2·min of the one-sided (1+b)/(1+r); use this rule for manual cross-checks with the same `permutations`.
- KK OLS OneLik SE = HC2 on the stacked design with leverage-1 rows given zero weight. `sandwich::vcovHC` gives NaN there, so compute HC2 by hand.
- Nested bootstrap types (prepivoted, double-bootstrap, calibrated) cost roughly B² refits: keep B ≤ 49 on non-closed-form classes.
- Render all help pages to text once with `tools::Rd_db("EDI")` + `tools::Rd2txt` and grep them; this is much faster than `?topic`.

## Confusing docs
- `?InferenceContinOLS` / `?InferenceContinRobustRegr`: the description says the class's own SE is used, but the "Wald standard errors → se = auto" bullet gives a sandwich (F1).
- `?edi_wald` (`edi_bootstrap` `type`): the bootstrap types are listed by `get_supported_values()` but never defined (F5).
- `?edi_wald` (`m`): the allowed range of m (5 ≤ m ≤ n/2) is not stated; it only appears in the error.
- `?InferenceContinOLS` "Small-sample behaviour" lists `lik_ratio_bartlett_exact`, which the class refuses. `get_supported_values` lists `lik_ratio_bartlett` instead, which is never defined (it gives the same number as `_approx`).
- `?InferenceContinQuantileRegr`: says "asymptotic normal approximation", but the class-default CI uses t(n−p), while the KK quantile classes use z.
