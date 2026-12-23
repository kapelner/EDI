KS = list()

# ---------------- counts ----------------
KS$negbin = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); mu = exp((if (st) 4.5 else 1) + 0.3 * d$w + 0.2 * d$x1 - 0.1 * d$x2); d$y = rnbinom(n, mu = mu, size = if (st) 50 else 3); d },
  fit = function(d, alg, tol, warm) fast_neg_bin_with_var_cpp(d$X, d$y, warm_start_params = warm, eps_g = tolarg(tol, 1e-6), optimization_alg = alg),
  theta = function(f) c(f$b, log(f$theta_hat)),
  score = function(d, th) get_negbin_regression_score_cpp(d$X, d$y, th),
  hess = function(d, th) get_negbin_regression_hessian_cpp(d$X, d$y, th))

zap_gen = function(hurdle) function(n, s, st) { d = base_cov(n, s); mu = exp((if (st) 4 else 1) + 0.3 * d$w + 0.2 * d$x1); pz = plogis(-0.5 + 0.3 * d$x2)
  if (hurdle) { yp = rpois(n, mu); while (any(yp == 0)) { i = yp == 0; yp[i] = rpois(sum(i), mu[i]) }; d$y = ifelse(runif(n) < pz, 0, yp) } else d$y = ifelse(runif(n) < pz, 0, rpois(n, mu)); d }
KS$zip = list(stress_n = 20000, jT = 2, gen = zap_gen(FALSE),
  fit = function(d, alg, tol, warm) fast_zero_augmented_poisson_cpp(d$X, d$y, d$X, FALSE, warm_start_params = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg),
  theta = function(f) f$params,
  score = function(d, th) get_zero_augmented_poisson_score_cpp(d$X, d$y, d$X, th, FALSE),
  hess = function(d, th) get_zero_augmented_poisson_hessian_cpp(d$X, d$y, d$X, th, FALSE))
KS$hurdle_pois = KS$zip; KS$hurdle_pois$gen = zap_gen(TRUE)
KS$hurdle_pois$fit = function(d, alg, tol, warm) fast_zero_augmented_poisson_cpp(d$X, d$y, d$X, TRUE, warm_start_params = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg)
KS$hurdle_pois$score = function(d, th) get_zero_augmented_poisson_score_cpp(d$X, d$y, d$X, th, TRUE)
KS$hurdle_pois$hess = function(d, th) get_zero_augmented_poisson_hessian_cpp(d$X, d$y, d$X, th, TRUE)

KS$zinb = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); mu = exp((if (st) 4 else 1) + 0.3 * d$w + 0.2 * d$x1); pz = plogis(-0.5 + 0.3 * d$x2); d$y = ifelse(runif(n) < pz, 0, rnbinom(n, mu = mu, size = if (st) 20 else 2)); d },
  fit = function(d, alg, tol, warm) fast_zinb_cpp(d$X, d$X, d$y, warm_start_params = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg),
  theta = function(f) f$params, info = function(f) info_from_H(f$observed_information))

KS$trunc_negbin = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); mu = exp((if (st) 4 else 1) + 0.3 * d$w + 0.2 * d$x1); y = rnbinom(n, mu = mu, size = if (st) 20 else 2); keep = y > 0; d$X = d$X[keep, ]; d$y = y[keep]; d },
  fit = function(d, alg, tol, warm) fast_truncated_negbin_count_cpp(d$X, d$y, warm_start_params = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg),
  theta = function(f) if (!is.null(f$params)) f$params else c(f$b, log(f$theta_hat)),
  score = function(d, th) get_hurdle_negbin_count_score_cpp(d$X, d$y, th),
  hess = function(d, th) get_hurdle_negbin_count_hessian_cpp(d$X, d$y, th))

KS$poisson_nr = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); d$y = rpois(n, exp((if (st) 5 else 1) + 0.3 * d$w + 0.2 * d$x1)); d },
  fit = function(d, alg, tol, warm) fast_poisson_regression_cpp(d$X, d$y, warm_start_beta = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg),
  theta = function(f) f$b %||% f$coefficients,
  score = function(d, th) get_poisson_regression_score_cpp(d$X, d$y, th),
  hess = function(d, th) get_poisson_regression_hessian_cpp(d$X, th))

KS$logistic_lbfgs = list(stress_n = 50000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); d$y = rbinom(n, 1, plogis(-0.2 + 0.5 * d$w + 0.3 * d$x1 - 0.2 * d$x2)); d },
  fit = function(d, alg, tol, warm) fast_logistic_regression_cpp(d$X, d$y, warm_start_beta = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg),
  theta = function(f) f$b %||% f$coefficients,
  score = function(d, th) get_logistic_regression_score_cpp(d$X, d$y, th),
  hess = function(d, th) get_logistic_regression_hessian_cpp(d$X, th))
KS$probit_lbfgs = KS$logistic_lbfgs
KS$probit_lbfgs$fit = function(d, alg, tol, warm) fast_probit_regression_cpp(d$X, d$y, warm_start_beta = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg)
KS$probit_lbfgs$score = function(d, th) get_probit_regression_score_cpp(d$X, d$y, th)
KS$probit_lbfgs$hess = function(d, th) num_jac(function(b) get_probit_regression_score_cpp(d$X, d$y, b), th)

# ---------------- proportions ----------------
KS$beta = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); mu = plogis(0.2 + 0.5 * d$w + 0.3 * d$x1); phi = if (st) 1000 else 20; d$y = rbeta(n, mu * phi, (1 - mu) * phi); d$y = pmin(pmax(d$y, 1e-6), 1 - 1e-6); d },
  fit = function(d, alg, tol, warm) fast_beta_regression_with_var_cpp(d$X, d$y, optimization_alg = alg),
  theta = function(f) c(f$coefficients, log(f$phi)),
  score = function(d, th) get_beta_regression_score_cpp(d$X, d$y, th),
  hess = function(d, th) get_beta_regression_hessian_cpp(d$X, d$y, th))
KS$zoib = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); mu = plogis(0.2 + 0.5 * d$w + 0.3 * d$x1); phi = if (st) 1000 else 20; y = rbeta(n, mu * phi, (1 - mu) * phi); u = runif(n); y[u < 0.1] = 0; y[u > 0.9] = 1; d$y = y; d$X = d$X[, 1:3]; d },
  fit = function(d, alg, tol, warm) fast_zero_one_inflated_beta_cpp(d$X, d$X, d$y, optimization_alg = alg),
  theta = function(f) f$params,
  score = function(d, th) get_zero_one_inflated_beta_score_cpp(d$X, d$X, d$y, th),
  hess = function(d, th) get_zero_one_inflated_beta_hessian_cpp(d$X, d$X, d$y, th))

# ---------------- ordinal ----------------
ord_gen = function(n, s, st) { d = base_cov(n, s); d$y = ord_y(0.5 * d$w + 0.4 * d$x1 - 0.2 * d$x2, c(-1, 0, 1)); d }
mk_ord = function(fitf, scoref, hessf, jT = 1) list(stress_n = 50000, jT = jT, gen = ord_gen, fit = fitf, theta = function(f) f$params, score = scoref, hess = hessf)
KS$propodds = mk_ord(function(d, alg, tol, warm) fast_ordinal_regression_with_var_cpp(d$Xn, d$y, warm_start_params = warm, tol = tolarg(tol, 1e-6), optimization_alg = alg),
  function(d, th) get_ordinal_regression_score_cpp(d$Xn, d$y, th), function(d, th) get_ordinal_regression_hessian_cpp(d$Xn, d$y, th))
KS$ord_probit = mk_ord(function(d, alg, tol, warm) fast_ordinal_probit_regression_with_var_cpp(d$Xn, d$y, warm_start_params = warm, tol = tolarg(tol, 1e-6), optimization_alg = alg),
  function(d, th) get_ordinal_probit_regression_score_cpp(d$Xn, d$y, th), function(d, th) get_ordinal_probit_regression_hessian_cpp(d$Xn, d$y, th))
KS$ord_cloglog = mk_ord(function(d, alg, tol, warm) fast_ordinal_cloglog_regression_with_var_cpp(d$Xn, d$y, warm_start_params = warm, tol = tolarg(tol, 1e-6), optimization_alg = alg),
  function(d, th) get_ordinal_cloglog_regression_score_cpp(d$Xn, d$y, th), function(d, th) get_ordinal_cloglog_regression_hessian_cpp(d$Xn, d$y, th))
KS$ord_cauchit = mk_ord(function(d, alg, tol, warm) fast_ordinal_cauchit_regression_with_var_cpp(d$Xn, d$y, warm_start_params = warm, tol = tolarg(tol, 1e-6), optimization_alg = alg),
  function(d, th) get_ordinal_cauchit_regression_score_cpp(d$Xn, d$y, th), function(d, th) get_ordinal_cauchit_regression_hessian_cpp(d$Xn, d$y, th))
KS$adjcat = mk_ord(function(d, alg, tol, warm) fast_adjacent_category_logit_with_var_cpp(d$Xn, d$y, warm_start_params = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg),
  function(d, th) get_adjacent_category_logit_score_cpp(d$Xn, d$y, th), function(d, th) get_adjacent_category_logit_hessian_cpp(d$Xn, d$y, th))
KS$contratio = mk_ord(function(d, alg, tol, warm) fast_continuation_ratio_regression_with_var_cpp(d$Xn, d$y, warm_start_beta = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg),
  function(d, th) get_continuation_ratio_regression_score_cpp(d$Xn, d$y, th), function(d, th) get_continuation_ratio_regression_hessian_cpp(d$Xn, d$y, th))
KS$stereotype = mk_ord(function(d, alg, tol, warm) fast_stereotype_logit_with_var_cpp(d$Xn, d$y, warm_start_params = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg),
  function(d, th) get_stereotype_logit_score_cpp(d$Xn, d$y, th), function(d, th) get_stereotype_logit_hessian_cpp(d$Xn, d$y, th))

# ---------------- survival ----------------
surv_gen = function(n, s, st) { d = base_cov(n, s); tt = rweibull(n, 1.5, exp(1 + 0.3 * d$w + 0.2 * d$x1)); cc = rexp(n, if (st) 0.01 else 0.1); d$ys = pmin(tt, cc); d$dead = as.numeric(tt <= cc); d }
KS$weibull = list(stress_n = 50000, jT = 2, gen = surv_gen,
  fit = function(d, alg, tol, warm) fast_weibull_regression_cpp(d$X, d$ys, d$dead, warm_start_params = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg),
  theta = function(f) f$params,
  score = function(d, th) get_weibull_regression_score_cpp(d$X, d$ys, d$dead, th),
  hess = function(d, th) get_weibull_regression_hessian_cpp(d$X, d$ys, d$dead, th))
KS$weibull_general = list(stress_n = 50000, jT = 2, gen = function(n, s, st) { d = surv_gen(n, s, st); d$yL = d$ys; d$yR = ifelse(d$dead == 1, d$ys, Inf); d },
  fit = function(d, alg, tol, warm) fast_weibull_regression_general_cpp(d$X, d$ys, d$yL, d$yR, warm_start_params = warm, tol = tolarg(tol, 1e-8), optimization_alg = alg),
  theta = function(f) f$params,
  score = function(d, th) get_weibull_regression_general_score_cpp(d$X, d$ys, d$yL, d$yR, th),
  hess = function(d, th) get_weibull_regression_general_hessian_cpp(d$X, d$ys, d$yL, d$yR, th))
KS$cox = list(stress_n = 20000, jT = 1, gen = surv_gen,
  fit = function(d, alg, tol, warm) fast_coxph_regression_cpp(d$Xn, d$ys, d$dead, warm_start_beta = warm, tol = tolarg(tol, 1e-9), optimization_alg = alg),
  theta = function(f) f$coefficients,
  score = function(d, th) get_coxph_score_cpp(d$Xn, d$ys, d$dead, th),
  hess = function(d, th) get_coxph_hessian_cpp(d$Xn, d$ys, d$dead, th))
KS$dep_cens = list(stress_n = 20000, jT = 2, gen = surv_gen,
  fit = function(d, alg, tol, warm) fast_dep_cens_transform_optim_cpp(d$X, d$ys, d$dead, warm_start_params = warm, reltol = tolarg(tol, 1e-9), optimization_alg = alg),
  theta = function(f) f$params %||% f$par,
  score = function(d, th) get_dep_cens_transform_score_cpp(d$X, d$ys, d$dead, th),
  hess = function(d, th) get_dep_cens_transform_hessian_cpp(d$X, d$ys, d$dead, th))
KS$ls_aft = list(stress_n = 50000, jT = 2, gen = surv_gen,
  fit = function(d, alg, tol, warm) fast_location_scale_aft_regression_cpp(d$X, d$ys, d$dead, tol = tolarg(tol, 1e-8)),
  theta = function(f) f$params, info = function(f) info_from_H(f$observed_information))

# ---------------- mixed / clustered ----------------
KS$logistic_glmm = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); d$g = pairs_id(n); u = rnorm(max(d$g))[d$g]; d$y = rbinom(n, 1, plogis(-0.2 + 0.5 * d$w + 0.3 * d$x1 + u)); d },
  fit = function(d, alg, tol, warm) fast_logistic_glmm_cpp(d$X, d$y, d$g, 1L, warm_start_params = warm, eps_g = tolarg(tol, 1e-6), optimization_alg = alg),
  theta = function(f) f$params,
  score = function(d, th) get_logistic_glmm_score_cpp(d$X, d$y, d$g, th),
  hess = function(d, th) get_logistic_glmm_hessian_cpp(d$X, d$y, d$g, th))
KS$poisson_glmm = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); d$g = pairs_id(n); u = 0.5 * rnorm(max(d$g))[d$g]; d$y = rpois(n, exp((if (st) 4 else 1) + 0.3 * d$w + 0.2 * d$x1 + u)); d },
  fit = function(d, alg, tol, warm) fast_poisson_glmm_cpp(d$X, d$y, d$g, 1L, warm_start_params = warm, eps_g = tolarg(tol, 1e-6), optimization_alg = alg),
  theta = function(f) c(f$b, f$log_sigma),
  score = function(d, th) get_poisson_glmm_score_cpp(d$X, d$y, d$g, th),
  hess = function(d, th) get_poisson_glmm_hessian_cpp(d$X, d$y, d$g, th))
KS$hurdle_pois_glmm = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); d$g = pairs_id(n); u = 0.5 * rnorm(max(d$g))[d$g]; mu = exp((if (st) 3 else 1) + 0.3 * d$w + 0.2 * d$x1 + u)
    yp = rpois(n, mu); while (any(yp == 0)) { i = yp == 0; yp[i] = rpois(sum(i), mu[i]) }; d$y = ifelse(runif(n) < plogis(-0.5 + 0.3 * d$w), 0, yp); d },
  fit = function(d, alg, tol, warm) fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L, warm_start_params = warm, eps_g = tolarg(tol, 1e-6), optimization_alg = alg),
  theta = function(f) f$params,
  score = function(d, th) get_hurdle_poisson_glmm_score_cpp(d$X, d$y, d$g, th),
  hess = function(d, th) get_hurdle_poisson_glmm_hessian_cpp(d$X, d$y, d$g, th))
KS$ordinal_glmm = list(stress_n = 20000, jT = 1,
  gen = function(n, s, st) { d = base_cov(n, s); d$g = pairs_id(n); u = rnorm(max(d$g))[d$g]; d$y = ord_y(0.5 * d$w + 0.4 * d$x1 + u, c(-1, 0, 1)); d },
  fit = function(d, alg, tol, warm) fast_ordinal_glmm_cpp(d$Xn, d$y, d$g, 4L, 0L, warm_start_params = warm, eps_g = tolarg(tol, 1e-6), optimization_alg = alg),
  theta = function(f) f$params,
  score = function(d, th) get_ordinal_glmm_score_cpp(d$Xn, d$y, d$g, th, 4L),
  hess = function(d, th) get_ordinal_glmm_hessian_cpp(d$Xn, d$y, d$g, th, 4L))
KS$weibull_frailty = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); d$g = pairs_id(n); u = 0.5 * rnorm(max(d$g))[d$g]; tt = rweibull(n, 1.5, exp(1 + 0.3 * d$w + 0.2 * d$x1 + u)); cc = rexp(n, if (st) 0.01 else 0.1); d$ys = pmin(tt, cc); d$dead = as.numeric(tt <= cc); d },
  fit = function(d, alg, tol, warm) fast_weibull_frailty_cpp(d$X, d$ys, d$dead, d$g, warm_start_params = warm, eps_g = tolarg(tol, 1e-6), optimization_alg = alg),
  theta = function(f) f$params,
  score = function(d, th) get_weibull_frailty_score_cpp(d$X, d$ys, d$dead, d$g, th),
  hess = function(d, th) get_weibull_frailty_hessian_cpp(d$X, d$ys, d$dead, d$g, th))
KS$gaussian_lmm = list(stress_n = 20000, jT = 2,
  gen = function(n, s, st) { d = base_cov(n, s); d$g = pairs_id(n); sc = if (st) 1000 else 1; d$y = sc * (1 + 0.5 * d$w + 0.3 * d$x1 + rnorm(max(d$g))[d$g] + rnorm(n)); d },
  fit = function(d, alg, tol, warm) fast_gaussian_lmm_cpp(d$X, d$y, d$g, warm_start_params = warm, eps_g = tolarg(tol, 1e-6), optimization_alg = alg),
  theta = function(f) f$params,
  score = function(d, th) get_gaussian_lmm_score_cpp(d$X, d$y, d$g, th))

pair_bin = function(n, s, st, cont = FALSE) {
  set.seed(s); m = n %/% 2; x1 = rnorm(2 * m); w = rep(c(1, 0), m); g = rep(1:m, each = 2); u = rnorm(m)[g]
  y = rbinom(2 * m, 1, plogis(-0.2 + 0.5 * w + 0.4 * x1 + u))
  yT = y[w == 1]; yC = y[w == 0]; disc = which(yT != yC)
  X_disc = cbind(1, x1[w == 1][disc] - x1[w == 0][disc]); y_disc = as.numeric(yT[disc])
  conc_rows = which(g %in% setdiff(1:m, disc))
  nR = n %/% 3; xr = rnorm(nR); wr = rbinom(nR, 1, 0.5); yr = rbinom(nR, 1, plogis(-0.2 + 0.5 * wr + 0.4 * xr + rnorm(nR)))
  list(X_disc = X_disc, y_disc = y_disc, X_conc = rbind(cbind(1, w, x1)[conc_rows, ], cbind(1, wr, xr)), y_conc = as.numeric(c(y[conc_rows], yr)), g_conc = as.integer(c(g[conc_rows], m + seq_len(nR))))
}
KS$clogit_glmm = list(stress_n = 20000, jT = 2, sub = 2:3, gen = pair_bin,
  fit = function(d, alg, tol, warm) fast_clogit_plus_glmm_cpp(d$X_disc, d$y_disc, d$X_conc, d$y_conc, d$g_conc, TRUE, TRUE, warm_start_params = warm, eps_g = tolarg(tol, 1e-5), optimization_alg = alg),
  theta = function(f) f$params,
  score = function(d, th) get_clogit_plus_glmm_score_cpp(d$X_disc, d$y_disc, d$X_conc, d$y_conc, d$g_conc, th, TRUE, TRUE),
  hess = function(d, th) get_clogit_plus_glmm_hessian_cpp(d$X_disc, d$y_disc, d$X_conc, d$y_conc, d$g_conc, th, TRUE, TRUE))
cpois_gen = function(n, s, st) {
  set.seed(s); m = n %/% 3; nR = n - 2 * m; x = rnorm(2 * m); w = rep(c(1, 0), m); g = rep(1:m, each = 2); u = rnorm(m, 0, 0.5)[g]
  b0 = if (st) 4 else 1
  y = rpois(2 * m, exp(b0 + 0.3 * w + 0.2 * x + u)); yT = y[w == 1]; yC = y[w == 0]
  xd = x[w == 1] - x[w == 0]; nk = yT + yC; keep = nk > 0
  xr = rnorm(nR); wr = rbinom(nR, 1, 0.5); yr = rpois(nR, exp(b0 + 0.3 * wr + 0.2 * xr))
  list(yT = as.numeric(yT[keep]), nk = as.numeric(nk[keep]), Xd = matrix(xd[keep], ncol = 1), yr = as.numeric(yr), wr = as.numeric(wr), Xr = matrix(xr, ncol = 1))
}
KS$cpoisson = list(stress_n = 20000, jT = 2, gen = cpois_gen,
  fit = function(d, alg, tol, warm) fast_cpoisson_combined_with_var_cpp(d$yT, d$nk, d$Xd, d$yr, d$wr, d$Xr, tol = tolarg(tol, 1e-8), warm_start_params = warm),
  theta = function(f) f$params %||% f$b,
  score = function(d, th) get_cpoisson_combined_score_cpp(d$yT, d$nk, d$Xd, d$yr, d$wr, d$Xr, th),
  hess = function(d, th) get_cpoisson_combined_hessian_cpp(d$yT, d$nk, d$Xd, d$yr, d$wr, d$Xr, th))
KS$strat_cox = list(stress_n = 20000, jT = 1, gen = function(n, s, st) { d = surv_gen(n, s, st); d$strata = as.integer(rep(1:max(1, n %/% 50), length.out = n)); d },
  fit = function(d, alg, tol, warm) fast_stratified_coxph_regression_cpp(d$Xn, d$ys, d$dead, d$strata, warm_start_beta = warm, tol = tolarg(tol, 1e-9), optimization_alg = alg),
  theta = function(f) f$coefficients,
  score = function(d, th) get_stratified_coxph_score_cpp(d$Xn, d$ys, d$dead, d$strata, th),
  hess = function(d, th) get_stratified_coxph_hessian_cpp(d$Xn, d$ys, d$dead, d$strata, th))
clay_gen = function(n, s, st) { d = KS$weibull_frailty$gen(n, s, st); m = n %/% 2; d$pidx = cbind(seq(0, 2 * m - 1, 2), seq(1, 2 * m - 1, 2)); storage.mode(d$pidx) = "integer"
  d$sing = integer(0); d$start = c(coef(lm(log(d$ys) ~ d$X[, -1])), log(0.7), log(0.5)); d }
KS$clayton = list(stress_n = 20000, jT = 2, gen = clay_gen,
  fit = function(d, alg, tol, warm) fast_clayton_weibull_aft_optim_cpp(d$X, d$ys, d$dead, d$pidx, d$sing, warm %||% d$start, reltol = tolarg(tol, 1e-9), optimization_alg = alg),
  theta = function(f) f$params %||% f$par,
  score = function(d, th) get_clayton_weibull_aft_score_cpp(d$X, d$ys, d$dead, d$pidx, d$sing, th),
  hess = function(d, th) get_clayton_weibull_aft_hessian_cpp(d$X, d$ys, d$dead, d$pidx, d$sing, th))
KS$ordinal_clmm = list(stress_n = 20000, jT = 1, gen = KS$ordinal_glmm$gen,
  fit = function(d, alg, tol, warm) fast_ordinal_clmm_cpp(d$Xn, d$y, d$g, 4L, 0L, warm_start_params = warm, eps_g = tolarg(tol, 1e-6), optimization_alg = alg),
  theta = function(f) f$params, score = KS$ordinal_glmm$score, hess = KS$ordinal_glmm$hess)
