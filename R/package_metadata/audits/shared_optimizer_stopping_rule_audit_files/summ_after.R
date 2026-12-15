# DECISION-v1.1.0-TODO-325: before (all_results.csv) / after (after/res_*.csv) table, worst dSE per kernel, cell and algorithm.
D = "R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files"
b = read.csv(file.path(D, "all_results.csv"), stringsAsFactors = FALSE)
fs = list.files(file.path(D, "after"), "^res_.*csv$", full.names = TRUE)
a = do.call(rbind, lapply(fs, function(f) { x = read.csv(f, stringsAsFactors = FALSE); x[, intersect(names(b), names(x))] }))
cell = function(r) ifelse(r$stress, "stress", paste0("n", r$n))
b$cell = cell(b); a$cell = cell(a)
w = function(r) { r = r[is.na(r$err) | r$err == "", ]; aggregate(max_d_se ~ kernel + alg + cell, r, max, na.action = na.pass) }
f = function(x) ifelse(is.na(x), "-", formatC(x, format = "e", digits = 1))
B = w(b); A = w(a)
m = merge(B, A, by = c("kernel", "alg", "cell"), suffixes = c(".before", ".after"))
cnt = function(r) aggregate(cbind(nonconv = !r$conv, fits = 1, sec = r$sec) ~ kernel + alg, r, sum, na.action = na.pass)
cb = cnt(b); ca = cnt(a)
cat("| kernel | alg | n=50 before/after | n=500 | n=5000 | stress | max dSE after (all cells) | non-converged before/after | total fit s before/after |\n|---|---|---|---|---|---|---|---|---|\n")
for (k in unique(m$kernel)) for (al in unique(m$alg[m$kernel == k])) {
  s = m[m$kernel == k & m$alg == al, ]
  g = function(cc) { z = s[s$cell == cc, ]; if (!nrow(z)) "-" else paste0(f(z$max_d_se.before), " / ", f(z$max_d_se.after)) }
  x = cb[cb$kernel == k & cb$alg == al, ]; y = ca[ca$kernel == k & ca$alg == al, ]
  cat("|", k, "|", al, "|", g("n50"), "|", g("n500"), "|", g("n5000"), "|", g("stress"), "|", f(suppressWarnings(max(s$max_d_se.after, na.rm = TRUE))), "|",
      paste0(x$nonconv, " / ", y$nonconv), "|", sprintf("%.1f / %.1f", x$sec, y$sec), "|\n")
}
cat("\nnon-converged after:\n"); print(a[!is.na(a$conv) & !a$conv, c("kernel", "cell", "seed", "alg", "gnorm", "lambda", "max_d_se")])
