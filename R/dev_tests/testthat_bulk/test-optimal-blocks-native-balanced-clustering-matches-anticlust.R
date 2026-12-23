library(testthat)

# DesignFixedOptimalBlocks(method = "K-way") forms its blocks with
# optimal_blocks_balanced_clustering_cpp(), a native port (R/EDI/src/edi_balanced_clustering.h) of
# anticlust::balanced_clustering(x, K) (method = "centroid"), which EDI used to call and no longer depends on.
# The port must return the same labels, not just an equally good partition, so existing designs keep their
# blocks and randomizations. That includes inputs where several units are equidistant (discrete covariates,
# duplicated rows, constant columns): anticlust's tie-breaks come from the kd-tree search of RANN::nn2(), which
# the header ports from ANN as well.
#
# Checks: (1) the frozen fixture fixtures/balanced_clustering_golden.csv.gz (anticlust's labels on 2,500 seeded
# inputs from fixtures/balanced_clustering_golden_inputs.R; anticlust version in its first line) matches exactly;
# (2) when anticlust is installed, a live comparison on fresh seeds; (3) the design itself (also when n is not a
# multiple of B) gives the same blocks and draws as it did through anticlust.
#
# The native function is the package's own export when the installed EDI has it; otherwise the header is compiled
# here with Rcpp::sourceCpp (same code), and the test skips if neither is possible.

src_dir <- normalizePath(file.path(testthat::test_path(), "..", "..", "EDI", "src"), mustWork = FALSE)
bc_header <- file.path(src_dir, "edi_balanced_clustering.h")

native_balanced_clustering <- local({
	cache <- NULL
	function() {
		if (!is.null(cache)) return(cache)
		fn <- tryCatch(get("optimal_blocks_balanced_clustering_cpp", envir = asNamespace("EDI")), error = function(e) NULL)
		ok <- !is.null(fn) && isTRUE(tryCatch(identical(fn(matrix(c(0, 1), 2L, 1L), 2L), 1:2), error = function(e) FALSE))
		if (!ok) {
			skip_if_not(file.exists(bc_header), "native balanced clustering not in the installed EDI and its header is not next to the test tree")
			skip_if_not_installed("Rcpp")
			code <- paste0('#include <Rcpp.h>\n#include "', bc_header, '"\n', '
// [[Rcpp::export]]
Rcpp::IntegerVector bc_native(const Rcpp::NumericMatrix& X, const int K) {
	const std::vector<int> l = edi_balanced_clustering::balanced_clustering(X.begin(), X.nrow(), X.ncol(), K);
	return Rcpp::IntegerVector(l.begin(), l.end());
}')
			env <- new.env()
			Rcpp::sourceCpp(code = code, env = env, cacheDir = file.path(tempdir(), "edi_bc_cache"))
			fn <- env$bc_native
		}
		cache <<- fn
		fn
	}
})

fixture_dir <- testthat::test_path("fixtures")
source(file.path(fixture_dir, "balanced_clustering_golden_inputs.R"), local = TRUE)

test_that("native balanced clustering reproduces the frozen anticlust labels on 2,500 seeded inputs", {
	f <- native_balanced_clustering()
	path <- file.path(fixture_dir, "balanced_clustering_golden.csv.gz")
	skip_if_not(file.exists(path), "golden fixture missing")
	expect_match(readLines(path, n = 1L), "^# anticlust [0-9.]+")
	gf <- utils::read.csv(path, comment.char = "#", stringsAsFactors = FALSE)
	expect_identical(nrow(gf), 2500L)
	expect_true(all(balanced_clustering_golden_types %in% gf$type))
	mismatched <- integer(0)
	for (i in seq_len(nrow(gf))) {
		case <- balanced_clustering_golden_case(gf$seed[i])
		expect_identical(c(case$n, case$p, case$K), c(gf$n[i], gf$p[i], gf$K[i]))
		if (!identical(f(case$X, case$K), balanced_clustering_golden_decode(gf$labels[i])))
			mismatched <- c(mismatched, gf$seed[i])
	}
	expect_identical(mismatched, integer(0))
})

test_that("native balanced clustering is identical to anticlust::balanced_clustering live (fresh seeds)", {
	skip_if_not_installed("anticlust")
	f <- native_balanced_clustering()
	mismatched <- integer(0)
	for (seed in 990000L + seq_len(400L)) {
		case <- balanced_clustering_golden_case(seed)
		ref <- as.integer(anticlust::balanced_clustering(case$X, K = case$K))
		if (!identical(f(case$X, case$K), ref)) mismatched <- c(mismatched, seed)
	}
	expect_identical(mismatched, integer(0))
})

test_that("native balanced clustering returns equal-size groups labelled by first appearance", {
	f <- native_balanced_clustering()
	X <- cbind(c(0, 0.1, 10, 10.1, 20, 20.1), 0)
	expect_identical(f(X, 3L), c(1L, 1L, 2L, 2L, 3L, 3L))
	expect_identical(f(X, 1L), rep(1L, 6L))
	expect_identical(f(X, 6L), 1:6)
	lab <- f(matrix(rep(c(1, 2), each = 12), 24L, 2L), 4L)
	expect_identical(as.integer(table(lab)), rep(6L, 4L))
	expect_identical(unique(lab), seq_len(4L))
})

test_that("the package entry point rejects inputs anticlust would not accept", {
	fn <- tryCatch(get("optimal_blocks_balanced_clustering_cpp", envir = asNamespace("EDI")), error = function(e) NULL)
	skip_if(is.null(fn) || !isTRUE(tryCatch(identical(fn(matrix(c(0, 1), 2L, 1L), 2L), 1:2), error = function(e) FALSE)),
		"installed EDI lacks the native balanced clustering")
	expect_error(fn(matrix(1:5 + 0, 5L, 1L), 2L), "multiple of K")
	expect_error(fn(matrix(c(1, NA, 3, 4), 4L, 1L), 2L), "finite")
})

test_that("DesignFixedOptimalBlocks K-way gives the same blocks and draws as through anticlust, also when B does not divide n", {
	skip_if_not_installed("anticlust")
	fn <- tryCatch(get("optimal_blocks_balanced_clustering_cpp", envir = asNamespace("EDI")), error = function(e) NULL)
	skip_if(is.null(fn) || !isTRUE(tryCatch(identical(fn(matrix(c(0, 1), 2L, 1L), 2L), 1:2), error = function(e) FALSE)),
		"installed EDI lacks the native balanced clustering")
	run <- function(n, B, X, seed) {
		des <- DesignFixedOptimalBlocks$new(n = n, B = B, response_type = "continuous", seed = seed)
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
		list(ids = des$get_block_ids(), w = des$get_w(), W = des$draw_ws_according_to_design(r = 10))
	}
	cases <- list(
		list(n = 40L, B = 5L, seed = 11L, X = local({ set.seed(1); data.frame(a = rnorm(40), b = rnorm(40)) })),
		list(n = 43L, B = 6L, seed = 12L, X = local({ set.seed(2); data.frame(a = rnorm(43), b = rbinom(43, 1, 0.5)) })),
		list(n = 30L, B = 4L, seed = 13L, X = local({ set.seed(3); data.frame(a = sample(0:2, 30, TRUE), b = sample(0:1, 30, TRUE)) })),
		list(n = 57L, B = 7L, seed = 14L, X = local({ set.seed(4); data.frame(a = rnorm(57), f = factor(sample(letters[1:3], 57, TRUE))) }))
	)
	for (cs in cases) {
		native <- run(cs$n, cs$B, cs$X, cs$seed)
		via_anticlust <- with_mocked_bindings(
			optimal_blocks_balanced_clustering_cpp = function(X, K) as.integer(anticlust::balanced_clustering(X, K = K)),
			.package = "EDI",
			code = run(cs$n, cs$B, cs$X, cs$seed)
		)
		expect_identical(native, via_anticlust, info = paste("n =", cs$n, "B =", cs$B))
	}
})
