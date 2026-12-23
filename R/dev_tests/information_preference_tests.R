library(EDI)

expect_error_contains = function(expr, pattern) {
	err = tryCatch(
		{
			force(expr)
			NULL
		},
		error = function(e) conditionMessage(e)
	)
	if (is.null(err) || !grepl(pattern, err, fixed = TRUE)) {
		stop("Expected error containing '", pattern, "'. Got: ", err %||% "<no error>", call. = FALSE)
	}
	invisible(TRUE)
}

build_design = function(response_type, design_cls, X, y_fun) {
	des = design_cls$new(response_type = response_type, n = nrow(X), design_formula = ~ .)
	for (i in seq_len(nrow(X))) {
		w_i = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		y_i = y_fun(i, w_i)
		des$add_one_subject_response(i, y_i)
	}
	des
}

set.seed(20260423)
n = 120
p = 3
X = as.data.frame(matrix(rnorm(n * p), n, p))
names(X) = paste0("x", seq_len(p))

# v1.1.0-TODO-299: the information preference is the per-call edi_wald(information = ) argument;
# what a class supports comes from the class registry ("adaptive" is 1.0.x "auto").
supported_information = function(inf) {
	EDI:::edi_unified_supported_values(inf, EDI:::edi_unified_class_support(inf), edi_wald(), "information", "pval")
}
wald_pval = function(inf, information) inf$compute_pval(procedure = edi_wald(information = information))

# Wald-only path has no information choice: it rejects both explicit preferences.
des_cont = build_design("continuous", DesignSeqOneByOneBernoulli, X, function(i, w_i) {
	0.4 * w_i + X$x1[i] + rnorm(1, sd = 0.2)
})
inf_cont = InferenceAllSimpleAverageDiff$new(des_cont)
stopifnot(identical(as.character(supported_information(inf_cont)), "not_applicable"))
expect_error_contains(wald_pval(inf_cont, "observed"), "information")
expect_error_contains(wald_pval(inf_cont, "fisher"), "information")

# Observed-only likelihood-backed path should reject Fisher but allow observed.
des_kk = build_design("incidence", DesignSeqOneByOneKK14, X, function(i, w_i) {
	eta = -0.1 + 0.35 * w_i + 0.2 * X$x1[i]
	rbinom(1, 1, plogis(eta))
})
inf_kk = InferenceIncidKKCondLogitGLMMOneLik$new(des_kk, model_formula = ~ .)
stopifnot(setequal(supported_information(inf_kk), c("adaptive", "observed")))
expect_error_contains(wald_pval(inf_kk, "fisher"), "information")
p_obs = wald_pval(inf_kk, "observed")
stopifnot(identical(procedure_used(p_obs)$args$information, "observed"))

# Fisher-capable path should allow all three preferences.
des_logit = build_design("incidence", DesignSeqOneByOneBernoulli, X, function(i, w_i) {
	eta = -0.2 + 0.5 * w_i + 0.15 * X$x1[i]
	rbinom(1, 1, plogis(eta))
})
inf_logit = InferenceIncidLogRegr$new(des_logit, model_formula = ~ .)
stopifnot(setequal(supported_information(inf_logit), c("adaptive", "observed", "fisher")))
for (info in c("fisher", "observed")) {
	p_info = wald_pval(inf_logit, info)
	stopifnot(identical(procedure_used(p_info)$args$information, info), is.finite(p_info))
}

cat("information_preference_tests: ok\n")
