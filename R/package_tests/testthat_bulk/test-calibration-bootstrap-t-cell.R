library(testthat)

# DECISION-v1.1.0-TODO-294ar (b): the calibration fast tier runs the bootstrap-t with se = "auto" (`boot_t`,
# CAL_EXTRA_PVAL_PROCEDURES in calibration_fast_tier_common.R) on one cheap class per robust-SE tier, p-value and
# interval, so a change in what the studentized resampling "auto" SE resolves to is calibrated.

bt_cal_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "calibration_fast_tier_common.R"))) return(d)
		dir = dirname(dir)
	}
	NA_character_
}
cal_dir = bt_cal_dir()
skip_if(is.na(cal_dir), "calibration scripts not found")
ft = new.env(parent = globalenv())
sys.source(file.path(cal_dir, "calibration_fast_tier_common.R"), envir = ft)

test_that("boot_t is a fast-tier procedure only, with se left at \"auto\"", {
	e = ft$CAL_EXTRA_PVAL_PROCEDURES$boot_t
	for (spec in list(e$procedure(), e$ci())) {
		expect_identical(spec$family, "bootstrap")
		expect_identical(spec$args$type, "bootstrap-t")
		expect_identical(spec$args$se, "auto")
		expect_identical(spec$args$B, ft$CAL_BOOT_T_B)
	}
	expect_true("boot_t" %in% ft$CAL_FAST_TIER_METHODS)
	# the pre-push check uses cal_run_rep()'s default methods
	expect_false("boot_t" %in% ft$CAL_METHODS)
	expect_identical(formals(ft$cal_run_rep)$methods, quote(CAL_METHODS))
	expect_true(any(grepl("methods = CAL_FAST_TIER_METHODS", readLines(file.path(cal_dir, "run_calibration_fast_tier.R")), fixed = TRUE)))
})

test_that("the cell has one class for each robust-SE default: HC2 (least squares, GLM), HC1, CR2b", {
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES[ft$CAL_EXTRA_PVAL_PROCEDURES$boot_t$classes]
	expect_identical(unname(vapply(props, `[[`, "", "sandwich_fit")), c("ols", "glm", "likelihood", "cluster"))
	expect_identical(unname(vapply(props[1:3], `[[`, "", "se_type_default")), c("HC2", "HC2", "HC1"))
	expect_identical(props[[4L]]$cr_type_default, "CR2b")
})

test_that("boot_t is added after the wald task of its classes for ~ . only", {
	task = function(cls, f) list(cls_name = cls, model_formula = f, method = "wald", result_name = paste0(cls, "{wald}"))
	tasks = list(task("InferenceContinOLS", ~ 1), task("InferenceContinOLS", ~ .), task("InferenceContinLin", ~ .))
	yes = function(label, cls, extras) cls %in% extras[[label]]$classes
	out = ft$cal_add_extra_tasks(tasks, ft$CAL_FAST_TIER_METHODS, applies = yes)
	expect_identical(vapply(out, `[[`, "", "method"), c("wald", "wald", "boot_t", "wald"))
	expect_identical(out[[3L]]$result_name, "InferenceContinOLS{boot_t}")
})

test_that("a replicate records the bootstrap-t p-value and interval", {
	assign("CAL_BOOT_T_B", 39L, envir = ft)
	on.exit(assign("CAL_BOOT_T_B", 199L, envir = ft))
	x = ft$cal_run_rep("continuous", 50L, 1L, list(DesignFixedBernoulli = "InferenceContinOLS"), methods = ft$CAL_FAST_TIER_METHODS)
	b = x[x$method == "boot_t", ]
	expect_identical(nrow(b), 1L)
	expect_identical(b$status, "ok")
	expect_true(b$pval > 0 && b$pval <= 1 && b$ci_a < b$estimate && b$estimate < b$ci_b)
	expect_false("boot_t" %in% ft$cal_run_rep("continuous", 50L, 1L, list(DesignFixedBernoulli = "InferenceContinOLS"))$method)
})
