source("R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/load.R")
suppressMessages(library(Matrix))

# ---------------------------------------------------------------------------------------------
# Generic measurement: at the kernel's reported point, gradient norm, lambda = sqrt(g' I^-1 g),
# then an R-level Newton polish with the kernel's own exported score/Hessian to machine precision,
# and max |theta - theta_tight| / SE_tight.
# ---------------------------------------------------------------------------------------------
sym = function(M) (M + t(M)) / 2
info_from_H = function(H) { H = sym(as.matrix(H)); if (mean(diag(H)) < 0) -H else H }
num_jac = function(f, x, h = 1e-6) {
  k = length(x); J = matrix(0, k, k)
  for (j in 1:k) { e = rep(0, k); hh = h * max(1, abs(x[j])); e[j] = hh; J[, j] = (f(x + e) - f(x - e)) / (2 * hh) }
  J
}
safe_solve = function(A, b) tryCatch(solve(A, b), error = function(e) rep(NA_real_, length(b)))

newton_polish_R = function(theta, score_f, hess_f, maxit = 40) {
  sgn = NA; lams = c()
  for (it in 1:maxit) {
    g = score_f(theta); I = info_from_H(hess_f(theta))
    st = safe_solve(I, g); if (anyNA(st)) return(list(theta = theta, ok = FALSE, steps6 = NA, steps4 = NA))
    lam = sqrt(abs(sum(g * st))); lams = c(lams, lam)
    if (is.na(sgn)) {
      a = sqrt(sum(score_f(theta + st)^2)); b = sqrt(sum(score_f(theta - st)^2)); sgn = if (isTRUE(a < b)) 1 else -1
    }
    theta = theta + sgn * st
    if (!is.finite(lam) || lam < 1e-11) break
  }
  list(theta = theta, ok = TRUE, lam_final = lam, steps6 = which(lams <= 1e-6)[1] - 1, steps4 = which(lams <= 1e-4)[1] - 1)
}

measure = function(K, dat, alg, tol = NULL) {
  t0 = proc.time()[["elapsed"]]
  fit = tryCatch(K$fit(dat, alg, tol, NULL), error = function(e) e)
  el = proc.time()[["elapsed"]] - t0
  if (inherits(fit, "error")) return(data.frame(err = conditionMessage(fit)))
  theta = K$theta(fit)
  conv = isTRUE(fit$converged); niter = if (!is.null(fit$num_iter)) fit$num_iter else if (!is.null(fit$niter)) fit$niter else NA
  if (!is.null(K$score)) {
    sub = if (!is.null(K$sub)) K$sub else seq_along(theta); full = theta
    expand = function(ts) { z = full; z[sub] = ts; z }
    sf = function(th) K$score(dat, expand(th))[sub]
    hf = if (!is.null(K$hess)) function(th) as.matrix(K$hess(dat, expand(th)))[sub, sub, drop = FALSE] else function(th) num_jac(sf, th)
    theta = theta[sub]
    g = sf(theta); I = info_from_H(hf(theta))
    lam = sqrt(abs(sum(g * safe_solve(I, g))))
    th0 = proc.time()[["elapsed"]]; invisible(hf(theta)); hsec = proc.time()[["elapsed"]] - th0
    pol = newton_polish_R(theta, sf, hf); steps6 = pol$steps6; steps4 = pol$steps4
    th_t = pol$theta; I_t = info_from_H(hf(th_t)); ref = "R-Newton"
  } else {
    # tight kernel refit (tol 1e-14, Newton, warm start), then a second pass
    ft = tryCatch(K$fit(dat, "newton_raphson", 1e-14, theta), error = function(e) NULL)
    if (is.null(ft)) return(data.frame(err = "tight refit failed"))
    ft2 = tryCatch(K$fit(dat, "newton_raphson", 1e-14, K$theta(ft)), error = function(e) ft)
    th_t = K$theta(ft2); I_t = K$info(ft2); ref = "kernel tol1e-14"
    steps6 = NA; steps4 = NA; hsec = NA
    g = NA; d0 = theta - th_t; lam = sqrt(abs(sum(d0 * (I_t %*% d0))))  # first-order equivalent
  }
  V_t = tryCatch(solve(I_t), error = function(e) matrix(NA, length(th_t), length(th_t)))
  se = sqrt(pmax(diag(V_t), 0))
  d = theta - th_t
  jT = if (!is.null(K$jT)) K$jT else NA
  if (!is.null(K$sub)) jT = match(jT, K$sub)
  data.frame(conv = conv, niter = niter, sec = round(el, 3),
             gnorm = if (length(g) > 1 || !is.na(g[1])) sqrt(sum(g^2)) else if (!is.null(fit$gradient_norm)) fit$gradient_norm else NA,
             rep_gnorm = if (!is.null(fit$gradient_norm)) fit$gradient_norm else NA,
             lambda = lam, max_d_se = max(abs(d) / se), dT_se = if (!is.na(jT)) abs(d[jT]) / se[jT] else NA,
             ref = ref, k = length(theta), steps4 = steps4, steps6 = steps6, hess_sec = round(hsec, 4), err = "")
}

run_kernel = function(name, K, ns, seeds, algs, stress = TRUE) {
  out = list()
  cells = c(lapply(ns, function(n) list(n = n, stress = FALSE)), if (stress) list(list(n = K$stress_n, stress = TRUE)))
  for (cl in cells) for (s in seeds) {
    dat = K$gen(cl$n, s, cl$stress)
    for (a in algs) {
      r = tryCatch(measure(K, dat, a), error = function(e) data.frame(err = conditionMessage(e)))
      r$kernel = name; r$n = cl$n; r$stress = cl$stress; r$seed = s; r$alg = a
      out[[length(out) + 1]] = r
      cat(sprintf("%-14s n=%-6d st=%d s=%d %-15s conv=%s gn=%.2e lam=%.2e dSE=%.2e %s\n", name, cl$n, cl$stress, s, a,
                  r$conv[1], if (is.null(r$gnorm)) NA else r$gnorm[1], if (is.null(r$lambda)) NA else r$lambda[1],
                  if (is.null(r$max_d_se)) NA else r$max_d_se[1], r$err[1]))
    }
  }
  do.call(rbind, lapply(out, function(z) { for (nm in c("conv","niter","sec","gnorm","rep_gnorm","lambda","max_d_se","dT_se","ref","k","steps4","steps6","hess_sec","err")) if (is.null(z[[nm]])) z[[nm]] = NA; z }))
}

# ---------------------------------------------------------------------------------------------
# data
# ---------------------------------------------------------------------------------------------
base_cov = function(n, seed) { set.seed(seed); w = rbinom(n, 1, 0.5); x1 = rnorm(n); x2 = rnorm(n); list(n = n, w = w, x1 = x1, x2 = x2, X = cbind(1, w, x1, x2), Xn = cbind(w, x1, x2)) }
ord_y = function(eta, cuts) as.integer(cut(eta + rlogis(length(eta)), c(-Inf, cuts, Inf), labels = FALSE))
pairs_id = function(n) as.integer(rep(seq_len(ceiling(n / 2)), each = 2)[1:n])
`%||%` = function(a, b) if (is.null(a)) b else a
tolarg = function(tol, def) if (is.null(tol)) def else tol
