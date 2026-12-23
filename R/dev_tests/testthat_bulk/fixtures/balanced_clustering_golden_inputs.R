# Seeded inputs for the balanced-clustering golden test
# (test-optimal-blocks-native-balanced-clustering-matches-anticlust.R) and its
# fixture generator (make_balanced_clustering_golden.R). Case i is fully
# determined by its seed, so the fixture stores only the seed and the labels.

balanced_clustering_golden_types = c("cont", "disc", "bin", "dup", "const", "allconst", "raw", "int", "sym")

balanced_clustering_golden_case = function(seed) {
	old_kind = RNGkind()
	had_seed = exists(".Random.seed", envir = globalenv(), inherits = FALSE)
	if (had_seed) old_seed = get(".Random.seed", envir = globalenv())
	on.exit({
		RNGkind(old_kind[1], old_kind[2], old_kind[3])
		if (had_seed) assign(".Random.seed", old_seed, envir = globalenv())
		else rm(".Random.seed", envir = globalenv())
	})
	set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
	type = sample(balanced_clustering_golden_types, 1L)
	K = sample(2:20, 1L)
	if (type == "sym") {
		# n == p and symmetric with a constant diagonal: anticlust reads such a
		# matrix as a distance matrix
		s = sample(1:max(1L, 30L %/% K), 1L)
		n = K * s
		p = n
	} else {
		s = sample(seq_len(max(1L, 300L %/% K)), 1L)
		n = max(K * s, K * ceiling(4 / K))
		p = sample(1:10, 1L)
	}
	X = switch(type,
		cont = matrix(rnorm(n * p), n, p),
		disc = matrix(sample(0:2, n * p, replace = TRUE), n, p),
		bin = matrix(rbinom(n * p, 1L, 0.5), n, p),
		dup = {
			base = matrix(rnorm(max(1L, n %/% 3L) * p), ncol = p)
			base[sample(nrow(base), n, replace = TRUE), , drop = FALSE]
		},
		const = {
			Z = matrix(rnorm(n * p), n, p)
			Z[, sample(p, max(1L, p %/% 2L))] = 3
			Z
		},
		allconst = matrix(5, n, p),
		raw = cbind(matrix(rnorm(n * p, 100, 50), n, p))[, seq_len(p), drop = FALSE] * c(1, 1000)[1L + (seq_len(n) %% 2L == 0L)],
		int = matrix(sample(-50:50, n * p, replace = TRUE), n, p),
		sym = {
			A = matrix(sample(0:3, n * n, replace = TRUE), n)
			A = A + t(A)
			diag(A) = sample(0:2, 1L)
			A
		}
	)
	standardized = type != "sym" && runif(1L) < 0.5
	if (standardized) {
		X = scale(X)
		X[!is.finite(X)] = 0
		attributes(X) = list(dim = dim(X))
	}
	storage.mode(X) = "double"
	list(X = X, K = as.integer(K), n = as.integer(n), p = as.integer(p), type = type, standardized = standardized)
}

# Labels 1..20 as one character each, so a case's labels fit in one CSV cell.
balanced_clustering_golden_alphabet = c(as.character(1:9), LETTERS[1:11])
balanced_clustering_golden_encode = function(labels) paste(balanced_clustering_golden_alphabet[labels], collapse = "")
balanced_clustering_golden_decode = function(code) match(strsplit(code, "", fixed = TRUE)[[1L]], balanced_clustering_golden_alphabet)
