library(testthat)
library(EDI)

test_that("hurdle-Poisson GLMM large-lambda fast path matches exact log1p", {
	skip_if_not_installed("numDeriv")
	X <- cbind(1, c(-1, 0.5, 1, -0.5, 0.25, 0.75))
	y <- c(16, 19, 18, 21, 17, 20)
	group_id <- rep(1:3, each = 2L)
	params <- c(log(18), 0.03, -4)
	n_gh <- 7L

	# v1.1.0-TODO-324: the kernel's rule is adaptive Gauss-Hermite (centred at each pair's conditional mode u_g,
	# scaled by s_g = (-h''(u_g))^(-1/2)); this reference recomputes it in R with the exact log1p term.
	J <- matrix(0, n_gh, n_gh)
	for (i in seq_len(n_gh - 1L)) {
		J[i, i + 1L] <- sqrt(i / 2)
		J[i + 1L, i] <- J[i, i + 1L]
	}
	eig <- eigen(J, symmetric = TRUE)
	nodes <- eig$values
	log_weights <- log(sqrt(pi) * eig$vectors[1L, ]^2)  # raw weights (sum sqrt(pi)); accurate at 7 nodes

	exact_nll <- function(par) {
		eta0 <- drop(X %*% par[1:2])
		sigma <- exp(par[3])
		total <- 0
		for (g in unique(group_id)) {
			idx <- which(group_id == g)
			lp <- function(u) {
				eta <- eta0[idx] + u
				lambda <- exp(eta)
				sum(y[idx] * eta - lambda - lfactorial(y[idx]) - log1p(-exp(-lambda))) + dnorm(u, 0, sigma, log = TRUE)
			}
			d1 <- function(u) { l <- exp(eta0[idx] + u); sum(y[idx] - l / (1 - exp(-l))) - u / sigma^2 }
			d2 <- function(u) { l <- exp(eta0[idx] + u); q <- 1 - exp(-l); sum(-l * (q - l * exp(-l)) / q^2) - 1 / sigma^2 }
			u <- 0
			for (it in 1:100) { step <- -d1(u) / d2(u); u <- u + step; if (abs(step) < 1e-14) break }
			s <- 1 / sqrt(-d2(u))
			b <- u + sqrt(2) * s * nodes
			log_terms <- log_weights + nodes^2 + log(sqrt(2) * s) + vapply(b, lp, numeric(1))
			m <- max(log_terms)
			total <- total - (m + log(sum(exp(log_terms - m))))
		}
		total
	}

	all_lambda <- exp(drop(X %*% params[1:2]) +
		rep(sqrt(2) * exp(params[3]) * nodes, each = nrow(X)))
	expect_true(all(all_lambda > 16))

	nll_cpp <- EDI:::get_hurdle_poisson_glmm_neg_loglik_cpp(X, y, group_id, params, n_gh)
	score_cpp <- EDI:::get_hurdle_poisson_glmm_score_cpp(X, y, group_id, params, n_gh)
	hessian_cpp <- EDI:::get_hurdle_poisson_glmm_hessian_cpp(X, y, group_id, params, n_gh)

	expect_equal(nll_cpp, exact_nll(params), tolerance = 1e-12)
	expect_equal(
		as.numeric(score_cpp),
		as.numeric(-numDeriv::grad(exact_nll, params)),
		tolerance = 1e-7
	)
	expect_equal(
		unname(hessian_cpp),
		unname(-numDeriv::hessian(exact_nll, params)),
		tolerance = 1e-5
	)
})
