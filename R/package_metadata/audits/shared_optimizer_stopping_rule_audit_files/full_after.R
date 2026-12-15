# DECISION-v1.1.0-TODO-325: the same grid as full.R, rerun after the scale-free stopping rule landed (default
# convergence_tol = 1e-6), against the installed build. L-BFGS (the class default for most kernels) for every kernel;
# Newton-Raphson too unless the second argument is "lbfgs". Output: after/res_<kernel>.csv.
source("R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/harness.R"); source("R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/kernels.R")
args = commandArgs(TRUE); sel = if (length(args) && nzchar(args[1])) strsplit(args[1], ",")[[1]] else names(KS)
only_lbfgs = length(args) >= 2 && identical(args[2], "lbfgs")
for (nm in sel) {
  algs = if (nm %in% c("ls_aft","cpoisson")) "default" else if (only_lbfgs) "lbfgs" else c("lbfgs","newton_raphson")
  r = tryCatch(run_kernel(nm, KS[[nm]], c(50, 500, 5000), 1:3, algs, stress = TRUE), error = function(e) { cat(nm, "ERR", conditionMessage(e), "\n"); NULL })
  if (!is.null(r)) write.csv(r, sprintf("R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/after/res_%s.csv", nm), row.names = FALSE)
}
