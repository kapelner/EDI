fs = list.files("R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files", "^res_.*csv$", full.names = TRUE)
r = do.call(rbind, lapply(fs, function(f) { x = read.csv(f, stringsAsFactors = FALSE); x[, c("kernel","n","stress","seed","alg","conv","niter","sec","gnorm","lambda","max_d_se","dT_se","steps4","steps6","hess_sec","err")] }))
r$cell = ifelse(r$stress, "stress", paste0("n", r$n))
ok = r[is.na(r$err) | r$err == "", ]
f3 = function(x) if (all(is.na(x))) NA else formatC(max(x, na.rm = TRUE), format = "e", digits = 1)
agg = aggregate(cbind(gnorm, lambda, max_d_se) ~ kernel + alg + cell, data = ok, FUN = function(x) max(x), na.action = na.pass)
w = reshape(agg[, c("kernel","alg","cell","max_d_se")], idvar = c("kernel","alg"), timevar = "cell", direction = "wide")
w2 = reshape(agg[, c("kernel","alg","cell","lambda")], idvar = c("kernel","alg"), timevar = "cell", direction = "wide")
g2 = reshape(agg[, c("kernel","alg","cell","gnorm")], idvar = c("kernel","alg"), timevar = "cell", direction = "wide")
m = merge(merge(w, w2), g2)
cols = c("n50","n500","n5000","stress")
cat("| kernel | alg |", paste0("dSE ", cols, collapse=" | "), "| lambda stress | gnorm stress | conv=F | steps to 1e-6 (max) | Newton step s / fit s (stress) |\n|", strrep("---|", 9), "\n")
for (i in order(m$kernel, m$alg)) {
  k = m$kernel[i]; a = m$alg[i]; sub = r[r$kernel == k & r$alg == a, ]
  nf = sum(!sub$conv, na.rm = TRUE); ne = sum(!(is.na(sub$err) | sub$err == ""))
  st = sub[sub$stress, ]
  cat("|", k, "|", a, "|", paste(sapply(cols, function(cc) { v = m[i, paste0("max_d_se.", cc)]; if (is.null(v) || is.na(v)) "-" else formatC(v, format="e", digits=1) }), collapse=" | "),
      "|", formatC(m[i, "lambda.stress"], format="e", digits=1), "|", formatC(m[i, "gnorm.stress"], format="e", digits=1), "|", paste0(nf, if (ne) paste0(" (+", ne, " err)") else ""), "|",
      suppressWarnings(max(sub$steps6, na.rm = TRUE)), "|", sprintf("%.3f / %.3f", median(st$hess_sec, na.rm=TRUE), median(st$sec, na.rm=TRUE)), "|\n")
}
cat("\nerrors:\n"); print(unique(r[!(is.na(r$err) | r$err == ""), c("kernel","cell","alg","err")]))
cat("\nnot converged rows:\n"); print(r[!is.na(r$conv) & !r$conv, c("kernel","cell","seed","alg","lambda","max_d_se")])
