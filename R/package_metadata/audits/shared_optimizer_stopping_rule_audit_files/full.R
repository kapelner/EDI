source("R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/harness.R"); source("R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/kernels.R")
args = commandArgs(TRUE); sel = if (length(args)) strsplit(args[1], ",")[[1]] else names(KS)
for (nm in sel) {
  algs = if (nm %in% c("ls_aft","cpoisson")) "default" else c("lbfgs","newton_raphson")
  r = tryCatch(run_kernel(nm, KS[[nm]], c(50, 500, 5000), 1:3, algs, stress = TRUE), error = function(e) { cat(nm, "ERR", conditionMessage(e), "\n"); NULL })
  if (!is.null(r)) write.csv(r, sprintf("R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/res_%s.csv", nm), row.names = FALSE)
}
