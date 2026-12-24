library(testthat)
library(EDI)

# v1.0.7-TODO-177: the random-intercept kernels integrate groups larger than two rows by mode-centred adaptive
# Gauss-Hermite. At the default node count the likelihood of groups of 3-6 and 10 rows must equal an independent
# per-group integral, at a random-effect SD of 2 where a plain 20-node rule does not (checked below, so the fixture
# can tell the two apart). The conditional-logit + GLMM, CLMM (logit, probit, cloglog) and hurdle-Poisson kernels have
# no other test on groups larger than two. The cauchit CLMM keeps the plain rule, so it is only checked to warn.

E <- asNamespace("EDI")
sizes <- c(rep(3:6, 6L), rep(10L, 4L))
g <- rep(seq_along(sizes), sizes)
n <- length(g)
rows <- split(seq_len(n), g)
sigma <- 2
cuts <- c(-Inf, -0.75, 0.65, Inf)
lsig <- function(x) plogis(x, log.p = TRUE)
cdfs <- list(logit = plogis, probit = pnorm, cloglog = function(z) -expm1(-exp(z)))

# -log likelihood from log f(y_i | z), z ~ N(0, 1): integrate() over the region around each group's peak, or the
# plain 20-node rule.
group_nll <- function(log_row, rule = c("integrate", "plain20")) {
	rule <- match.arg(rule)
	gh <- statmod::gauss.quad.prob(20L, "normal")
	-sum(vapply(rows, function(i) {
		lg <- function(z) rowSums(matrix(vapply(i, function(j) log_row(j, z), numeric(length(z))), length(z)))
		if (rule == "plain20") return(log(sum(gh$weights * exp(lg(gh$nodes)))))
		grid <- seq(-12, 12, by = 0.02)
		v <- lg(grid) + dnorm(grid, log = TRUE)
		keep <- range(grid[v > max(v) - 40])
		breaks <- seq(keep[1L], keep[2L], length.out = 9L)
		f <- function(z) exp(lg(z) + dnorm(z, log = TRUE) - max(v))
		max(v) + log(sum(vapply(1:8, function(k) integrate(f, breaks[k], breaks[k + 1L], rel.tol = 1e-10)$value, 0)))
	}, 0))
}
num_score <- function(nll, p, h = 1e-4) vapply(seq_along(p), function(j) {
	d <- replace(numeric(length(p)), j, h)
	-(nll(p + d) - nll(p - d)) / (2 * h)
}, 0)

set.seed(1770)
x <- rnorm(n)
eta0 <- 0.5 * x
u <- rnorm(length(sizes), sd = sigma)[g]
X1 <- cbind(1, x)
y_bin <- as.numeric(rbinom(n, 1L, plogis(eta0 + u)))
y_pois <- as.numeric(rpois(n, exp(eta0 + u)))
mu <- exp(eta0 + u)
y_pos <- pmax(1, qpois(exp(-mu) + runif(n) * -expm1(-mu), mu))
time <- rweibull(n, 1.4, exp(eta0 + u))
cens <- rexp(n, 0.15)
y_surv <- pmin(time, cens)
dead <- as.numeric(time <= cens)
latent <- list(logit = rlogis(n), probit = rnorm(n), cloglog = log(rexp(n)))
y_ord <- lapply(latent, function(e) as.integer(cut(eta0 + u + e, cuts)))

log_rows <- list(
	logistic = function(p) function(j, z) lsig((2 * y_bin[j] - 1) * (p[1L] + p[2L] * x[j] + exp(p[3L]) * z)),
	poisson = function(p) function(j, z) dpois(y_pois[j], exp(p[1L] + p[2L] * x[j] + exp(p[3L]) * z), log = TRUE),
	hurdle = function(p) function(j, z) {
		m <- exp(p[1L] + p[2L] * x[j] + exp(p[3L]) * z)
		dpois(y_pos[j], m, log = TRUE) - log(-expm1(-m))
	},
	frailty = function(p) function(j, z) {
		shape <- exp(-p[3L])
		lh <- shape * (log(y_surv[j]) - p[1L] - p[2L] * x[j] - exp(p[4L]) * z)
		dead[j] * (lh + log(shape / y_surv[j])) - exp(lh)
	},
	ordinal = function(p, link = "logit") function(j, z) {
		a <- c(-Inf, p[1L], p[1L] + exp(p[2L]), Inf)
		e <- p[3L] * x[j] + exp(p[4L]) * z
		k <- y_ord[[link]][j]
		log(cdfs[[link]](a[k + 1L] - e) - cdfs[[link]](a[k] - e))
	}
)
p_glm <- c(0.1, 0.5, log(sigma))
p_ord <- c(-0.75, log(1.4), 0.5, log(sigma))

test_that("logistic, hurdle-Poisson, frailty and ordinal GLMM likelihoods and scores equal the integral", {
	skip_if_not_installed("statmod")
	cases <- list(
		logistic = list("logistic_glmm", list(X1, y_bin, g, p_glm), p_glm),
		hurdle = list("hurdle_poisson_glmm", list(X1, y_pos, g, p_glm), p_glm),
		frailty = list("weibull_frailty", list(X1, y_surv, dead, g, c(0.1, 0.5, -log(1.4), log(sigma))),
			c(0.1, 0.5, -log(1.4), log(sigma))),
		ordinal = list("ordinal_glmm", list(cbind(x), y_ord$logit, g, p_ord, 3L), p_ord)
	)
	for (case in names(cases)) {
		cs <- cases[[case]]
		nll <- function(p) group_nll(log_rows[[case]](p))
		value <- do.call(E[[paste0("get_", cs[[1L]], "_neg_loglik_cpp")]], cs[[2L]])
		score <- do.call(E[[paste0("get_", cs[[1L]], "_score_cpp")]], cs[[2L]])
		expect_lt(abs(value - nll(cs[[3L]])), 1e-4, label = paste(case, "likelihood error"))
		expect_lt(max(abs(as.numeric(score) - num_score(nll, cs[[3L]]))), 1e-3, label = paste(case, "score error"))
		expect_gt(abs(group_nll(log_rows[[case]](cs[[3L]]), "plain20") - nll(cs[[3L]])), 1e-3,
			label = paste(case, "plain-rule error"))
	}
})

# These kernels have no likelihood export: fit the slope with everything else held, and compare the reported value
# with the integral at the returned slope, which must also be its maximum.
test_that("Poisson, conditional-logit + GLMM and CLMM fits equal the integral at their optimum", {
	skip_if_not_installed("statmod")
	check <- function(label, fit, slope, log_row, tol) {
		expect_true(fit$converged, label = paste(label, "converged"))
		nll <- function(b) group_nll(log_row(b))
		expect_lt(abs(fit$neg_loglik - nll(slope)), tol, label = paste(label, "likelihood error"))
		expect_lt(abs(num_score(nll, slope)), 10 * tol, label = paste(label, "score at the fit"))
		expect_gt(abs(group_nll(log_row(slope), "plain20") - nll(slope)), 5 * tol, label = paste(label, "plain-rule error"))
	}
	held <- list(fixed_idx = c(1L, 3L), fixed_values = p_glm[c(1L, 3L)])
	at <- function(case, b) log_rows[[case]](c(p_glm[1L], b, p_glm[3L]))
	fit <- do.call(E$fast_poisson_glmm_cpp, c(list(X1, y_pois, g, 1L), held))
	check("poisson", fit, fit$b[2L], function(b) at("poisson", b), 1e-4)
	fit <- do.call(E$fast_clogit_plus_glmm_cpp, c(list(matrix(0, 0L, 1L), numeric(0), X1, y_bin, g, FALSE, TRUE), held))
	check("clogit + GLMM", fit, fit$params[2L], function(b) at("logistic", b), 1e-4)
	for (link in names(cdfs)) {
		fit <- E$fast_ordinal_clmm_cpp(cbind(x), y_ord[[link]], g, 3L, 0L, link = link,
			fixed_idx = c(1L, 2L, 4L), fixed_values = p_ord[c(1L, 2L, 4L)])
		check(paste("CLMM", link), fit, fit$b[1L],
			function(b) log_rows$ordinal(replace(p_ord, 3L, b), link), if (link == "logit") 1e-4 else 1e-3)
	}
})

test_that("only a cauchit CLMM with a group larger than two warns that its integral is approximate", {
	set.seed(1)
	x2 <- rnorm(60)
	y2 <- as.integer(cut(0.5 * x2 + rcauchy(60), cuts))
	fit <- function(size, link) E$fast_ordinal_clmm_cpp(cbind(x2), y2, as.integer((0:59) %/% size), 3L, 0L, link = link)
	expect_warning(fit(3L, "cauchit"), "random-effect integral is approximate")
	expect_no_warning(fit(2L, "cauchit"), message = "random-effect integral")
	expect_no_warning(fit(3L, "logit"), message = "random-effect integral")
})
