# DECISION-v1.1.0-TODO-324a (v1.1.0-TODO-324): independent R references for the adaptive Gauss-Hermite quadrature of
# the Poisson random-intercept GLMM (fast_poisson_glmm.cpp, kk_cluster_sandwich.cpp family 0) and of the Weibull AFT
# with a normal random intercept on log time (fast_weibull_frailty.cpp). Each cluster's integral
# int prod_i f(y_i | u) phi(u; 0, sigma^2) du uses the rule centred at the conditional mode mu of u and scaled by
# (-h''(mu))^(-1/2), h(u) = sum_i log f + log phi:
#   log I ~ log sum_k w_k exp(x_k^2) sqrt(2) s phi(mu + sqrt(2) s x_k) prod_i f(y_i | mu + sqrt(2) s x_k).
# The Gauss-Hermite rule itself is hp_gh_rule_accurate() (helper-hurdle-poisson-adaptive-quadrature-reference.R).

# Log of one cluster's integral by the adaptive rule. `logf(u)` gives c(sum_i log f, d/du, d2/du2) at u.
pw_adaptive_cluster_loglik <- function(logf, sigma, rule) {
	h <- function(u) logf(u) - c(u^2 / (2 * sigma^2), u / sigma^2, 1 / sigma^2)
	u <- 0
	for (it in 1:200) {
		v <- h(u)
		if (abs(v[2L]) <= 1e-13 * max(1, abs(v[3L]))) break
		step <- -v[2L] / v[3L]; t <- 1
		while (t > 1e-12 && h(u + t * step)[1L] < v[1L] - 1e-13 * max(1, abs(v[1L]))) t <- t / 2
		u <- u + t * step
	}
	s <- 1 / sqrt(-h(u)[3L])
	b <- u + sqrt(2) * s * rule$nodes
	terms <- rule$log_w + rule$nodes^2 + log(sqrt(2) * s) + dnorm(b, 0, sigma, log = TRUE) + vapply(b, function(bb) logf(bb)[1L], 0)
	m <- max(terms)
	m + log(sum(exp(terms - m)))
}

# Poisson GLMM negative log-likelihood, par = [beta, log sigma]; weights: a cluster's weight (the mean of its rows'
# weights, zero-weight rows dropped) multiplies its integrated log-likelihood (DECISION-v1.1.0-TODO-321c).
pw_poisson_adaptive_neg_loglik <- function(X, y, group, par, n_gh, weights = NULL) {
	if (is.null(weights)) weights <- rep(1, length(y))
	p <- ncol(X); rule <- hp_gh_rule_accurate(n_gh); sigma <- exp(par[p + 1L])
	kept <- which(weights > 0)
	total <- 0
	for (g in unique(group[kept])) {
		rows <- kept[group[kept] == g]
		eta <- drop(X[rows, , drop = FALSE] %*% par[seq_len(p)]); yy <- y[rows]
		logf <- function(u) { mu <- exp(eta + u); c(sum(yy * (eta + u) - mu - lgamma(yy + 1)), sum(yy - mu), -sum(mu)) }
		total <- total - mean(weights[rows]) * pw_adaptive_cluster_loglik(logf, sigma, rule)
	}
	total
}

# Weibull frailty negative log-likelihood, par = [beta, log sigma_eps, log sigma_u]; z = (log t - eta - u) / sigma_eps,
# log f = dead (z - log sigma_eps - log t) - exp(z).
pw_weibull_adaptive_neg_loglik <- function(X, y, dead, group, par, n_gh) {
	p <- ncol(X); rule <- hp_gh_rule_accurate(n_gh); se <- exp(par[p + 1L]); su <- exp(par[p + 2L])
	total <- 0
	for (g in unique(group)) {
		rows <- which(group == g)
		eta <- drop(X[rows, , drop = FALSE] %*% par[seq_len(p)]); ly <- log(y[rows]); dd <- dead[rows]
		logf <- function(u) {
			z <- (ly - eta - u) / se; r <- exp(z)
			c(sum(dd * (z - log(se) - ly) - r), sum((r - dd) / se), -sum(r) / se^2)
		}
		total <- total - pw_adaptive_cluster_loglik(logf, su, rule)
	}
	total
}

# Brute-force references: each cluster integral by a dense Riemann sum on [-12 sigma, 12 sigma] in log space.
pw_dense_grid_neg_loglik <- function(log_dens, groups, sigma, n_grid = 200001L) {
	uu <- seq(-12 * sigma, 12 * sigma, length.out = n_grid); du <- uu[2L] - uu[1L]
	total <- 0
	for (g in groups) {
		lf <- dnorm(uu, 0, sigma, log = TRUE) + log_dens(g, uu)
		m <- max(lf)
		total <- total - (m + log(sum(exp(lf - m)) * du))
	}
	total
}
pw_poisson_dense_neg_loglik <- function(X, y, group, par) {
	p <- ncol(X)
	pw_dense_grid_neg_loglik(function(g, uu) {
		rows <- which(group == g); eta <- drop(X[rows, , drop = FALSE] %*% par[seq_len(p)])
		Reduce(`+`, lapply(seq_along(rows), function(j) dpois(y[rows[j]], exp(eta[j] + uu), log = TRUE)))
	}, unique(group), exp(par[p + 1L]))
}
pw_weibull_dense_neg_loglik <- function(X, y, dead, group, par) {
	p <- ncol(X); se <- exp(par[p + 1L])
	pw_dense_grid_neg_loglik(function(g, uu) {
		rows <- which(group == g); eta <- drop(X[rows, , drop = FALSE] %*% par[seq_len(p)])
		Reduce(`+`, lapply(seq_along(rows), function(j) {
			z <- (log(y[rows[j]]) - eta[j] - uu) / se
			dead[rows[j]] * (z - log(se) - log(y[rows[j]])) - exp(z)
		}))
	}, unique(group), exp(par[p + 2L]))
}
