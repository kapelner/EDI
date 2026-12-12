#!/usr/bin/env Rscript
# TODO-177: qualify a mode-centred quadrature prototype against independent
# integration. Run from the checkout with EDI and statmod already installed.
library(EDI)
if (!requireNamespace("statmod", quietly = TRUE)) stop("This probe requires statmod.")

normal_nodes <- statmod::gauss.quad.prob(80L, dist = "normal")

log_sum_exp <- function(terms) {
    max_term <- max(terms)
    max_term + log(sum(exp(terms - max_term)))
}

group_loglik <- function(eta, y, sigma, adaptive, family) {
    prior_precision <- 1 / sigma^2
    if (family == "logistic") {
        log_conditional <- function(b) {
            signed_eta <- sweep(outer(b, eta, "+"), 2L, 2 * y - 1, "*")
            rowSums(pmin(signed_eta, 0) - log1p(exp(-abs(signed_eta))))
        }
        mode_score <- function(b) sum(y - plogis(eta + b)) - b * prior_precision
        mode <- uniroot(mode_score, c(-length(y), length(y)) * sigma^2, tol = 1e-12)$root
        fitted <- plogis(eta + mode)
        curvature <- sum(fitted * (1 - fitted)) + prior_precision
    } else {
        baseline_rate <- sum(exp(eta))
        total <- sum(y)
        constant <- sum(y * eta - lgamma(y + 1))
        mode_score <- function(b) total - exp(log(baseline_rate) + b) - b * prior_precision
        mode <- uniroot(mode_score, c(-1, 1), extendInt = "downX", tol = 1e-12)$root
        rate_at_mode <- exp(log(baseline_rate) + mode)
        curvature <- rate_at_mode + prior_precision
    }
    scale <- 1 / sqrt(curvature)
    if (family == "logistic") {
        log_kernel <- function(b) log_conditional(b) + dnorm(b, sd = sigma, log = TRUE)
        peak <- log_kernel(mode)
        centered_kernel <- function(z) log_kernel(mode + scale * z) - peak
    } else {
        peak <- constant + total * mode - rate_at_mode + dnorm(mode, sd = sigma, log = TRUE)
        centered_kernel <- function(z) {
            offset <- scale * z
            (total - mode * prior_precision) * offset -
                rate_at_mode * expm1(offset) - prior_precision * offset^2 / 2
        }
    }
    if (!adaptive) {
        area <- integrate(function(z) exp(centered_kernel(z)),
            -Inf, Inf, rel.tol = 1e-10, abs.tol = 1e-11, subdivisions = 500L)$value
        return(peak + log(scale * area))
    }
    z <- normal_nodes$nodes
    terms <- log(normal_nodes$weights) + centered_kernel(z) + z^2 / 2
    peak + log_sum_exp(terms) + log(scale) + log(2 * pi) / 2
}

gradient <- function(f, theta, step = 1e-4) {
    vapply(seq_along(theta), function(i) {
        shift <- numeric(length(theta))
        shift[i] <- step
        (f(theta + shift) - f(theta - shift)) / (2 * step)
    }, numeric(1L))
}

probe <- function(group_size, sigma, seed, family = "logistic") {
    set.seed(seed)
    n_groups <- 48L
    group <- rep(seq_len(n_groups), each = group_size)
    n <- length(group)
    x <- cbind(1, rnorm(n))
    theta <- c(-0.6, 0.85, log(sigma))
    linear_predictor <- drop(x %*% theta[1:2]) + rnorm(n_groups, sd = sigma)[group]
    y <- if (family == "logistic") rbinom(n, 1L, plogis(linear_predictor)) else rpois(n, exp(linear_predictor))
    groups <- split(seq_len(n), group)
    score <- function(theta, adaptive) {
        eta <- drop(x %*% theta[1:2])
        -sum(vapply(groups, function(i) group_loglik(eta[i], y[i], exp(theta[3L]), adaptive, family), numeric(1L)))
    }
    adaptive <- function(theta) score(theta, TRUE)
    reference <- function(theta) score(theta, FALSE)
    fixed <- if (family == "logistic") {
        function(theta) EDI:::get_logistic_glmm_neg_loglik_cpp(x, y, group, theta, 80L)
    } else {
        # Evaluate the fixed-node rule directly so no coefficient needs to be fitted.
        function(theta) {
            eta <- drop(x %*% theta[1:2])
            b <- exp(theta[3L]) * normal_nodes$nodes
            -sum(vapply(groups, function(i) {
                yi <- y[i]
                etai <- eta[i]
                conditional <- sum(yi * etai - lgamma(yi + 1)) +
                    sum(yi) * b - sum(exp(etai)) * exp(b)
                log_sum_exp(log(normal_nodes$weights) + conditional)
            }, numeric(1L)))
        }
    }
    fit <- function(f) optim(theta, f, method = "L-BFGS-B",
        lower = c(-4, -4, log(0.05)), upper = c(4, 4, log(10)), control = list(factr = 1000))
    adaptive_fit <- fit(adaptive)
    reference_fit <- fit(reference)
    stopifnot(adaptive_fit$convergence == 0, reference_fit$convergence == 0)
    # Compare all objectives and derivatives at the exact same parameter vectors.
    points <- list(theta, reference_fit$par)
    errors <- vapply(points, function(par) {
        c(fixed_error = abs(fixed(par) - reference(par)),
            objective_error = abs(adaptive(par) - reference(par)),
            score_error = max(abs(gradient(adaptive, par) - gradient(reference, par))),
            hessian_error = max(abs(optimHess(par, adaptive) - optimHess(par, reference))))
    }, numeric(4L))
    data.frame(family, group_size, generating_sigma = sigma,
        fitted_sigma = exp(reference_fit$par[3L]),
        as.list(apply(errors, 1L, max)),
        max_parameter_difference = max(abs(adaptive_fit$par - reference_fit$par)))
}

results <- rbind(probe(3L, 1, 976L), probe(6L, 1, 978L), probe(6L, 5, 980L),
    probe(3L, 0.6, 982L, "poisson"), probe(6L, 1.2, 984L, "poisson"))
print(results, row.names = FALSE, digits = 5)
stopifnot(any(results$fixed_error > 1e-3),
    all(results$objective_error < 1e-5), all(results$score_error < 1e-4),
    all(results$hessian_error < 1e-3), all(results$max_parameter_difference < 1e-3))
