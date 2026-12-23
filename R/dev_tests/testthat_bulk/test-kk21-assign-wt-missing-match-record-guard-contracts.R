# Untested-code audit, 2026-12-16: covers R/EDI/R/design_seq_one_by_one_KK21.R:454-454 (assign_wt;
# region unt-66f98bb5f2da).
# Reference: The guard's documented contract: stop("no match data recorded") when m[t] is NA after
# assignment, plus the documented rollback of a refused subject (t back to 0) and the KK14/KK21
# burn-in rule that an unmatched subject gets m = 0 (reservoir).
# Verified on commit 32bcaef6b578 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (4.1 s).

library(testthat)
library(EDI)

test_that("KK21 assign_wt() refuses to return an assignment when no match number was recorded for the subject", {
	# Defensive guard (contract section 5): every branch of DesignSeqOneByOneKK21$assign_wt()
	# writes private$m[t], so no public input leaves it NA. Here the private coin-flip helper
	# is replaced so that it blanks m[t]. The guard must then stop with its documented message.
	set.seed(1L)
	n <- 20L
	des <- DesignSeqOneByOneKK21$new(n = n, response_type = "continuous", verbose = FALSE)
	priv <- des$.__enclos_env__$private
	orig <- priv$assign_wt_Bernoulli
	broken <- function() {
		private$m[private$t] <- NA_real_
		1
	}
	environment(broken) <- environment(orig)
	if (bindingIsLocked("assign_wt_Bernoulli", priv)) unlockBinding("assign_wt_Bernoulli", priv)
	assign("assign_wt_Bernoulli", broken, envir = priv)

	x1 <- data.frame(x1 = rnorm(1L), x2 = rnorm(1L))
	# Subject 1 is inside the t_0_pct burn-in (1 <= 0.35 * 20), so the Bernoulli branch runs.
	expect_error(des$add_one_subject_to_experiment_and_assign(x1), "no match data recorded", fixed = TRUE)
	# The refused subject is rolled back (v1.0.6-TODO-196): nobody is enrolled.
	expect_equal(des$get_t(), 0)

	# With the real helper back, the same subject enrols into the reservoir (m = 0).
	assign("assign_wt_Bernoulli", orig, envir = priv)
	w1 <- des$add_one_subject_to_experiment_and_assign(x1)
	expect_true(w1 %in% c(0, 1))
	expect_equal(des$get_t(), 1)
	expect_equal(as.numeric(priv$m[1L]), 0)
})
