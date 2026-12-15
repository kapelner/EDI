source("R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/harness.R"); source("R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/kernels.R")
out = list()
for (nm in c("negbin","propodds","ord_cauchit","adjcat","weibull","zip","logistic_glmm","gaussian_lmm","hurdle_pois_glmm","weibull_frailty")) {
  K = KS[[nm]]
  for (cl in list(list(n = 5000, st = FALSE), list(n = K$stress_n, st = TRUE))) for (s in 1:2) {
    d = K$gen(cl$n, s, cl$st)
    for (tol in list(NULL, 1e-10, 1e-12)) {
      r = measure(K, d, "lbfgs", tol); r$kernel = nm; r$n = cl$n; r$stress = cl$st; r$seed = s; r$tol = if (is.null(tol)) "default" else format(tol)
      for (z in c("conv","niter","sec","gnorm","lambda","max_d_se")) if (is.null(r[[z]])) r[[z]] = NA
      out[[length(out) + 1]] = r[, c("kernel","n","stress","seed","tol","conv","niter","sec","gnorm","lambda","max_d_se")]
      cat(sprintf("%-16s n=%-6d s=%d tol=%-8s conv=%s it=%s sec=%.2f lam=%.2e\n", nm, cl$n, s, r$tol, r$conv, r$niter, r$sec, r$lambda))
    }
  }
}
write.csv(do.call(rbind, out), "R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/tolsweep.csv", row.names = FALSE)
