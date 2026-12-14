# Regenerates fixtures/native_km_survdiff_golden.json: survival::survfit / quantile.survfit /
# summary(rmean =) / survdiff outputs on a few small seeded data sets, frozen so the native
# Kaplan-Meier and G(rho) kernels can be checked without the survival package (R and Python
# test suites). Doubles are strings ("%.17g", "NA", "Inf"). Run from R/package_tests/testthat_bulk:
#   Rscript fixtures/make_native_km_survdiff_golden.R
stopifnot(requireNamespace("survival"), requireNamespace("jsonlite"))
set.seed(424242)
mk <- function(n, cens, step) {
	t <- rexp(n, 0.25)
	c <- if (cens <= 0) rep(Inf, n) else rexp(n, 0.25 * cens / (1 - cens))
	y <- (round(pmin(t, c) * step) + 1) / step
	list(y = y, dead = as.integer(t <= c), w = as.integer(runif(n) < 0.5))
}
specs <- list(list(8, 0, 10), list(15, 0.3, 10), list(40, 0.5, 1), list(120, 0.2, 10), list(30, 0.85, 10))
km_cases <- list()
sd_cases <- list()
for (i in seq_along(specs)) {
	d <- do.call(mk, specs[[i]])
	cl <- c(0.95, 0.9, 0.8, 0.99, 0.95)[i]
	sf <- survival::survfit(survival::Surv(d$y, d$dead) ~ 1, conf.int = cl)
	q <- stats::quantile(sf, 0.5)
	tau <- max(d$y)
	tab <- summary(sf, rmean = tau)$table
	km_cases[[length(km_cases) + 1L]] <- list(
		id = paste0("km_", i), y = d$y, dead = d$dead, weights = numeric(0), conf_level = cl, tau = tau,
		time = sf$time, surv = sf$surv, std_err = sf$std.err,
		median = unname(q$quantile), lower = unname(q$lower), upper = unname(q$upper),
		rmean = unname(tab[["rmean"]]), se_rmean = unname(tab[["se(rmean)"]]))
	wt <- { e <- rexp(length(d$y)); e / sum(e) * length(d$y) }
	sfw <- survival::survfit(survival::Surv(d$y, d$dead) ~ 1, weights = wt)
	km_cases[[length(km_cases) + 1L]] <- list(
		id = paste0("km_weighted_", i), y = d$y, dead = d$dead, weights = wt, time = sfw$time, surv = sfw$surv)
	for (rho in c(0, 1)) {
		s <- survival::survdiff(survival::Surv(d$y, d$dead) ~ d$w, rho = rho)
		sd_cases[[length(sd_cases) + 1L]] <- list(
			id = paste0("survdiff_", i, "_rho", rho), y = d$y, dead = d$dead, w = d$w, rho = rho,
			obs = as.numeric(s$obs), exp = as.numeric(s$exp), var22 = s$var[2, 2], chisq = s$chisq, pvalue = s$pvalue)
	}
}
# Doubles are written as "%.17g" strings: exact round trip with R's as.numeric() and Python's
# float() (jsonlite's own number parser is not correctly rounded in the last bit).
enc <- function(x) {
	if (is.list(x)) return(lapply(x, enc))
	if (is.double(x)) return(ifelse(is.na(x), "NA", sprintf("%.17g", x)))
	x
}
km_cases <- enc(km_cases)
sd_cases <- enc(sd_cases)
out <- list(
	meta = list(
		survival_version = as.character(utils::packageVersion("survival")),
		r_version = R.version.string,
		generated = as.character(Sys.Date()),
		note = paste("survfit() default conf.type = 'log'; medians / limits are quantile.survfit(); rmean / se_rmean",
			"from summary(rmean = tau); survdiff arm order w = 0, w = 1; var22 = var[2, 2].")),
	cases = list(km = km_cases, survdiff = sd_cases))
jsonlite::write_json(out, file.path("fixtures", "native_km_survdiff_golden.json"),
	digits = I(17), auto_unbox = TRUE, na = "string", pretty = TRUE)
