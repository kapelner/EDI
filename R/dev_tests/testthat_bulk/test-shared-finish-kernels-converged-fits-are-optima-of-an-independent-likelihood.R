library(testthat)
library(EDI)

# v1.0.7-TODO-158 (probes of v1.0.7-TODO-125 item 2): the kernels that share the Newton-decrement finish must call a
# fit converged exactly when it is an optimum. The reference is written here from the model formulas: the random
# intercept is integrated on a fine grid (not the kernels' Gauss-Hermite rule) and the likelihood is minimized with
# nlminb() from several starts. "boundary" data have a negative within-pair dependence, so the best random-effect SD
# is 0 and the kernel must certify the fit at its lower bound for log(SD).

kernel <- function(name) get(name, envir = asNamespace("EDI"))
row_lse <- function(M) { m <- apply(M, 1L, max); m + log(rowSums(exp(M - m))) }
integrated_nll <- function(eta, sd, g, log_density, step) {
  z <- seq(-7.5, 7.5, by = step)
  by_group <- rowsum(log_density(outer(eta, sd * z, "+")), g)
  -sum(row_lse(sweep(by_group, 2L, dnorm(z, log = TRUE) + log(step), "+")))
}

pair_data <- function(seed, boundary, G = 60L) {
  set.seed(1000L + seed)
  n <- 2L * G; g <- rep(seq_len(G), each = 2L); w <- rep(0:1, G); x <- rnorm(n)
  eta <- 0.2 + 0.5 * w + 0.3 * x + (if (boundary) 0 else 1) * rnorm(G)[g]
  u <- if (boundary) { v <- runif(G); as.vector(rbind(v, 1 - v)) } else runif(n)
  list(n = n, g = g, w = w, x = x, X = cbind(1, w, x), eta = eta, u = u)
}

# lower: position and value of the bound on log(SD) the kernel keeps to (NULL: no random effect)
expect_optimum <- function(fit, p, nll, bound_at = NULL, label, tol = 1e-5) {
  expect_true(isTRUE(fit$converged), label = paste(label, "converged"))
  expect_true(all(is.finite(p)), label = paste(label, "finite parameters"))
  lower <- rep(-Inf, length(p))
  if (!is.null(bound_at)) lower[bound_at] <- min(p[bound_at], -5)
  safe <- function(q) { v <- nll(q); if (is.finite(v)) v else 1e10 }
  other <- p; if (!is.null(bound_at)) other[bound_at] <- -0.5
  best <- min(vapply(list(p, other, 0.3 * p), function(s)
    nlminb(pmax(s, lower), safe, lower = lower, control = list(iter.max = 300, eval.max = 600, rel.tol = 1e-13))$objective, 0))
  expect_lt(nll(p) - best, tol, label = paste(label, "excess negative log-likelihood"))
}

for (boundary in c(FALSE, TRUE)) for (seed in 1:3) local({
  d <- pair_data(seed, boundary); X <- d$X; g <- d$g; Xo <- X[, -1L]
  tag <- paste0(if (boundary) "SD = 0 boundary" else "ordinary", ", seed ", seed)

  test_that(paste("logistic, Poisson and hurdle-Poisson GLMM fits are optima:", tag), {
    y <- as.numeric(d$u < plogis(d$eta))
    f <- kernel("fast_logistic_glmm_cpp")(X, y, g, 2L)
    expect_optimum(f, f$params, function(p) integrated_nll(drop(X %*% p[1:3]), exp(p[4]), g,
      function(E) y * E - log1p(exp(E)), 0.15), 4L, "logistic GLMM")
    if (boundary) {
      expect_lte(f$params[4], -5 + 1e-3)
      expect_equal(unname(f$params[1:3]), unname(glm.fit(X, y, family = binomial())$coefficients), tolerance = 1e-3)
    }
    y <- qpois(d$u, exp(d$eta))
    f <- kernel("fast_poisson_glmm_cpp")(X, y, g, 2L)
    expect_optimum(f, c(f$b, f$log_sigma), function(p) integrated_nll(drop(X %*% p[1:3]), exp(p[4]), g,
      function(E) y * E - exp(E), 0.15), 4L, "Poisson GLMM")
    pos <- y > 0
    f <- kernel("fast_hurdle_poisson_glmm_cpp")(X, y, g, 2L)
    expect_optimum(f, f$params, function(p) integrated_nll(drop(X[pos, ] %*% p[1:3]), exp(p[4]), g[pos],
      function(E) y[pos] * E - exp(E) - log(-expm1(-exp(E))), 0.15), 4L, "hurdle-Poisson GLMM")
  })

  test_that(paste("ordinal CLMM and GLMM fits are optima:", tag), {
    y <- findInterval(d$eta + qlogis(d$u), c(-0.6, 0.8)) + 1L
    # params: first threshold, log of the threshold gap, coefficients, log(SD)
    nll <- function(p) integrated_nll(drop(Xo %*% p[3:4]), exp(p[5]), g, function(E) {
      a2 <- p[1] + exp(p[2]); P <- plogis(a2 - E) - plogis(p[1] - E)
      P[y == 1L, ] <- plogis(p[1] - E[y == 1L, ]); P[y == 3L, ] <- plogis(E[y == 3L, ] - a2)
      log(pmax(P, 1e-300))
    }, 0.15)
    f <- kernel("fast_ordinal_clmm_cpp")(Xo, y, g, 3L, 1L)
    expect_optimum(f, f$params, nll, 5L, "CLMM")
    f <- kernel("fast_ordinal_glmm_cpp")(Xo, y, g, 3L, 1L)
    expect_optimum(f, f$params, nll, 5L, "ordinal GLMM")
  })

  test_that(paste("normal-frailty Weibull and Gaussian LMM fits are optima:", tag), {
    t_event <- exp(1 + d$eta + 0.6 * log(-log(d$u))); set.seed(seed); t_cens <- rexp(d$n, 0.03)
    time <- pmin(t_event, t_cens); dead <- as.numeric(t_event <= t_cens)
    f <- kernel("fast_weibull_frailty_cpp")(X, time, dead, g)
    expect_optimum(f, f$params, function(p) integrated_nll(drop(X %*% p[1:3]), exp(p[5]), g, function(E) {
      v <- (log(time) - E) / exp(p[4]); dead * (v - p[4]) - exp(v)
    }, 0.05), 5L, "Weibull frailty", tol = 1e-4)
    y <- d$eta + qnorm(d$u); odd <- seq(1L, d$n, 2L)
    f <- kernel("fast_gaussian_lmm_cpp")(X, y, g)
    # pairs: the within-pair difference and sum are independent normals
    expect_optimum(f, c(f$b, f$log_sigma_e, f$log_sigma_b), function(p) {
      r <- y - drop(X %*% p[1:3]); se2 <- exp(2 * p[4]); tot <- se2 + 2 * exp(2 * p[5])
      sum(0.5 * log(se2) + 0.5 * log(tot) + (r[odd] - r[odd + 1L])^2 / (4 * se2) + (r[odd] + r[odd + 1L])^2 / (4 * tot))
    }, 5L, "Gaussian LMM")
  })
})

test_that("zero-inflated and hurdle Poisson and zero/one-inflated beta fits are optima", {
  for (seed in 1:4) {
    d <- pair_data(seed, FALSE); X <- d$X
    y <- qpois(d$u, exp(d$eta)); set.seed(seed); y[runif(d$n) < 0.3] <- 0
    for (hurdle in c(FALSE, TRUE)) {
      f <- kernel("fast_zero_augmented_poisson_cpp")(X, y, X, hurdle)
      expect_optimum(f, f$params, function(p) {
        eta <- drop(X %*% p[1:3]); pz <- plogis(drop(X %*% p[4:6])); lp <- dpois(y, exp(eta), log = TRUE)
        -sum(log(if (hurdle) ifelse(y == 0, pz, (1 - pz) * exp(lp) / -expm1(-exp(eta))) else pz * (y == 0) + (1 - pz) * exp(lp)))
      }, NULL, paste(if (hurdle) "hurdle Poisson" else "ZIP", "seed", seed))
    }
    mu <- plogis(d$eta); y <- qbeta(d$u, 6 * mu, 6 * (1 - mu)); v <- runif(d$n); y[v < 0.15] <- 0; y[v > 0.88] <- 1
    mid <- y > 0 & y < 1
    f <- kernel("fast_zero_one_inflated_beta_cpp")(X, X, y)
    expect_optimum(f, f$params, function(p) {
      m <- plogis(drop(X %*% p[1:3])); phi <- exp(p[4]); e0 <- drop(X %*% p[5:7]); e1 <- drop(X %*% p[8:10])
      -sum((y == 0) * e0 + (y == 1) * e1 - log(1 + exp(e0) + exp(e1))) -
        sum(dbeta(y[mid], m[mid] * phi, (1 - m[mid]) * phi, log = TRUE))
    }, NULL, paste("zero/one-inflated beta seed", seed))
  }
})

test_that("a cold stereotype fit reaches the best of many independent starts (n = 800, K = 3 and 5)", {
  for (K in c(3L, 5L)) {
    set.seed(K); n <- 800L; X <- cbind(w = rep(0:1, n / 2L), x = rnorm(n))
    P <- exp(sweep(outer(drop(X %*% c(0.8, 0.6)), seq(0, 1, length.out = K)), 2L, c(0, rep(0.2, K - 1L)), "+"))
    y <- apply(P, 1L, function(p) sample.int(K, 1L, prob = p))
    nll <- function(p) {
      v <- exp(p[-seq_len(K + 1L)]); phi <- c(0, cumsum(v) / (1 + sum(v)), 1)
      L <- sweep(outer(drop(X %*% p[K:(K + 1L)]), phi), 2L, c(0, p[seq_len(K - 1L)]), "+")
      -sum(L[cbind(seq_len(n), y)] - log(rowSums(exp(L))))
    }
    best <- min(replicate(10L, nlminb(c(rnorm(K - 1L), rnorm(2L), rnorm(K - 2L)), nll,
      control = list(rel.tol = 1e-13, iter.max = 500, eval.max = 1000))$objective))
    for (alg in c("newton_raphson", "lbfgs")) {
      f <- fast_stereotype_logit_cpp(X, y, optimization_alg = alg)
      expect_true(f$converged, label = paste(alg, "K =", K))
      expect_equal(nll(f$params), f$neg_loglik, tolerance = 1e-9)
      expect_lt(f$neg_loglik - best, 1e-6, label = paste(alg, "K =", K, "excess"))
    }
  }
})
