# Untested-code audit, 2026-12-16: covers R/EDI/R/design_seq_one_by_one_KK14.R:230-230 (assign_wt;
# region unt-17619cebaee5).
# Reference: The assert's documented error message (design_seq_one_by_one_KK14.R:230), and the class
# documentation's matching rule (a matched subject gets the opposite treatment of its reservoir
# partner), checked by plain-R comparison of w against the recorded pair.
# Verified on commit 32bcaef6b578 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (4.4 s).

library(testthat)
library(EDI)

test_that("KK14 assign_wt stops with 'no match data recorded' when the match vector is corrupt, and records the match otherwise", {
		n = 20L
		n_pre = 10L
		set.seed(7)
		X = data.frame(x1 = rnorm(n_pre + 1L), x2 = rnorm(n_pre + 1L))
		build = function() {
			# lambda = 1: F_crit = qf(1, p, t - p) = Inf, so after the burn-in (t > 0.35 * 20 = 7) any
			# reservoir subject is an accepted match.
			des = DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", lambda = 1)
			for (i in seq_len(n_pre)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
			des
		}

		# Control: the 11th subject matches a reservoir subject and gets the opposite treatment.
		set.seed(8)
		ok = build()
		w11 = ok$add_one_subject_to_experiment_and_assign(X[n_pre + 1L, , drop = FALSE])
		m_ok = ok$.__enclos_env__$private$m
		w_ok = ok$.__enclos_env__$private$w
		expect_false(is.na(m_ok[n_pre + 1L]))
		expect_true(m_ok[n_pre + 1L] > 0)
		partner = setdiff(which(m_ok == m_ok[n_pre + 1L]), n_pre + 1L)
		expect_length(partner, 1L)
		expect_equal(as.numeric(w11), 1 - as.numeric(w_ok[partner]))

		# Corrupt match vector: an NA among the earlier entries makes max(m) + 1 NA, so the accepted match
		# records NA and the assert refuses the assignment.
		set.seed(8)
		bad = build()
		priv = bad$.__enclos_env__$private
		priv$m = c(NA_integer_, rep(0L, n_pre - 1L))
		expect_error(bad$add_one_subject_to_experiment_and_assign(X[n_pre + 1L, , drop = FALSE]),
			"no match data recorded", fixed = TRUE)
})
