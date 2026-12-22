#!/usr/bin/env Rscript
# TODO-177. Run from repo root with the existing EDI native build.
# Optional argument: "colon" or "stress" to run a single suite, or
# "native" for the installed adaptive likelihood and derivative checks, or
# "parity" followed by the directory for R outputs consumed by
# probe_large_group_quadrature_parity.py.
if (!"package:EDI" %in% search()) library(EDI)
nodes <- lapply(c(80L, 160L, 320L), statmod::gauss.quad.prob, dist = "normal")
log_sum_exp <- function(terms) {
    peak <- max(terms)
    peak + log(sum(exp(terms - peak)))
}
log_sigmoid <- function(x) pmin(x, 0) - log1p(exp(-abs(x)))

likelihood <- function(x, y, groups, family, dead = NULL) {
    rows <- split(seq_along(y), groups)
    p <- ncol(x)
    signed_y <- 2 * y - 1
    function(theta, method = "reference") {
        eta <- drop(x %*% theta[seq_len(p)])
        sigma <- exp(tail(theta, 1L))
        -sum(vapply(rows, function(i) {
            log_given <- switch(family,
                logistic = function(b) {
                    signed <- sweep(outer(b, eta[i], "+"), 2L, signed_y[i], "*")
                    rowSums(log_sigmoid(signed))
                },
                ordinal = function(b) {
                    lo <- theta[p + 1L]
                    gap <- exp(theta[p + 2L])
                    lp <- outer(b, eta[i], "+")
                    log_prob <- cbind(log_sigmoid(lo - lp[, y[i] == 1L, drop = FALSE]),
                        log_sigmoid(lo + gap - lp[, y[i] == 2L, drop = FALSE]) +
                            log_sigmoid(lp[, y[i] == 2L, drop = FALSE] - lo) + log(-expm1(-gap)),
                        log_sigmoid(lp[, y[i] == 3L, drop = FALSE] - lo - gap))
                    rowSums(log_prob)
                },
                hurdle = function(b) {
                    lp <- outer(b, eta[i], "+")
                    mu <- exp(lp)
                    log_normalizer <- log(-expm1(-mu))
                    log_normalizer[lp < -36] <- lp[lp < -36]
                    rowSums(sweep(lp, 2L, y[i], "*") - mu -
                        rep(lgamma(y[i] + 1), each = length(b)) - log_normalizer)
                },
                frailty = function(b) {
                    shape <- exp(-theta[p + 1L])
                    log_hazard <- outer(-b, log(y[i]) - eta[i], "+") * shape
                    log_event <- sweep(log_hazard, 2L, log(shape / y[i]), "+")
                    rowSums(log_event[, dead[i] == 1, drop = FALSE]) - rowSums(exp(log_hazard))
                })
            if (method == "fixed80") return(log_sum_exp(log(nodes[[1L]]$weights) + log_given(sigma * nodes[[1L]]$nodes)))
            kernel <- function(z) log_given(sigma * z) + dnorm(z, log = TRUE)
            if (family == "logistic") {
                mode_score <- function(z) sigma * sum(y[i] - plogis(eta[i] + sigma * z)) - z
                mode <- uniroot(mode_score, c(-1, 1) * sigma * length(i), tol = 1e-10)$root
                fitted <- plogis(eta[i] + sigma * mode)
                curvature <- 1 + sigma^2 * sum(fitted * (1 - fitted))
                peak <- kernel(mode)
            } else {
                mode <- optimize(function(z) -kernel(z), c(-16, 16), tol = 1e-8)$minimum
                peak <- kernel(mode)
                step <- 1e-3
                curvature <- -(kernel(mode + step) + kernel(mode - step) - 2 * peak) / step^2
            }
            scale <- 1 / sqrt(curvature)
            shifted <- function(t) kernel(mode + scale * t) - peak
            if (method == "reference") {
                # Integrate by a different rule, separately on either side of the peak.
                area <- sum(vapply(list(c(-Inf, 0), c(0, Inf)), function(lim) {
                    integrate(function(t) exp(shifted(t)), lim[1L], lim[2L],
                        rel.tol = 1e-9, abs.tol = 1e-10, subdivisions = 250L)$value
                }, numeric(1L)))
                return(peak + log(scale * area))
            }
            gh <- nodes[[switch(method, adaptive80 = 1L, adaptive160 = 2L, adaptive320 = 3L)]]
            peak + log(scale * sqrt(2 * pi)) +
                log_sum_exp(log(gh$weights) + shifted(gh$nodes) + gh$nodes^2 / 2)
        }, numeric(1L)))
    }
}

gradient <- function(f, theta, step = 1e-4) {
    vapply(seq_along(theta), function(i) {
        shift <- numeric(length(theta))
        shift[i] <- step
        (f(theta + shift) - f(theta - shift)) / (2 * step)
    }, numeric(1L))
}

compare <- function(objective, theta, label) {
    ref <- function(p) objective(p)
    ref_score <- gradient(ref, theta)
    ref_hessian <- optimHess(theta, ref)
    rules <- c("fixed80", "adaptive80", "adaptive160", "adaptive320")
    for (rule in rules) {
        f <- function(p) objective(p, rule)
        errors <- c(nll = abs(f(theta) - ref(theta)), score = max(abs(gradient(f, theta) - ref_score)),
            hessian = max(abs(optimHess(theta, f) - ref_hessian)))
        cat(label, rule, "errors", format(errors, digits = 6), "\n")
        if (rule == "adaptive320") stopifnot(all(errors < c(1e-5, 1e-4, 1e-3)))
    }
}

colon <- function() {
    d <- subset(survival::colon, etype == 2 & rx %in% c("Obs", "Lev+5FU"))
    covariates <- c("age", "sex", "obstruct", "perfor", "adhere", "nodes", "differ", "extent", "surg")
    d <- d[complete.cases(d[, c("status", "rx", covariates)]), ]
    d$group <- integer(nrow(d))
    d$group[order(d$time, d$id)] <- ceiling(seq_len(nrow(d)) / 6L)
    d$group <- as.integer(d$group)
    d$covs <- cbind(treatment = as.numeric(d$rx == "Lev+5FU"), scale(d[, covariates]))
    x <- cbind(1, d$covs)
    y <- as.numeric(d$status)
    glmer <- lme4::glmer(status ~ covs + (1 | group), d, binomial, nAGQ = 20L)
    fit <- EDI:::fast_logistic_glmm_cpp(x, y, d$group, 1L, n_gh = 80L)
    native <- c(fit$b, fit$log_sigma)
    start <- c(unname(lme4::fixef(glmer)), log(as.data.frame(lme4::VarCorr(glmer))$sdcor))
    objective <- likelihood(x, y, d$group, "logistic")
    reference <- function(p) objective(p)
    cat("colon native fit", fit$neg_loglik, "independent NLL at this fit", reference(native), "\n")
    stopifnot(isTRUE(fit$converged), abs(fit$neg_loglik - reference(native)) < 1e-4)
    adaptive <- function(p) objective(p, "adaptive320")
    cat("colon reference NLL at glmer fit", reference(start), "\n")
    fit_objective <- function(f, initial) optim(initial, f, method = "BFGS",
        control = list(reltol = 1e-10))
    candidate <- fit_objective(adaptive, start)
    cat("colon adaptive refit", candidate$value, "convergence", candidate$convergence, "\n")
    exact <- fit_objective(reference, candidate$par)
    cat("colon candidate and reference convergence", candidate$convergence, exact$convergence,
        "reference NLL", exact$value, "candidate reference NLL", reference(candidate$par),
        "max parameter gap", max(abs(candidate$par - exact$par)), "\n")
    stopifnot(candidate$convergence == 0L, exact$convergence == 0L,
        max(abs(candidate$par - exact$par)) < 1e-3)
    native_gap <- abs(reference(native) - exact$value)
    cat("colon native fit objective gap", native_gap, "max parameter gap", max(abs(native - exact$par)), "\n")
    stopifnot(native_gap < 1e-4, max(abs(native - exact$par)) < 1e-3)
    compare(objective, exact$par, "colon reference fit")
}

stress <- function(native_only = FALSE) {
    set.seed(17706)
    sizes <- rep(3:6, 6L)
    group <- rep(seq_along(sizes), sizes)
    x <- rnorm(length(group))
    u <- rnorm(length(sizes), sd = 3)[group]
    eta <- 0.5 * x + u
    ordinal <- as.integer(cut(eta + rlogis(length(x)), c(-Inf, -0.75, 0.65, Inf)))
    count <- 1 + rpois(length(x), exp(0.1 + 0.5 * x + u / 2))
    time <- rweibull(length(x), 1.4, exp(eta))
    cens <- rexp(length(x), 0.15)
    fixtures <- list(
        ordinal = list(likelihood(cbind(x), ordinal, group, "ordinal"), c(0.5, -0.75, log(1.4), log(3))),
        hurdle = list(likelihood(cbind(1, x), count, group, "hurdle"), c(0.1, 0.5, log(1.5))),
        frailty = list(likelihood(cbind(1, x), pmin(time, cens), group, "frailty", time <= cens),
            c(0, 0.5, -log(1.4), log(3))))
    if (native_only) {
        native_inputs <- list(
            ordinal_glmm = list(cbind(x), ordinal, group, fixtures$ordinal[[2L]][c(2L, 3L, 1L, 4L)], 3L),
            hurdle_poisson_glmm = list(cbind(1, x), as.numeric(count), group, fixtures$hurdle[[2L]]),
            weibull_frailty = list(cbind(1, x), pmin(time, cens), as.numeric(time <= cens), group,
                fixtures$frailty[[2L]]))
        for (family in names(native_inputs)) {
            target <- switch(family, ordinal_glmm = "ordinal", hurdle_poisson_glmm = "hurdle",
                weibull_frailty = "frailty")
            objective <- fixtures[[target]][[1L]]
            theta <- fixtures[[target]][[2L]]
            reference <- function(p) objective(p)
            score <- -gradient(reference, theta)
            hessian <- -optimHess(theta, reference)
            if (target == "ordinal") {
                # The ordinal evaluator returns observed information, and its
                # parameter order puts both cutpoints before beta.
                order <- c(2L, 3L, 1L, 4L)
                score <- score[order]
                hessian <- -hessian[order, order]
            }
            for (n_gh in c(80L, 320L)) {
                errors <- vapply(c("neg_loglik", "score", "hessian"), function(quantity) {
                    kernel <- get(paste0("get_", family, "_", quantity, "_cpp"), asNamespace("EDI"))
                    native <- do.call(kernel, c(native_inputs[[family]], list(n_gh = n_gh)))
                    exact <- switch(quantity, neg_loglik = reference(theta), score = score, hessian = hessian)
                    max(abs(native - exact))
                }, numeric(1L))
                cat(family, "native", n_gh, "errors", format(errors, digits = 6), "\n")
                stopifnot(all(errors < c(1e-6, 2e-5, 3e-4)))
            }
        }
        return(invisible(NULL))
    }
    for (family in names(fixtures)) {
        objective <- fixtures[[family]][[1L]]
        start <- fixtures[[family]][[2L]]
        lower <- c(rep(-5, length(start) - 1L), log(0.1))
        upper <- c(rep(5, length(start) - 1L), log(8))
        fit <- function(rule) optim(start, function(p) objective(p, rule), method = "L-BFGS-B",
            lower = lower, upper = upper, control = list(factr = 1000))
        exact <- fit("reference")
        candidate <- fit("adaptive320")
        cat(family, "candidate and reference convergence", candidate$convergence, exact$convergence,
            "max parameter gap", max(abs(candidate$par - exact$par)), "\n")
        stopifnot(candidate$convergence == 0L, exact$convergence == 0L,
            max(abs(candidate$par - exact$par)) < 1e-3)
        compare(objective, exact$par, family)
    }
}

parity <- function(directory) {
    dir.create(directory, recursive = TRUE, showWarnings = FALSE)
    set.seed(17707)
    fits <- list()
    layouts <- list(singletons = rep(1L, 120L), pairs = rep(2L, 72L), mixed = rep(1:6, 8L))
    for (layout in names(layouts)) {
        sizes <- layouts[[layout]]
        group <- rep(seq_along(sizes), sizes)
        n <- length(group)
        x <- rnorm(n)
        sigma <- 0.8
        u <- rnorm(length(sizes), sd = sigma)[group]
        latent <- 0.6 * x + u
        time <- rweibull(n, 1.4, exp(latent))
        censor <- rexp(n, 0.15)
        data <- data.frame(x, group, logistic_glmm = as.numeric(rbinom(n, 1, plogis(latent))),
            poisson_glmm = as.numeric(rpois(n, exp(latent))),
            ordinal = as.integer(cut(latent + rlogis(n), c(-Inf, -0.75, 0.65, Inf))),
            hurdle_poisson_glmm = as.numeric(1 + rpois(n, exp(latent))),
            weibull_frailty = pmin(time, censor), dead = as.numeric(time <= censor))
        write.csv(data, file.path(directory, paste0(layout, ".csv")), row.names = FALSE)
        for (family in c("logistic_glmm", "poisson_glmm", "ordinal_clmm", "ordinal_glmm",
            "hurdle_poisson_glmm", "weibull_frailty")) {
            ordinal <- startsWith(family, "ordinal")
            frailty <- family == "weibull_frailty"
            matrix <- if (ordinal) cbind(x) else cbind(1, x)
            args <- if (ordinal) list(matrix, data$ordinal, group, 3L, 0L) else if (frailty)
                list(matrix, data[[family]], data$dead, group) else list(matrix, data[[family]], group, 1L)
            kernel <- get(paste0("fast_", family, "_cpp"), asNamespace("EDI"))
            # Fix the variance to identify the singleton fits and compare the
            # same conditional optimization in both bindings.
            fixed_idx <- if (ordinal || frailty) 4L else 3L
            opt <- c(args, list(n_gh = 80L, fixed_idx = fixed_idx, fixed_values = log(sigma)))
            fit <- do.call(kernel, opt)
            if (!isTRUE(fit$converged) || !is.finite(fit$neg_loglik)) {
                stop(sprintf("R fit failed for %s %s", layout, family))
            }
            params <- if (is.null(fit$params)) c(fit$b, fit$log_sigma) else fit$params
            fits[[length(fits) + 1L]] <- data.frame(layout, family, fixed_idx, fixed_value = log(sigma),
                nll = fit$neg_loglik, params = paste(sprintf("%.17g", params), collapse = " "))
        }
    }
    write.csv(do.call(rbind, fits), file.path(directory, "fits.csv"), row.names = FALSE)
}

if (sys.nframe() == 0L) {
    args <- commandArgs(trailingOnly = TRUE)
    if (length(args) == 2L && args[1L] == "parity") {
        parity(args[2L])
    } else if (identical(args, "colon")) {
        colon()
    } else if (identical(args, "stress")) {
        stress()
    } else if (identical(args, "native")) {
        stress(native_only = TRUE)
    } else {
        colon()
        stress()
    }
}
