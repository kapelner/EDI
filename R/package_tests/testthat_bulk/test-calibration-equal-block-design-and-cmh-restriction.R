# Owner request 2026-12-02: the calibration study's DesignFixedOptimalBlocks is built with equal-size blocks
# (cal_study_equal_block_count()), so the classes that need equal blocks (InferenceIncidCMH,
# InferenceIncidExtendedRobins) run on a blocking design; and InferenceIncidCMH runs ONLY there
# (CAL_STUDY_CLASS_DESIGN_ONLY), because off a blocking design its SE costs 5000 fresh design draws per replicate.
# The truths script still gets CMH (restrict = FALSE).

library(testthat)

eqblk_cal_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "calibration_study_common.R"))) return(d)
		dir = dirname(dir)
	}
	NA_character_
}
cal_dir = eqblk_cal_dir()
skip_if(is.na(cal_dir), "calibration scripts not found")
edi_ok = requireNamespace("EDI", quietly = TRUE)
env = NULL
if (edi_ok) {
	env = new.env()
	env$script_dir = cal_dir
	suppressPackageStartupMessages(library(EDI))
	sys.source(file.path(cal_dir, "calibration_study_stats.R"), envir = env)
	sys.source(file.path(cal_dir, "calibration_study_common.R"), envir = env)
}

test_that("the equal-block count divides n into blocks with a whole number of treated subjects", {
	skip_if_not(edi_ok, "EDI not installed")
	expect_identical(env$cal_study_equal_block_count(50L), 5L)
	expect_identical(env$cal_study_equal_block_count(200L), 10L)
	expect_identical(env$cal_study_equal_block_count(1000L), 25L)
	for (n in c(50L, 200L, 1000L)) for (p in c(0.5, 0.2)) {
		B = env$cal_study_equal_block_count(n, p)
		expect_true(B >= 2L && B <= floor(sqrt(n)), info = paste(n, p))
		expect_identical(n %% B, 0L, info = paste(n, p))
		expect_lt(abs((n %/% B) * p - round((n %/% B) * p)), 1e-9)
	}
	expect_null(env$cal_study_design_extras("DesignFixedOptimalBlocks", 0.5)$B)
	expect_identical(env$cal_study_design_extras("DesignFixedOptimalBlocks", 0.5, 200L)$B, 10L)
	expect_identical(env$cal_study_design_extras("DesignFixedBlocking", 0.5, 200L)$equal_block_sizes, FALSE)
})

test_that("the study's DesignFixedOptimalBlocks replicate has equal blocks with equal treated counts", {
	skip_if_not(edi_ok, "EDI not installed")
	skip_if_not(requireNamespace("anticlust", quietly = TRUE), "anticlust not installed")
	for (n in c(50L, 200L)) {
		des = env$cal_study_throwaway_design("incidence", "DesignFixedOptimalBlocks", n)
		ids = des$get_block_ids()
		expect_length(unique(as.integer(table(ids))), 1L)
		expect_length(unique(as.numeric(tapply(des$get_w(), ids, sum))), 1L)
	}
})

test_that("InferenceIncidCMH runs only on the equal-block design; the truths class set keeps it", {
	skip_if_not(edi_ok, "EDI not installed")
	skip_if_not(requireNamespace("anticlust", quietly = TRUE), "anticlust not installed")
	expect_true("InferenceIncidCMH" %in% env$cal_study_classes("incidence", "DesignFixedOptimalBlocks", 50L))
	expect_true("InferenceIncidExtendedRobins" %in% env$cal_study_classes("incidence", "DesignFixedOptimalBlocks", 50L))
	for (d in c("DesignFixedBernoulli", "DesignFixedGreedy", "DesignSeqOneByOneEfron"))
		expect_false("InferenceIncidCMH" %in% env$cal_study_classes("incidence", d, 50L), info = d)
	expect_true("InferenceIncidCMH" %in% env$cal_study_classes("incidence", "DesignFixedBernoulli", 200L, restrict = FALSE))
	# The rule matches a design's @prob_T variants by base name, and leaves unlisted classes alone.
	expect_identical(env$cal_study_class_design_allowed(c("InferenceIncidCMH", "InferenceIncidLogRegr"),
		"DesignFixedOptimalBlocks@prob_T=0.2"), c(TRUE, TRUE))
	expect_identical(env$cal_study_class_design_allowed(c("InferenceIncidCMH", "InferenceIncidLogRegr"),
		"DesignSeqOneByOneUrn"), c(FALSE, TRUE))
})
