# Regenerates balanced_clustering_golden.csv.gz: anticlust::balanced_clustering()
# labels on the seeded inputs of balanced_clustering_golden_inputs.R. Run from
# R/package_tests/testthat_bulk/fixtures with anticlust installed:
#   Rscript make_balanced_clustering_golden.R
# The native port (EDI's optimal_blocks_balanced_clustering_cpp) must match these
# labels exactly; regenerate only when deliberately re-pinning to a new anticlust.
source("balanced_clustering_golden_inputs.R")
stopifnot(requireNamespace("anticlust", quietly = TRUE))
n_cases = 2500L
seeds = 20261214L + seq_len(n_cases)
rows = lapply(seeds, function(seed) {
	case = balanced_clustering_golden_case(seed)
	labels = as.integer(anticlust::balanced_clustering(case$X, K = case$K))
	data.frame(seed = seed, type = case$type, n = case$n, p = case$p, K = case$K,
		standardized = case$standardized, labels = balanced_clustering_golden_encode(labels))
})
out = do.call(rbind, rows)
con = gzfile("balanced_clustering_golden.csv.gz", "w")
writeLines(sprintf("# anticlust %s, RANN %s, R %s", packageVersion("anticlust"), packageVersion("RANN"), getRversion()), con)
write.csv(out, con, row.names = FALSE)
close(con)
cat("wrote", nrow(out), "cases\n")
