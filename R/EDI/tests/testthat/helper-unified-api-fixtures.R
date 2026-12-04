# v1.1.0-TODO-299 (unified_procedure_api.md, Phase 1): small fixture designs for the unified-verb
# tests. One design per (response type, kind), n = 48, built deterministically (the same recipe as
# R/package_tests/unified_api_golden/capture_unified_api_golden.R), and a constructor that finds a
# design every exported inference class accepts.

unified_api_fixture_cache = new.env()

unified_api_fixture_design = function(response_type, kind = "ibcrd") {
	key = paste(response_type, kind, sep = "__")
	if (exists(key, envir = unified_api_fixture_cache, inherits = FALSE)) return(get(key, envir = unified_api_fixture_cache))
	parts = strsplit(kind, "_", fixed = TRUE)[[1]]
	base = parts[1]; variant = if (length(parts) > 1) parts[2] else ""
	n = 48L; seed = 20261205L
	set.seed(seed)
	X = data.frame(x1 = round(stats::rnorm(n), 6), x2 = rep(c(0, 1, 1, 0), length.out = n),
		stratum = factor(rep(c("a", "b"), each = n / 2L)))
	sequential = base %in% c("kk14", "kk21")
	set.seed(seed)
	des = switch(base,
		ibcrd = DesignFixediBCRD$new(response_type = response_type, n = n, seed = seed, design_formula = ~ x1 + x2),
		bernoulli = DesignFixedBernoulli$new(response_type = response_type, n = n, seed = seed, design_formula = ~ x1 + x2),
		blocking = DesignFixedBlocking$new(strata_cols = "stratum", response_type = response_type, n = n, seed = seed),
		kk14 = DesignSeqOneByOneKK14$new(response_type = response_type, n = n, seed = seed, design_formula = ~ x1 + x2),
		kk21 = DesignSeqOneByOneKK21$new(response_type = response_type, n = n, seed = seed, design_formula = ~ x1 + x2))
	if (sequential) {
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	} else {
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
	}
	w = as.integer(des$get_w() == 1)
	set.seed(seed + 1L)
	resp = switch(response_type,
		continuous = list(y = round(1 + 0.5 * w + 0.4 * X$x1 - 0.3 * X$x2 + stats::rnorm(n, sd = 0.8), 6), dead = rep(1, n)),
		incidence = list(y = stats::rbinom(n, 1, stats::plogis(-0.2 + 0.7 * w + 0.5 * X$x1)), dead = rep(1, n)),
		count = list(y = stats::rpois(n, exp(0.3 + 0.4 * w + 0.3 * X$x1)), dead = rep(1, n)),
		proportion = {
			y = round(pmin(0.98, pmax(0.02, stats::plogis(-0.2 + 0.5 * w + 0.3 * X$x1 + stats::rnorm(n, sd = 0.4)))), 6)
			if (identical(variant, "endpoints")) { y[c(3, 11, 19)] = 0; y[c(6, 14, 22)] = 1 }
			list(y = y, dead = rep(1, n))
		},
		ordinal = list(y = as.integer(cut(0.6 * w + 0.5 * X$x1 - 0.3 * X$x2 + stats::rlogis(n), c(-Inf, -0.8, 0.3, 1.3, Inf), labels = FALSE)), dead = rep(1, n)),
		survival = {
			t_lat = stats::rexp(n, rate = exp(-0.3 - 0.4 * w + 0.2 * X$x1))
			if (identical(variant, "uncens")) list(y = round(t_lat, 6), dead = rep(1, n)) else {
				cens = stats::rexp(n, rate = 0.25)
				list(y = round(pmin(t_lat, cens), 6), dead = as.integer(t_lat <= cens))
			}
		})
	if (sequential || any(resp$dead == 0)) {
		for (i in seq_len(n)) {
			if (resp$dead[i] == 1) des$add_one_subject_response(i, y = resp$y[i]) else des$add_one_subject_response(i, y_L = resp$y[i], y_R = Inf)
		}
	} else {
		des$add_all_subject_responses(resp$y)
	}
	assign(key, des, envir = unified_api_fixture_cache)
	des
}

# A fresh object of `class_name` on the first fixture design it constructs on (and estimates on).
unified_api_fixture_object = function(class_name, response_type = NULL) {
	gen = get(class_name, envir = asNamespace("EDI"))
	sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[class_name]]
	rts = response_type %||% (sup$response_types %||% "continuous")
	kinds = c("ibcrd", "bernoulli", "kk14", "blocking", "kk21", "ibcrd_uncens", "kk14_uncens", "ibcrd_endpoints")
	for (rt in rts) for (k in kinds) {
		if (grepl("uncens", k) && rt != "survival") next
		if (grepl("endpoints", k) && rt != "proportion") next
		des = tryCatch(suppressWarnings(unified_api_fixture_design(rt, k)), error = function(e) NULL)
		if (is.null(des)) next
		args = list(des_obj = des)
		if (identical(class_name, "InferenceRandCustom")) args$custom_randomization_statistic_function = function(y, w, dead) mean(y[w == 1]) - mean(y[w == 0])
		inf = tryCatch(suppressWarnings(suppressMessages(do.call(gen$new, args))), error = function(e) NULL)
		if (is.null(inf)) next
		est = tryCatch(suppressWarnings(suppressMessages(as.numeric(inf$compute_estimate())[1L])), error = function(e) NA_real_)
		if (!is.finite(est)) next
		try(inf$num_cores <- 1L, silent = TRUE)
		return(inf)
	}
	NULL
}
