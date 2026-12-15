# v1.1.0-TODO-324: an independent R reference for the adaptive Gauss-Hermite quadrature of the zero-truncated
# Poisson random-intercept likelihood (fast_hurdle_poisson_glmm.cpp, kk_cluster_sandwich.cpp family 1). Each
# cluster's integral int prod_i f(y_i | eta_i + u) phi(u; 0, sigma^2) du uses the rule centred at the conditional mode
# mu of u and scaled by (-h''(mu))^(-1/2), h(u) = sum_i log f + log phi:
#   log I ~ log sum_k w_k exp(x_k^2) sqrt(2) s phi(mu + sqrt(2) s x_k) prod_i f(y_i | eta_i + mu + sqrt(2) s x_k).

# Gauss-Hermite nodes and log-weights (weight exp(-x^2), weights summing to sqrt(pi)), every weight accurate in
# relative terms: Golub-Welsch nodes refined by Newton on the orthonormal Hermite polynomial, w_k = 1 / (n p_{n-1}^2).
hp_gh_rule_accurate <- function(n) {
	J <- matrix(0, n, n)
	for (i in seq_len(n - 1L)) J[i, i + 1L] <- J[i + 1L, i] <- sqrt(i / 2)
	x <- eigen(J, symmetric = TRUE, only.values = TRUE)$values
	ev <- function(z) {
		pm1 <- 0; p <- pi^-0.25
		for (j in 0:(n - 1L)) { nx <- z * sqrt(2 / (j + 1)) * p - sqrt(j / (j + 1)) * pm1; pm1 <- p; p <- nx }
		c(p, pm1)
	}
	for (k in seq_len(n)) for (it in 1:2) { v <- ev(x[k]); x[k] <- x[k] - v[1L] / (sqrt(2 * n) * v[2L]) }
	list(nodes = x, log_w = vapply(x, function(z) -log(n) - 2 * log(abs(ev(z)[2L])), 0))
}

# Log of one cluster's integral by the adaptive rule (positive counts y, linear predictors eta without u).
hp_adaptive_cluster_loglik <- function(eta, y, sigma, rule) {
	h <- function(u) {
		e <- eta + u; lam <- exp(e)
		c(sum(y * e - lam - lgamma(y + 1) - log(-expm1(-lam))) - u^2 / (2 * sigma^2),
		  sum(y - lam / (-expm1(-lam))) - u / sigma^2,
		  sum(-lam * (-expm1(-lam) - lam * exp(-lam)) / expm1(-lam)^2) - 1 / sigma^2)
	}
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
	terms <- rule$log_w + rule$nodes^2 + log(sqrt(2) * s) + dnorm(b, 0, sigma, log = TRUE) +
		vapply(b, function(bb) { e <- eta + bb; lam <- exp(e); sum(y * e - lam - lgamma(y + 1) - log(-expm1(-lam))) }, 0)
	m <- max(terms)
	m + log(sum(exp(terms - m)))
}

# Negative log-likelihood of the count part: rows with y > 0 and weight > 0; a cluster's weight is the mean weight of
# its kept rows, multiplying its integrated log-likelihood (DECISION-v1.1.0-TODO-321c).
hp_adaptive_neg_loglik <- function(X, y, group, par, n_gh, weights = NULL) {
	if (is.null(weights)) weights <- rep(1, length(y))
	p <- ncol(X); rule <- hp_gh_rule_accurate(n_gh); sigma <- exp(par[p + 1L])
	kept <- which(y > 0 & weights > 0)
	total <- 0
	for (g in unique(group[kept])) {
		rows <- kept[group[kept] == g]
		eta <- drop(X[rows, , drop = FALSE] %*% par[seq_len(p)])
		total <- total - mean(weights[rows]) * hp_adaptive_cluster_loglik(eta, y[rows], sigma, rule)
	}
	total
}

# Brute-force reference: each cluster integral by a dense Riemann sum on [-10 sigma, 10 sigma] in log space.
hp_dense_grid_neg_loglik <- function(X, y, group, par, n_grid = 200001L) {
	p <- ncol(X); sigma <- exp(par[p + 1L])
	uu <- seq(-10 * sigma, 10 * sigma, length.out = n_grid); du <- uu[2L] - uu[1L]
	kept <- which(y > 0)
	total <- 0
	for (g in unique(group[kept])) {
		rows <- kept[group[kept] == g]
		eta <- drop(X[rows, , drop = FALSE] %*% par[seq_len(p)])
		lf <- dnorm(uu, 0, sigma, log = TRUE)
		for (j in seq_along(rows)) { e <- eta[j] + uu; lam <- exp(e); lf <- lf + y[rows[j]] * e - lam - lgamma(y[rows[j]] + 1) - log(-expm1(-lam)) }
		m <- max(lf)
		total <- total - (m + log(sum(exp(lf - m)) * du))
	}
	total
}
