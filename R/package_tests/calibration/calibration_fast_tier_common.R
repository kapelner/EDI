# Shared core of the two calibration gates (design: R/package_metadata/
# new_feature_plans/v1_0_5/calibration_gates.md):
#   * the scheduled CI fast tier (run_calibration_fast_tier.R +
#     analyze_calibration_fast_tier.R, .github/workflows/calibration-fast-tier.yml)
#     -- size and coverage, exact one-sided binomial, Bonferroni 0.01/K;
#   * the pre-push check (prepush_calibration_checks.R) -- per-rep CI/test
#     agreement, CI-endpoint inversion and a large-effect sign check, only for
#     the classes a push touched.
#
# One replicate = synthetic data with n subjects and p = 2 covariates (x1
# continuous, x2 binary). Treatment is assigned by the design BEFORE y is drawn
# and y depends on w only through `effect`. With effect = 0, w is independent of
# (X, y), so the sharp null holds and every estimand -- conditional or
# marginal, difference or ratio -- sits exactly at the class's own null value
# (private$default_null_value(), else 0). No per-class truth is needed.
#
# Each class runs under the cheapest design it supports: iid classes under
# DesignFixedBernoulli, matched-pair classes (applicable to
# DesignFixedBinaryMatch but not to Bernoulli) under DesignFixedBinaryMatch.
# Procedures: the fast analytic ones only (wald, score, lik_ratio, gradient),
# at both `~ 1` and `~ .` for classes that take a model formula. Jackknife is
# excluded: it refits n times (~150 s of a 160 s ordinal replicate at n = 200).
#
# Loads the INSTALLED EDI (like the other pre-push R scripts); internal suite
# helpers are reached with EDI:::.

CAL_RESPONSE_TYPES <- c("continuous", "incidence", "proportion", "count", "ordinal", "survival")
CAL_METHODS <- c("wald", "score", "lik_ratio", "gradient")
CAL_FORMULAS <- list(~ 1, ~ .)
CAL_ALPHA <- 0.05

# Treatment shift used by the sign check, on each family's linear-predictor
# scale. Large enough that every procedure rejects at n = 200 with
# near-certainty; positive means "treatment raises the response" (and, for
# survival, lengthens survival time).
CAL_SIGN_EFFECT <- c(continuous = 1, incidence = 1.5, proportion = 1.5, count = 0.8, ordinal = 1.5, survival = 1)

# Estimands whose sign runs opposite to "treatment raises the response": a
# treatment that lengthens survival LOWERS the hazard. Every other estimand
# (differences, log rate/odds/risk/time ratios, link effects, rank effects)
# moves up with the effect -- confirmed on one large-effect replicate of every
# fast class, 2026-10-26. A new estimand defaults to "up"; if that is wrong the
# pre-push sign check says so and the estimand belongs here.
CAL_DOWNWARD_ESTIMANDS <- c("log_hazard_ratio", "gehan_wilcoxon_statistic", "log_rank_martingale_difference")

cal_expected_direction <- function(inference_class) {
	est <- tryCatch(EDI:::run_all_inference_estimand(inference_class), error = function(e) NA_character_)
	if (!is.na(est) && est %in% CAL_DOWNWARD_ESTIMANDS) -1L else 1L
}

cal_rt_index <- function(response_type) match(response_type, CAL_RESPONSE_TYPES)

cal_gen_X <- function(n) data.frame(x1 = stats::rnorm(n), x2 = stats::rbinom(n, 1L, 0.5))

# y drawn from the response family's own model, so model-based SEs are not
# legitimately wrong because of misspecification. `dgp` picks a variant within
# the response type for classes whose model plain data would put on the edge of
# its parameter space (see cal_class_dgp()).
# `base_eta` (optional) replaces the p = 2 linear predictor 0.5 x1 + 0.5 x2; the
# published calibration study (calibration_study_common.R) passes its own p = 5 one.
cal_gen_y <- function(response_type, X, w, effect = 0, dgp = "default", base_eta = NULL) {
	n <- nrow(X)
	eta <- (if (is.null(base_eta)) 0.5 * X$x1 + 0.5 * X$x2 else base_eta) + effect * w
	if (!identical(dgp, "default")) return(cal_gen_y_variant(dgp, X, eta))
	switch(response_type,
		continuous = list(ys = 1 + eta + stats::rnorm(n)),
		incidence = list(ys = stats::rbinom(n, 1L, stats::plogis(-0.5 + eta))),
		proportion = {
			mu <- stats::plogis(eta)
			phi <- 10
			list(ys = pmin(pmax(stats::rbeta(n, mu * phi, (1 - mu) * phi), 1e-4), 1 - 1e-4))
		},
		count = list(ys = stats::rpois(n, exp(0.5 + 0.6 * eta))),
		ordinal = {
			lat <- eta + stats::rlogis(n)
			list(ys = factor(cut(lat, c(-Inf, -1, 0, 1, Inf), labels = FALSE), levels = 1:4, ordered = TRUE))
		},
		survival = {
			# Weibull with scale exp(eta / 1.5): proportional hazards in X and w, and a
			# positive effect lengthens survival. Independent exponential censoring.
			t <- stats::rweibull(n, shape = 1.5, scale = exp(eta / 1.5))
			cens <- stats::rexp(n, 0.3)
			ev <- t <= cens
			obs <- pmin(t, cens)
			list(ys = ifelse(ev, obs, NA), y_Ls = ifelse(ev, NA, obs), y_Rs = ifelse(ev, NA, Inf))
		},
		stop("unknown response type: ", response_type, call. = FALSE)
	)
}

# Zero-inflated mixture classes (InferenceCountZeroInflatedPoisson/NegBin) fit
# P(structural zero) = plogis(Xzi gamma) by default with the same formula as the
# count part. On plain Poisson counts the true pi is 0, i.e. gamma = -Inf: the MLE
# does not exist, the zi logits drift along a flat ridge and the nuisance
# information is numerically singular, so the score test depends on where the
# optimizer stopped (TODO-185, 2026-11-03). That is the boundary case, not the
# class's intended use, so these classes get data that ARE zero-inflated:
# structural zeros with pi = plogis(-1 + 0.5 x1) (about 0.28, independent of w,
# so the sharp null still holds and the count-part treatment effect is the
# only treatment effect) mixed with the class's own count family (Poisson, or
# NB with size 2). Hurdle classes are not listed: their zero part is a plain
# binary model of P(y = 0), which Poisson data identify.
#
# InferenceOrdinalCauchitRegr gets latent-CAUCHY ordinal data ("ordinal_cauchit":
# the default ordinal model with rcauchy() in place of rlogis(), same eta, effect
# and cut points -1, 0, 1). On the default latent-logistic data the cauchit link
# is misspecified, and with covariates (`~ .`) its model-based variance is then
# too small even under the sharp null (Rosenblum and van der Laan 2009): all four
# likelihood tests rejected 0.066-0.076 at n = 1000, 0.048-0.051 on Cauchy data
# (owner ruling DECISION-v1.0.7-TODO-169, 2026-11-27, option (a)). The ruling
# was extended to InferenceOrdinalKKCLMMCauchit the same day (owner): the KK
# classes get the same response model as every other class (no pair or random
# effect is generated; the pairs come from the matched design and the CLMM's
# pair intercept is a model term), so the same dgp fits it.
#
# InferenceIncidLogBinomial gets LOG-LINK incidence data ("incidence_log":
# P(y = 1) = exp(-1.2 + 0.2 eta), see CAL_INCID_LOG_*). On the default logistic
# data the log-link `~ .` MLE sits on the exp(X b) <= 1 boundary in ~99% of
# n = 1000 fits, a non-regular estimator: score / LR / gradient rejected
# 0.318 / 0.215 / 0.192 at FixedBernoulli n = 1000 (owner ruling
# DECISION-v1.0.7-TODO-23, 2026-11-27, same fix as v1.0.7-TODO-169). Not mapped:
# InferenceIncidModifiedPoisson / KKModifiedPoisson (log-linear Poisson working
# model with sandwich SEs: no exp(X b) <= 1 constraint, built for binary data
# from another link, and no calibration flag), the G-computation risk-ratio
# classes (their outcome model is logistic, i.e. the default data's own), and
# InferenceIncidBinomialIdentityRiskDiff (identity link, mapped below).
#
# InferenceIncidBinomialIdentityRiskDiff gets IDENTITY-LINK incidence data
# ("incidence_identity": P(y = 1) = 0.29 + 0.065 eta, see CAL_INCID_IDENTITY_*). On
# the default logistic data its `~ .` MLE sits on the 0 <= X b <= 1 boundary in
# ~98% of n = 1000 fits: score / LR / gradient rejected 0.117 / 0.107 / 0.087 at
# FixedBernoulli n = 1000 (owner ruling DECISION-v1.0.7-TODO-272 (c), 2026-12-15,
# same fix as v1.0.7-TODO-23).
CAL_DGP_BY_CLASS <- c(
	InferenceCountZeroInflatedPoisson = "count_zip",
	InferenceCountZeroInflatedNegBin = "count_zinb",
	InferenceOrdinalCauchitRegr = "ordinal_cauchit",
	InferenceOrdinalKKCLMMCauchit = "ordinal_cauchit",
	InferenceIncidLogBinomial = "incidence_log",
	InferenceIncidBinomialIdentityRiskDiff = "incidence_identity"
)

# Guard extreme predictors while retaining the identity link on the calibration grid.
CAL_INCID_IDENTITY_INTERCEPT <- 0.29
CAL_INCID_IDENTITY_SLOPE <- 0.065
CAL_INCID_IDENTITY_FLOOR <- 0.01
CAL_INCID_IDENTITY_CAP <- 0.99

# Large-effect (sign-check) multiplier per dgp. CAL_SIGN_EFFECT is sized for the
# default data. Under count_zip/count_zinb about 28% of subjects are structural
# zeros (mean plogis(-1 + 0.5 x1) = 0.279), which carry no information about
# the count-part treatment effect, and the zi part adds nuisance parameters. The
# effect is scaled up by 1.25 >= 1 / sqrt(1 - 0.28) = 1.18 to restore the
# default's signal-to-noise, the same equal-information idea the pre-push check
# applies to prob_T via n. Without it the ZIP ~. replicate at prob_T = 0.2
# missed (CI [-0.01, 0.38]) on a fixed seed although ZIP is unbiased there
# (2026-11-06). Null replicates (effect = 0) are unaffected.
# ordinal_cauchit needs no scale: the study's ordinal effects (sized for
# InferenceOrdinalPropOddsRegr on latent-logistic data, SD x sqrt(n) = 3.783)
# give the cauchit class a little more signal on Cauchy data (its own
# SD x sqrt(n) = 3.53 at n = 1000, 300 null reps, 2026-11-27), so its power cells
# sit near 22 / 55 / 85% instead of 20 / 50 / 80%.
# incidence_log has two scales. The published study's power effects
# (CAL_DGP_STUDY_EFFECT_SCALE, used when cal_dgp_effect(study = TRUE)) are
# rescaled by 3.114 = 2.705 / (0.2 x 4.343): the study's
# incidence effects are sized for InferenceIncidLogRegr (SD x sqrt(n) = 4.343 on
# the logit scale, slope 1), while under incidence_log the log risk ratio moves
# CAL_INCID_LOG_SLOPE = 0.2 per unit effect and InferenceIncidLogBinomial's `~ .`
# null SD x sqrt(n) is 2.705 (n = 1000, 300 reps, 2026-11-27). With the scale its
# power cells sit near 20 / 50 / 80% again (log risk ratio 0.21 / 0.38 / 0.54 at
# n = 200). The sign check's large effect uses 2.3 instead (log risk ratio
# 0.2 x 1.5 x 2.3 = 0.69, RR 2): with 3.114 (RR 2.5) the fast tier's treated
# probabilities reach the cap, and the log-binomial gradient test inverted at the
# upper CI endpoint (RR 4.3) sat on the boundary (pre-push endpoint check p 0.001
# instead of 0.05, 2026-11-27).
# incidence_identity: at prob_T = 0.5 the adjusted null SD times sqrt(n) is
# 2 / sqrt(E[1 / (p * (1 - p))]) = 0.9210 on 400,000 study covariate draws.
# Divide by the identity slope and the default logit SD (4.343) to get 3.263.
# The sign check's effect of 1.5 still produces a risk difference of 0.30.
CAL_DGP_SIGN_EFFECT_SCALE <- c(count_zip = 1.25, count_zinb = 1.25, incidence_log = 2.3,
	incidence_identity = 0.20 / CAL_INCID_IDENTITY_SLOPE)
CAL_DGP_STUDY_EFFECT_SCALE <- c(incidence_log = 3.114, incidence_identity = 3.263)

# incidence_log: P(y = 1) = min(exp(CAL_INCID_LOG_INTERCEPT + CAL_INCID_LOG_SLOPE * eta), CAL_INCID_LOG_CAP).
# Intercept and slope keep the null probabilities well inside (0, 1): mean 0.34, 99.9th percentile 0.62 and
# maximum 0.71 over 200,000 study subjects (eta = the study's p = 5 predictor, SD 1), so the log-link MLE is
# interior. The cap never binds under the null or at n >= 200 (at most 1.2% of treated subjects, n = 200 power80).
# It binds at n = 50 power50 / power80 (12% / 66% of treated subjects): a log risk ratio of 0.75 / 1.07 cannot
# keep every treated probability below 1 with prognostic covariates, so those two cells are not pure log-link
# data (DECISION-v1.0.7-TODO-23b).
CAL_INCID_LOG_INTERCEPT <- -1.2
CAL_INCID_LOG_SLOPE <- 0.2
CAL_INCID_LOG_CAP <- 0.9

cal_dgp_effect <- function(effect, dgp, study = FALSE) {
	s <- if (isTRUE(study) && dgp %in% names(CAL_DGP_STUDY_EFFECT_SCALE)) unname(CAL_DGP_STUDY_EFFECT_SCALE[dgp]) else
		unname(CAL_DGP_SIGN_EFFECT_SCALE[dgp])
	if (is.na(s)) effect else effect * s
}

cal_class_dgp <- function(inference_class) {
	d <- unname(CAL_DGP_BY_CLASS[inference_class])
	d[is.na(d)] <- "default"
	d
}

cal_gen_y_variant <- function(dgp, X, eta) {
	n <- nrow(X)
	if (identical(dgp, "incidence_log")) {
		p <- pmin(exp(CAL_INCID_LOG_INTERCEPT + CAL_INCID_LOG_SLOPE * eta), CAL_INCID_LOG_CAP)
		return(list(ys = stats::rbinom(n, 1L, p)))
	}
	if (identical(dgp, "incidence_identity")) {
		p <- pmin(pmax(CAL_INCID_IDENTITY_INTERCEPT + CAL_INCID_IDENTITY_SLOPE * eta, CAL_INCID_IDENTITY_FLOOR),
			CAL_INCID_IDENTITY_CAP)
		return(list(ys = stats::rbinom(n, 1L, p)))
	}
	if (identical(dgp, "ordinal_cauchit")) {
		lat <- eta + stats::rcauchy(n)
		return(list(ys = factor(cut(lat, c(-Inf, -1, 0, 1, Inf), labels = FALSE), levels = 1:4, ordered = TRUE)))
	}
	mu <- exp(0.5 + 0.6 * eta)
	structural_zero <- stats::rbinom(n, 1L, stats::plogis(-1 + 0.5 * X$x1)) == 1L
	counts <- switch(dgp,
		count_zip = stats::rpois(n, mu),
		count_zinb = stats::rnbinom(n, size = 2, mu = mu),
		stop("unknown calibration dgp: ", dgp, call. = FALSE)
	)
	list(ys = ifelse(structural_zero, 0L, counts))
}

# Unequal-arm allocation (release_v1_0_5.md TODO-184): the scheduled fast tier
# also runs the iid classes under DesignFixedBernoulli at prob_T = CAL_UNEQUAL_PROB_T
# (Bernoulli has the design registry's supports_unequal_allocation capability). A
# plan entry named "<Design>@prob_T=<p>" runs that design at <p>; rows record the
# bare design name plus a prob_T column. Both the fast tier and the pre-push check
# include the cell.
CAL_UNEQUAL_PROB_T <- 0.2

# Classes the scheduled fast tier leaves out of every cell (run_calibration_fast_tier.R).
# InferenceIncidCMH (owner request 2026-12-02): its only fast-tier design is Bernoulli, where the SE is a Monte
# Carlo over 5000 design draws; the monthly study calibrates it on the equal-size block design instead
# (calibration_study_common.R, CAL_STUDY_CLASS_DESIGN_ONLY). The pre-push check has its own list
# (PREPUSH_EXCLUDED_CLASSES in prepush_calibration_checks.R), which also holds it.
CAL_FAST_TIER_EXCLUDED_CLASSES <- c("InferenceIncidCMH")

# Canonical text form of prob_T for keys ("0.5", "0.2"); NA/missing means 0.5.
cal_prob_T_label <- function(x) {
	p <- suppressWarnings(as.numeric(x))
	if (!length(p)) return(character())
	p[is.na(p)] <- 0.5
	format(p, trim = TRUE)
}

cal_plan_entry <- function(label) {
	parts <- strsplit(label, "@prob_T=", fixed = TRUE)[[1L]]
	list(design = parts[[1L]], prob_T = if (length(parts) > 1L) as.numeric(parts[[2L]]) else 0.5)
}

cal_new_design <- function(design_name, response_type, n, X, prob_T = 0.5) {
	gen <- get(design_name, envir = asNamespace("EDI"))
	des <- if (isTRUE(prob_T == 0.5)) gen$new(n = n, response_type = response_type) else gen$new(n = n, response_type = response_type, prob_T = prob_T)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des
}

# Which classes run under which design for one response type: iid classes under
# Bernoulli, matched-pair-only classes under BinaryMatch. Computed from a
# throwaway design pair so it reflects the installed package's own registry.
cal_class_plan <- function(response_type, n = 200L, unequal = FALSE) {
	X <- cal_gen_X(n)
	iid <- EDI:::applicable_inference_class_names_for_design(cal_new_design("DesignFixedBernoulli", response_type, n, X))
	paired <- EDI:::applicable_inference_class_names_for_design(cal_new_design("DesignFixedBinaryMatch", response_type, n, X))
	plan <- list(DesignFixedBernoulli = sort(iid), DesignFixedBinaryMatch = sort(setdiff(paired, iid)))
	if (isTRUE(unequal)) {
		# Discovery at prob_T != 0.5 drops classes with requires_even_allocation.
		iid_unequal <- EDI:::applicable_inference_class_names_for_design(
			cal_new_design("DesignFixedBernoulli", response_type, n, X, prob_T = CAL_UNEQUAL_PROB_T))
		plan[[paste0("DesignFixedBernoulli@prob_T=", CAL_UNEQUAL_PROB_T)]] <- sort(iid_unequal)
	}
	plan
}

cal_null_value <- function(inf_obj) {
	priv <- inf_obj$.__enclos_env__$private
	if (is.function(priv$default_null_value)) {
		v <- tryCatch(as.numeric(priv$default_null_value()), error = function(e) NA_real_)
		if (length(v) == 1L && is.finite(v)) return(v)
	}
	0
}

# The procedure spec of sentinel `method` for this object (v1.1.0-TODO-299: run_all_inference()'s sentinels are
# specs, EDI:::EDI_INFERENCE_SUITE_SENTINEL_SPECS), or NULL when the installed EDI has no such sentinel.
cal_sentinel_spec <- function(inf_obj, method) {
	specs <- tryCatch(get("EDI_INFERENCE_SUITE_SENTINEL_SPECS", envir = asNamespace("EDI")), error = function(e) NULL)
	entry <- specs[[method]]
	if (is.null(entry)) return(NULL)
	support <- tryCatch(EDI:::edi_unified_class_support(inf_obj), error = function(e) NULL)
	tryCatch(entry$build(NA_character_, NULL, support), error = function(e) NULL)
}

# p-value of the class's own test of H0: estimand = delta, or NA when the
# procedure refuses `delta` (e.g. a ratio-scale estimand, DECISION-v1.1.0-TODO-299l) or fails.
# Calls compute_pval(delta = , procedure = <the sentinel's spec>) (v1.1.0-TODO-299).
cal_pval_at <- function(inf_obj, method, delta) {
	if (!is.finite(delta)) return(NA_real_)
	spec <- cal_sentinel_spec(inf_obj, method)
	if (is.null(spec)) return(NA_real_)
	p <- tryCatch(suppressWarnings(inf_obj$compute_pval(delta = delta, procedure = spec,
		control = edi_control(show_progress = FALSE))), error = function(e) NA_real_)
	p <- as.numeric(p)
	if (length(p) == 1L && is.finite(p)) p else NA_real_
}

# TRUE when the class's CI for `method` is not the inversion of its own test:
# finalize_inverted_ci() returned the Wald interval because the inversion failed
# (recorded in cached_values$ci_fallback_reason, keyed by testing type). The
# endpoint check must not compare the method's p-value against those endpoints.
cal_ci_fell_back <- function(inf_obj, method) {
	if (identical(method, "wald")) return(FALSE)
	rec <- tryCatch(inf_obj$.__enclos_env__$private$cached_values$ci_fallback_reason, error = function(e) NULL)
	!is.null(rec) && method %in% names(rec)
}

cal_clean_msg <- function(x) {
	if (is.null(x) || !length(x) || is.na(x)) return(NA_character_)
	substr(gsub("[\r\n\t,]+", " ", x), 1L, 300L)
}

# Calibration-only p-value procedures (v1.1.0-TODO-269): a typed call of one of EDI's run_all_inference() sentinels
# that the suite itself does not enumerate, so it gets its own procedure label here. Each entry: `base` (the sentinel
# whose task it rides on: it runs only where that task exists, for the same formula, right after it), `procedure` (a
# function returning the procedure spec compute_pval() runs), `classes` (the only classes it runs for) and `capability` (the
# private method a class of the INSTALLED EDI must have; an EDI without it gets no task, so a build from before the
# feature is skipped cleanly instead of erroring on every replicate). The label must also be in
# EDI_INFERENCE_PROCEDURE_VARIANTS (inference_procedure_regime.R), which gives it its base sentinel's regime and
# convergence entries in the gate.
#   rand_score: the KK CLMM classes' opt-in score-at-the-null randomization statistic,
#               compute_pval(procedure = edi_randomization(statistic = "score")) (DECISION-v1.1.0-TODO-267 (a);
#               the 1.0.x randomization p-value with type = "score"). Same r as `rand` (the spec's default: 999 since DECISION-v1.1.0-TODO-299g, or every assignment where it enumerates),
#               but its own draws: cal_run_rep() gives every task of a replicate one shared seed (so the classes
#               share the design's cached redraws) and cal_task_seed() gives extra procedures seed + 1, so
#               `rand` and `rand_score` use independent permutations (deterministic per replicate, not shared).
#               Accepted by the owner 2026-12-12 (DECISION-v1.1.0-TODO-299ao (a)); each size is estimated on its own.
# `procedure` builds the spec (v1.1.0-TODO-299: a spec, no longer a method name and its arguments).
# Randomization draws per p-value in the calibration harness (owner, 2026-12-15). EDI's default since
# DECISION-v1.1.0-TODO-299g is 999 for a p-value; the study estimates rejection rates over 1,000+ replicates, where a
# p-value's own Monte Carlo noise averages out, so 501 (the 1.0.x default) costs half the redraws for no loss in the
# size estimate. Users are unaffected. Passed as resample_counts$r to every rand task and to the extra procedures.
CAL_RAND_R <- 501L

# Bootstrap replicates of the fast tier's bootstrap-t cell: 5 draws per 2.5% tail, enough for a size estimate over
# many replicates (users get EDI's own, larger default).
CAL_BOOT_T_B <- 199L

#   boot_t: the bootstrap-t p-value and interval, edi_bootstrap(type = "bootstrap-t") with se = "auto" (DECISION-
#               v1.1.0-TODO-294ar (b)): the only cell that sees what the studentized resampling specs' "auto" SE resolves to.
#               One cheap class per robust-SE tier (1 HC2 least squares, 2 HC2 GLM, 3 HC1 likelihood, 4 CR2b on KK
#               pairs), `~ .` only (`formulas`), since each replicate refits B times. Fast tier only
#               (CAL_FAST_TIER_METHODS): not in the study or the pre-push check, so it has no
#               EDI_INFERENCE_PROCEDURE_VARIANTS entry. `ci`: a function returning the spec compute_ci() runs.
CAL_EXTRA_PVAL_PROCEDURES <- list(
	boot_t = list(base = "wald", procedure = function() edi_bootstrap(type = "bootstrap-t", B = CAL_BOOT_T_B),
		ci = function() edi_bootstrap(type = "bootstrap-t", B = CAL_BOOT_T_B), formulas = "~.",
		classes = c("InferenceContinOLS", "InferenceIncidLogRegr", "InferencePropBetaRegr", "InferenceIncidKKGEE"),
		capability = "approximate_bootstrap_statistics_beta_hat_T"),
	rand_score = list(base = "rand", procedure = function() edi_randomization(r = CAL_RAND_R, statistic = "score"),
		classes = c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMProbit", "InferenceOrdinalKKCLMMCauchit", "InferenceOrdinalKKCLMMCloglog"),
		capability = "compute_clmm_score_rand_pval")
)

# The scheduled fast tier's procedures (run_calibration_fast_tier.R).
CAL_FAST_TIER_METHODS <- c(CAL_METHODS, "boot_t")

# Whether the installed EDI's class `cls_name` (or an ancestor) defines private method `method`. `ns` is injectable for tests.
cal_class_has_private_method <- function(cls_name, method, ns = asNamespace("EDI")) {
	gen <- get0(cls_name, envir = ns, inherits = FALSE)
	while (inherits(gen, "R6ClassGenerator")) {
		if (is.function(gen$private_methods[[method]])) return(TRUE)
		gen <- gen$get_inherit()
	}
	FALSE
}

# Whether extra procedure `label` can run for `cls_name` on the installed EDI.
cal_extra_procedure_applies <- function(label, cls_name, extras = CAL_EXTRA_PVAL_PROCEDURES, has_method = cal_class_has_private_method) {
	e <- extras[[label]]
	!is.null(e) && cls_name %in% e$classes && isTRUE(has_method(cls_name, e$capability))
}

# Adds the extra-procedure tasks of `methods` to EDI's task list: one copy of each `base` task of an applicable class,
# relabelled, right after it.
cal_add_extra_tasks <- function(tasks, methods, extras = CAL_EXTRA_PVAL_PROCEDURES, applies = cal_extra_procedure_applies) {
	wanted <- intersect(methods, names(extras))
	if (!length(wanted) || !length(tasks)) return(tasks)
	out <- list()
	for (task in tasks) {
		out[[length(out) + 1L]] <- task
		for (lab in wanted) {
			if (!identical(task$method, extras[[lab]]$base) || !isTRUE(applies(lab, task$cls_name, extras))) next
			fs <- extras[[lab]]$formulas
			if (!is.null(fs) && !(gsub(" ", "", if (is.null(task$model_formula)) "" else deparse1(task$model_formula)) %in% fs)) next
			x <- task
			x$method <- lab
			x$result_name <- sub(sprintf("\\{%s\\}$", task$method), sprintf("{%s}", lab), task$result_name)
			out[[length(out) + 1L]] <- x
		}
	}
	out
}

# p-value of an extra procedure, in run_all_inference_call_pval_for_method()'s shape (pval, method, error).
cal_extra_pval <- function(inf_obj, label, extras = CAL_EXTRA_PVAL_PROCEDURES) {
	e <- extras[[label]]
	pv <- tryCatch(inf_obj$compute_pval(procedure = e$procedure(), control = edi_control(show_progress = FALSE)),
		error = function(err) err)
	if (inherits(pv, "error")) return(list(pval = NA_real_, method = label, error = conditionMessage(pv)))
	pv <- as.numeric(pv)
	if (length(pv) == 1L && is.finite(pv)) return(list(pval = pv, method = label))
	list(pval = NA_real_, method = label, error = "returned a non-finite p-value")
}

# Interval of an extra procedure that declares `ci`, in run_all_inference_call_ci_for_method()'s shape.
cal_extra_ci <- function(inf_obj, label, alpha, extras = CAL_EXTRA_PVAL_PROCEDURES) {
	ci <- tryCatch(as.numeric(inf_obj$compute_ci(alpha = alpha, procedure = extras[[label]]$ci(),
		control = edi_control(show_progress = FALSE))), error = function(err) err)
	if (inherits(ci, "error")) return(list(lower = NA_real_, upper = NA_real_, error = conditionMessage(ci)))
	if (length(ci) == 2L && all(is.finite(ci))) return(list(lower = ci[[1L]], upper = ci[[2L]]))
	list(lower = NA_real_, upper = NA_real_, error = "returned a non-finite interval")
}

# v1.0.7-TODO-219: the class's refusal of a procedure, or NA. `warnings`: the messages of edi_unsupported_procedure
# warnings signalled during the procedure's calls (the class's own "not supported" signal, e.g.
# InferenceSurvivalDepCensTransformRegr's rand); `errors`: the suite's error texts, matched against the package's
# testing-type refusals (InferencePropFractionalLogit's score: "does not expose a likelihood-test specification").
# "test is not supported by this class": EDI's own skip reason for a testing type the instance lacks (v1.0.7-TODO-221).
# "unsupported procedure, reason": the marker of EDI's edi_unsupported_procedure_error (owner ruling 2026-12-03: a
# procedure the registry declares unsupported is an error, no longer a warning and NA).
CAL_REFUSAL_PATTERNS <- c("does not expose a likelihood-test specification", "does not support testing_type",
	"this procedure is not supported by", "test is not supported by this class", "unsupported procedure, reason",
	"this class does not offer")
cal_procedure_refused <- function(warnings = NULL, errors = NULL) {
	if (length(warnings)) return(warnings[[1L]])
	errors <- as.character(errors[!is.na(errors)])
	hit <- errors[vapply(errors, function(e) any(vapply(CAL_REFUSAL_PATTERNS, grepl, logical(1L), x = e, fixed = TRUE)), logical(1L))]
	if (length(hit)) hit[[1L]] else NA_character_
}

# The (class, formula, method) tasks cal_run_tasks() runs for `classes` on one design, without fitting anything:
# one per row it returns. The study's roster (build_calibration_study_roster.R) counts these. Labels of
# CAL_EXTRA_PVAL_PROCEDURES in `methods` are not sentinels: they are added after EDI builds the rest.
cal_task_list <- function(des, classes, methods = CAL_METHODS) {
	if (!length(classes)) return(list())
	tasks <- EDI:::run_all_inference_build_tasks(classes, CAL_FORMULAS, setdiff(methods, names(CAL_EXTRA_PVAL_PROCEDURES)), des_obj = des)
	cal_add_extra_tasks(Filter(function(task) !is.na(task$method), tasks), methods)
}

# Runs every (class, formula, method) task for `classes` on one design. Returns
# one row per task. `endpoints = TRUE` adds the p-values of the same test at the
# two CI endpoints (pre-push only; the CI tier does not need them).
# `methods` defaults to the four fast analytic procedures; methods listed in
# `pval_only` get a p-value but no CI (the published study runs the randomization
# p-value in its monthly tier and the randomization CI in a slower one).
# `tasks` (optional): a task list already built for `classes` (the published study passes cal_study_task_list()).
# status: "ok" (a finite p-value or CI), "nonestimable" (the procedure ran and returned NA), "unsupported" (the class
# refused the procedure: an edi_unsupported_procedure warning, or a testing type it does not support; its p-value and CI
# are recorded as NA even when the class handed back a substitute interval, v1.0.7-TODO-219), "error" (the fit errored).
# `seed` (optional): the resampling seed set on every task's Inference object (set_seed()), so the classes of one
# replicate share the design's cached randomization redraws. NULL = each object resolves its own (seed = "auto").
# Extra procedures in CAL_EXTRA_PVAL_PROCEDURES get seed + 1 so they keep their own, independent draws
# (DECISION-v1.1.0-TODO-299ao (a): `rand` and `rand_score` sizes are estimated on independent permutations).
cal_task_seed <- function(seed, method, extras = CAL_EXTRA_PVAL_PROCEDURES) {
	if (is.null(seed)) return(NULL)
	if (method %in% names(extras)) seed <- (as.numeric(seed) %% (.Machine$integer.max - 1)) + 1
	as.integer(seed)
}

# Warning keys (v1.1.0-TODO-327). Every warning a task raises is recorded, then muffled, instead of being discarded
# by suppressWarnings(): one key per warning, the condition's own class (e.g. edi_covariate_dropped_warning), or for
# an unclassed simpleWarning (stats::glm.fit, survival, ordinal, ...) "simpleWarning:" plus a short message key
# (cal_warning_key()). cal_run_tasks() writes the keys of each call phase to its own column: warn_est (constructing
# the object and compute_estimate()), warn_ci (the CI) and warn_pval (the p-value, and the pre-push endpoint p-values):
# the unique keys joined by "|", "" when the phase raised none. A row without these columns (written before
# v1.1.0-TODO-327) did not record warnings. The kinds the statistics count are in calibration_study_stats.R
# (cal_warning_kind()); that file needs no EDI.
CAL_WARN_PHASES <- c(est = "warn_est", ci = "warn_ci", pval = "warn_pval")
cal_warning_key <- function(w) {
	cls <- class(w)[[1L]]
	if (!identical(cls, "simpleWarning")) return(gsub("[^A-Za-z0-9_.]", "_", cls))
	# Message key: lower case, digits and punctuation dropped (numbers vary by replicate), first 60 characters.
	msg <- tolower(conditionMessage(w))
	msg <- gsub("[^a-z.]+", "_", gsub("[0-9]+", " ", msg))
	msg <- sub("_+$", "", sub("^_+", "", msg))
	paste0("simpleWarning:", substr(msg, 1L, 60L))
}
cal_warning_keys_text <- function(keys) if (length(keys)) paste(unique(keys), collapse = "|") else ""

cal_run_tasks <- function(des, classes, alpha = CAL_ALPHA, endpoints = FALSE, methods = CAL_METHODS, pval_only = character(), tasks = NULL,
		seed = NULL) {
	if (is.null(tasks)) tasks <- cal_task_list(des, classes, methods)
	if (!length(tasks)) return(NULL)
	rows <- lapply(tasks, function(task) {
		t0 <- proc.time()[["elapsed"]]
		row <- list(inference_class = task$cls_name, method = task$method,
			formula = if (is.null(task$model_formula)) "" else deparse1(task$model_formula),
			estimate = NA_real_, ci_a = NA_real_, ci_b = NA_real_, pval = NA_real_, null_value = NA_real_,
			p_at_ci_a = NA_real_, p_at_ci_b = NA_real_, fit_secs = NA_real_, status = "error", message = NA_character_)
		if (isTRUE(endpoints)) row$ci_fallback <- FALSE
		# v1.1.0-TODO-327: record each warning's key under the current phase and muffle it (was suppressWarnings()).
		phase <- "est"
		warn_keys <- list(est = character(), ci = character(), pval = character())
		record_warning <- function(w) {
			warn_keys[[phase]] <<- c(warn_keys[[phase]], cal_warning_key(w))
			invokeRestart("muffleWarning")
		}
		res <- tryCatch(withCallingHandlers({
			params <- if (is.null(task$model_formula)) list() else list(model_formula = task$model_formula)
			inf_obj <- do.call(get(task$cls_name, envir = asNamespace("EDI"))$new, c(list(des_obj = des), params))
			task_seed <- cal_task_seed(seed, task$method)
			if (!is.null(task_seed)) inf_obj$set_seed(task_seed)
			row$estimate <- as.numeric(inf_obj$compute_estimate())[1L]
			row$null_value <- cal_null_value(inf_obj)
			refusal <- NULL
			on_refusal <- function(w) refusal <<- c(refusal, conditionMessage(w))
			phase <- "ci"
			ci <- if (task$method %in% pval_only) list(lower = NA_real_, upper = NA_real_, error = NULL)
				else withCallingHandlers(if (is.function(CAL_EXTRA_PVAL_PROCEDURES[[task$method]]$ci)) cal_extra_ci(inf_obj, task$method, alpha)
					else EDI:::run_all_inference_call_ci_for_method(inf_obj, alpha, task$method, resample_counts = list(r = CAL_RAND_R)),
					edi_unsupported_procedure = on_refusal)
			phase <- "pval"
			pv <- withCallingHandlers(if (task$method %in% names(CAL_EXTRA_PVAL_PROCEDURES)) cal_extra_pval(inf_obj, task$method)
				else EDI:::run_all_inference_call_pval_for_method(inf_obj, task$method, resample_counts = list(r = CAL_RAND_R)),
				edi_unsupported_procedure = on_refusal)
			row$ci_a <- ci$lower
			row$ci_b <- ci$upper
			row$pval <- pv$pval
			if (isTRUE(endpoints)) row$ci_fallback <- cal_ci_fell_back(inf_obj, task$method)
			if (isTRUE(endpoints) && is.finite(ci$lower) && is.finite(ci$upper)) {
				row$p_at_ci_a <- cal_pval_at(inf_obj, task$method, ci$lower)
				row$p_at_ci_b <- cal_pval_at(inf_obj, task$method, ci$upper)
			}
			row$status <- if (is.finite(row$pval) || (is.finite(row$ci_a) && is.finite(row$ci_b))) "ok" else "nonestimable"
			row$message <- cal_clean_msg(ci$error %||% pv$error)
			refused <- cal_procedure_refused(refusal, c(ci$error, pv$error, ci$skipped, pv$skipped))
			if (!is.na(refused)) {
				row$status <- "unsupported"
				row$ci_a <- NA_real_
				row$ci_b <- NA_real_
				row$pval <- NA_real_
				row$p_at_ci_a <- NA_real_
				row$p_at_ci_b <- NA_real_
				row$message <- cal_clean_msg(refused)
			}
			row
		}, warning = record_warning), error = function(e) {
			row$message <- cal_clean_msg(conditionMessage(e))
			row
		})
		res$fit_secs <- round(proc.time()[["elapsed"]] - t0, 3L)
		for (ph in names(CAL_WARN_PHASES)) res[[CAL_WARN_PHASES[[ph]]]] <- cal_warning_keys_text(warn_keys[[ph]])
		res
	})
	rows <- Filter(Negate(is.null), rows)
	if (!length(rows)) return(NULL)
	do.call(rbind, lapply(rows, as.data.frame, stringsAsFactors = FALSE))
}

`%||%` <- function(a, b) if (is.null(a)) b else a

# One replicate for one response type: fresh X and w per design, y after w.
# `plan` comes from cal_class_plan(); `keep` (optional) restricts it to a class
# set. The seed covers (response type, n, rep, effect) so shards never collide.
cal_run_rep <- function(response_type, n, rep, plan, keep = NULL, effect = 0, endpoints = FALSE, alpha = CAL_ALPHA, methods = CAL_METHODS) {
	out <- list()
	for (plan_label in names(plan)) {
		entry <- cal_plan_entry(plan_label)
		design_name <- entry$design
		classes <- plan[[plan_label]]
		if (!is.null(keep)) classes <- intersect(classes, keep)
		if (!length(classes)) next
		# One design per data-generating process: the same seed rebuilds the same X
		# and w, so classes with a variant dgp see the same subjects and
		# assignment, and the default stream is unchanged by their presence.
		dgps <- cal_class_dgp(classes)
		tab <- NULL
		for (dgp in unique(c("default", dgps))) {
			dgp_classes <- classes[dgps == dgp]
			if (!length(dgp_classes)) next
			set.seed(1e6 * cal_rt_index(response_type) + 1e4 * (effect != 0) + 7L * n + rep)
			X <- cal_gen_X(n)
			des <- cal_new_design(design_name, response_type, n, X, prob_T = entry$prob_T)
			do.call(des$add_all_subject_responses, cal_gen_y(response_type, X, des$get_w(), cal_dgp_effect(effect, dgp), dgp = dgp))
			# One resampling seed per replicate and design, shared by every class and formula (owner, 2026-12-15).
			# Under seed = "auto" (DECISION-v1.1.0-TODO-299ag) an object with no seed on a design with no seed
			# draws its own, and the seed is part of the design's permutation-cache key, so each class
			# regenerated all r randomization redraws: ~50 s per class at n = 1000 on DesignFixedGreedy, where
			# campaign 2026-11-15-e36c7710 paid it once per replicate. A shared seed restores the sharing. It is
			# drawn after y, from the replicate's own stream, so X, w and y are unchanged.
			draw_seed <- sample.int(.Machine$integer.max, 1L)
			tab <- rbind(tab, cal_run_tasks(des, dgp_classes, alpha = alpha, endpoints = endpoints, methods = methods, seed = draw_seed))
		}
		if (is.null(tab)) next
		tab$response_type <- response_type
		tab$design <- design_name
		tab$prob_T <- entry$prob_T
		tab$n <- n
		tab$rep <- rep
		tab$effect <- effect
		out[[length(out) + 1L]] <- tab
	}
	if (!length(out)) return(NULL)
	do.call(rbind, out)
}
