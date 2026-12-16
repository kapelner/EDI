# v1.1.0-TODO-299 (unified_procedure_api.md §4a, §4c; DECISION-v1.1.0-TODO-299k), Phase 2 family (b):
# - `resample` is one argument for every nonparametric-bootstrap scheme: 1.0.x bootstrap_type
#   (edi_bootstrap(), incl. m-out-of-n), weighting_unit_type (edi_bootstrap(weights = "bayesian")) and
#   subsampling_type (edi_subsampling()); "design_default" is 1.0.x NULL and equals "within_blocks" on
#   the blocking designs; a non-default value on a design without blocks is refused by the registry's
#   named predicate (classed, before any resampling: the old "m must satisfy 5 <= m <= 0" error is gone);
# - the family's legal values have one source (EDI_BOOTSTRAP_FAMILY_VOCABULARY), read by the schema and
#   the old methods alike, and no method of the family keeps a literal choice list;
# - registry completeness for the family: every schema argument resolves to a concrete value, every
#   choice argument has class-support values, and every class with the capability has its type lists.

library(testthat)

bs2_design = function(kind, n = 48L) {
	set.seed(3L)
	X = data.frame(x1 = round(stats::rnorm(n), 6), x2 = rep(c(0, 1, 1, 0), length.out = n),
		stratum = factor(rep(c("a", "b", "c", "d", "e", "f"), each = n / 6L)), clus = factor(rep(seq_len(n / 4L), each = 4L)))
	des = switch(kind,
		blocking = DesignFixedBlocking$new(strata_cols = "stratum", response_type = "continuous", n = n, seed = 1L),
		blocked_cluster = DesignFixedBlockedCluster$new(strata_cols = "stratum", cluster_col = "clus", response_type = "continuous", n = n, seed = 1L),
		ibcrd = DesignFixediBCRD$new(response_type = "continuous", n = n, seed = 1L, design_formula = ~ x1 + x2))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = as.integer(des$get_w() == 1)
	set.seed(4L)
	des$add_all_subject_responses(round(1 + 0.5 * w + 0.4 * X$x1 + stats::rnorm(n), 6))
	des
}

bs2_object = function(des, seed = 7L) {
	inf = InferenceContinOLS$new(des)
	inf$num_cores = 1L
	inf$set_seed(seed)
	inf
}

bs2_expect_refusal = function(expr, reason) {
	err = tryCatch(expr, error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), reason, fixed = TRUE)
	expect_false(grepl("must satisfy", conditionMessage(err), fixed = TRUE))
}

test_that("a non-default resample is refused on a design without blocks, for every scheme, through the named predicate", {
	inf = bs2_object(bs2_design("ibcrd"))
	procs = list(
		edi_bootstrap(type = "percentile", B = 19L, resample = "within_blocks"),
		edi_bootstrap(weights = "bayesian", B = 19L, resample = "resample_blocks"),
		edi_bootstrap(m = "auto", B = 19L, resample = "resample_blocks"),
		edi_bootstrap(m = "auto", B = 19L, resample = "within_blocks"),
		edi_subsampling(B = 19L, resample = "resample_blocks"))
	for (proc in procs) {
		bs2_expect_refusal(inf$compute_pval(procedure = proc), "blocking_design_resample_not_met")
		bs2_expect_refusal(inf$compute_ci(procedure = proc), "blocking_design_resample_not_met")
	}
	bs2_expect_refusal(inf$compute_se(procedure = edi_bootstrap(B = 19L, resample = "within_blocks")), "blocking_design_resample_not_met")
	bs2_expect_refusal(inf$get_subsampling_sensitivity(procedure = edi_subsampling(B = 19L, resample = "within_blocks"), b_grid = c(10L, 12L, 14L)),
		"blocking_design_resample_not_met")
	# the predicate holds the rule itself, so it refuses even with package assertions off
	pred = get("blocking_design_resample", envir = EDI:::EDI_UNIFIED_PREDICATES)
	expect_false(pred$fn(inf, "resample_blocks"))
	expect_true(pred$fn(inf, "design_default"))
})

test_that("the old m-out-of-n method names the resampling scheme, not an impossible size, on a design without blocks", {
	inf = bs2_object(bs2_design("ibcrd"))
	err = tryCatch(edi_test_removed_method(inf, "compute_m_out_of_n_bootstrap_two_sided_pval")(B = 19L, bootstrap_type = "resample_blocks", show_progress = FALSE), error = function(e) e)
	expect_s3_class(err, "error")
	expect_match(conditionMessage(err), "blocking designs", fixed = TRUE)
})

test_that("design_default equals within_blocks on blocking designs, and the verbs equal the old methods' NULL", {
	for (kind in c("blocking", "blocked_cluster")) {
		des = bs2_design(kind)
		cases = list(
			list(edi_bootstrap(type = "percentile", B = 49L), "compute_bootstrap_confidence_interval", "bootstrap_type", list(type = "percentile")),
			list(edi_bootstrap(weights = "bayesian", B = 49L), "compute_bayesian_bootstrap_confidence_interval", "weighting_unit_type", list()),
			list(edi_bootstrap(m = "auto", B = 49L), "compute_m_out_of_n_bootstrap_confidence_interval", "bootstrap_type", list()),
			list(edi_subsampling(B = 49L), "compute_subsampling_confidence_interval", "subsampling_type", list()))
		for (cs in cases) {
			label = paste(kind, cs[[2]])
			old = bs2_object(des)
			o_null = tryCatch(suppressWarnings(do.call(edi_test_removed_method(old, cs[[2]]), c(list(B = 49L, show_progress = FALSE), cs[[4]]))), error = function(e) e)
			inf = bs2_object(des)
			if (inherits(o_null, "error")) {
				# e.g. too few clusters for an m-out-of-n size: the verb refuses the same call
				expect_error(suppressWarnings(inf$compute_ci(procedure = cs[[1]])), label = paste(label, "old error"))
				next
			}
			v_dd = suppressWarnings(inf$compute_ci(procedure = cs[[1]]))
			v_wb = suppressWarnings(inf$compute_ci(procedure = do.call(get(EDI:::EDI_UNIFIED_FAMILY_SCHEMA[[cs[[1]]$family]]$constructor),
				utils::modifyList(cs[[1]]$args, list(resample = "within_blocks", seed = "auto")))))
			expect_equal(as.numeric(v_dd), as.numeric(o_null), tolerance = 1e-10, label = paste(label, "design_default vs old NULL"))
			expect_equal(as.numeric(v_wb), as.numeric(o_null), tolerance = 1e-10, label = paste(label, "within_blocks vs old NULL"))
		}
	}
})

test_that("resample reaches the old method under its 1.0.x name for every scheme", {
	des = bs2_design("blocking")
	cases = list(
		list(edi_bootstrap(type = "percentile", B = 49L, resample = "resample_blocks"), "compute_bootstrap_confidence_interval", list(type = "percentile", bootstrap_type = "resample_blocks")),
		list(edi_bootstrap(weights = "bayesian", B = 49L, resample = "resample_blocks"), "compute_bayesian_bootstrap_confidence_interval", list(weighting_unit_type = "resample_blocks")),
		# the 1.0.x method studentized by the class's own SE (v1.1.0-TODO-294 TODO-7: "auto" follows edi_wald() once the
		# resampling flip is on, so the parity case names the class's own SE)
		list(edi_bootstrap(type = "studentized", B = 29L, resample = "resample_blocks", se = "class_default"), "compute_bootstrap_confidence_interval", list(type = "studentized", bootstrap_type = "resample_blocks")))
	for (cs in cases) {
		old = bs2_object(des)
		o = suppressWarnings(do.call(edi_test_removed_method(old, cs[[2]]), c(list(B = cs[[1]]$args$B, show_progress = FALSE), cs[[3]])))
		v = suppressWarnings(bs2_object(des)$compute_ci(procedure = cs[[1]]))
		expect_equal(as.numeric(v), as.numeric(o), tolerance = 1e-10, label = format(cs[[1]]))
		d = suppressWarnings(bs2_object(des)$compute_ci(procedure = do.call(edi_bootstrap, utils::modifyList(cs[[1]]$args, list(resample = "design_default")))))
		expect_false(isTRUE(all.equal(as.numeric(v), as.numeric(d))), label = paste(format(cs[[1]]), "differs from design_default"))
	}
	# the se verb's draws use the scheme too
	se_rb = as.numeric(bs2_object(des)$compute_se(procedure = edi_bootstrap(B = 49L, resample = "resample_blocks")))
	old = bs2_object(des)
	expect_equal(se_rb, stats::sd(edi_test_removed_method(old, "approximate_bootstrap_distribution_beta_hat_T")(B = 49L, bootstrap_type = "resample_blocks", show_progress = FALSE)), tolerance = 1e-10)
	# the nested CI types keep the design default only
	err = tryCatch(bs2_object(des)$compute_ci(procedure = edi_bootstrap(type = "calibrated", B = 19L, resample = "within_blocks")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
})

test_that("the family's legal values have one source, read by the schema and the old methods", {
	voc = EDI:::EDI_BOOTSTRAP_FAMILY_VOCABULARY
	sch = EDI:::EDI_UNIFIED_FAMILY_SCHEMA
	expect_setequal(sch$bootstrap$args$type$by_verb$ci, Reduce(union, lapply(voc$types[c("ordinary", "bayesian", "m_out_of_n")], `[[`, "ci")))
	expect_setequal(sch$bootstrap$args$type$by_verb$pval, Reduce(union, lapply(voc$types[c("ordinary", "bayesian", "m_out_of_n")], `[[`, "pval")))
	expect_identical(sch$bootstrap$args$type$m_out_of_n_by_verb, voc$types$m_out_of_n)
	expect_identical(sch$subsampling$args$type$by_verb, voc$types$subsampling)
	expect_identical(sch$bootstrap$args$resample$values, voc$resample)
	expect_identical(sch$subsampling$args$resample$values, voc$resample)
	inf = bs2_object(bs2_design("ibcrd"))
	expect_identical(edi_test_removed_method(inf, "get_supported_bootstrap_ci_types")(), voc$types$ordinary$ci)
	expect_identical(edi_test_removed_method(inf, "get_supported_bootstrap_pval_types")(), voc$types$ordinary$pval)
	expect_identical(edi_test_removed_method(inf, "get_supported_bayesian_bootstrap_ci_types")(), voc$types$bayesian$ci)
	expect_identical(edi_test_removed_method(inf, "get_supported_bayesian_bootstrap_pval_types")(), voc$types$bayesian$pval)
})

test_that("no method of the family keeps a literal choice list on a procedure argument (plan §4c test (i))", {
	src_dir = testthat::test_path("..", "..", "R")
	skip_if_not(dir.exists(src_dir), "package sources not available")
	files = c("inference_all_abstract_non_param_boot.R", "inference_all_abstract_bayesian_bootstrap.R", "inference_ext_m_out_of_n_bootstrap.R",
		"inference_ext_prw_subsampling.R", "inference_ext_bca_bootstrap_ci.R", "inference_ext_minimum_volatility_selector.R",
		"unified_api_family_bootstrap.R")
	for (f in files) {
		lines = readLines(file.path(src_dir, f), warn = FALSE)
		code = sub("#.*$", "", lines)
		hits = grep("(assertChoice|assert_choice|checkChoice|match\\.arg)\\([a-z_]+, *c\\(", code, value = TRUE)
		# a type test against a literal set of bootstrap types
		hits = c(hits, grep("type %in% c\\(\"", code, value = TRUE))
		expect_length(hits, 0L)
	}
})

test_that("registry completeness for the bootstrap and subsampling families", {
	sch = EDI:::EDI_UNIFIED_FAMILY_SCHEMA
	for (fam in c("bootstrap", "subsampling")) {
		args = sch[[fam]]$args
		for (nm in names(args)) {
			expect_true(nzchar(args[[nm]]$kind), info = paste(fam, nm))
			if (identical(args[[nm]]$kind, "choice")) expect_gt(length(args[[nm]]$values), 0L, label = paste(fam, nm))
		}
		for (hook in c("resolve", "supported_values", "old_args", "dispatch", "draws_plan", "one_sided")) {
			expect_true(is.function(EDI:::edi_unified_family_hook(fam, hook)), info = paste(fam, hook))
		}
	}
	# every class with the capability has the type lists the supported_values hook reads
	for (cl in names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)) {
		s = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		if ("nonparametric_bootstrap" %in% s$capabilities) {
			for (f in c("bootstrap_ci_types", "bootstrap_pval_types", "m_out_of_n_ci_types", "m_out_of_n_pval_types", "subsampling_ci_types", "subsampling_pval_types")) {
				expect_gt(length(s[[f]]), 0L, label = paste(cl, f))
			}
		}
		if ("bayesian_bootstrap" %in% s$capabilities) {
			for (f in c("bayesian_bootstrap_ci_types", "bayesian_bootstrap_pval_types")) expect_gt(length(s[[f]]), 0L, label = paste(cl, f))
		}
	}
	# every argument resolves to a concrete value (no "auto" left) for each scheme and verb
	inf = bs2_object(bs2_design("ibcrd"))
	sup = EDI:::edi_unified_class_support(inf)
	for (proc in list(edi_bootstrap(), edi_bootstrap(weights = "bayesian"), edi_bootstrap(m = "auto"), edi_subsampling())) {
		for (verb in intersect(c("se", "pval", "ci"), sch[[proc$family]]$verbs)) {
			if (verb == "se" && !is.null(proc$args$m)) next
			r = EDI:::edi_resolve_spec(inf, proc, verb, sup)
			left = names(Filter(function(v) is.character(v) && length(v) == 1L && identical(v, "auto"), r$args))
			expect_length(left, 0L)
		}
	}
})
