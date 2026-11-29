# Canonical literal implementation of the BlockingStructure component. This is
# deliberately not an R6 generator: concrete designs receive these entries only
# through define_design_class(components = "BlockingStructure").
DESIGN_BLOCKING_STRUCTURE_PUBLIC = list(
		# @description Checks whether this design currently has blocking structure.
		#
		# @return \code{TRUE} if the design supports blocking or manual block IDs
		#   have been recorded, \code{FALSE} otherwise.
		is_blocking_design = function(){
			isTRUE(private$blocking_capable) || !is.null(private$m)
		},
		# @description Inject a precomputed matrix of assignment vectors for CMH SE estimation.
		# @param w_mat Integer matrix (n x se_est_num_vectors).
		inject_cmh_se_w_mat = function(w_mat){
			private$cmh_se_w_mat = w_mat
			invisible(self)
		},
		# @description Retrieve the precomputed CMH SE w_mat, or NULL if not set.
		get_cmh_se_w_mat = function() private$cmh_se_w_mat,
		# @description Check whether the current blocking structure is complete.
		#
		# @return \code{TRUE} if blocking is defined and all block IDs are positive.
		is_complete_blocking_design = function(){
			if (!self$is_blocking_design()) {
				return(FALSE)
			}
			block_ids = self$get_block_ids()
			length(block_ids) > 0L && all(is.finite(block_ids)) && all(block_ids > 0L)
		},
		# @description Record externally-supplied matched-pair or block identifiers.
		#
		# This is primarily for post-hoc analysis of completed experiments whose
		# block IDs were defined outside the built-in design classes.
		#
		# @param m A positive-integer vector of block IDs with one entry per subject.
		#
		# @return Invisibly returns \code{self}.
		add_all_subject_matched_pair_ids = function(m){
			if (should_run_asserts()) {
				assertIntegerish(m, lower = 1, any.missing = FALSE, len = private$t)
			}
			# A design whose draws stratify on its own covariates (DesignFixedBlockedCluster)
			# refuses ids that disagree with those strata (v1.0.7-TODO-101).
			if (private$has_private_method("assert_block_ids_match_randomization_strata")) {
				private$assert_block_ids_match_randomization_strata(m, "add_all_subject_matched_pair_ids")
			}
			private$m = as.integer(m)
			invisible(self)
		},
		# @description Set the strata (block identifiers) for this design.
		#
		# Can only be called when \code{private$m} is still \code{NULL} (i.e. before strata
		# have been derived or assigned). The design must advertise blocking support.
		#
		# @param m A non-negative-integer vector of block IDs, one entry per subject already
		#   recorded. Zero is reserved as a reservoir flag used by sequential KK designs.
		#
		# @return Invisibly returns \code{self} for method chaining.
		set_m = function(m){
			if (should_run_asserts()) {
				if (!isTRUE(private$blocking_capable)){
					stop("set_m() can only be used with a blocking-capable design.")
				}
				if (!is.null(private$m)){
					stop("set_m() can only be called when the strata have not yet been set (private$m is not NULL).")
				}
				assertIntegerish(m, lower = 0, any.missing = FALSE, min.len = 1)
			}
			# A design whose draws stratify on its own covariates (DesignFixedBlockedCluster)
			# refuses ids that disagree with those strata (v1.0.7-TODO-101).
			if (private$has_private_method("assert_block_ids_match_randomization_strata")) {
				private$assert_block_ids_match_randomization_strata(m, "set_m")
			}
			private$m = as.integer(m)
			invisible(self)
		},
		# @description If the design is a block design, get block identifiers (otherwise halts)
		#
		# @return An integer vector of block identifiers.
		get_block_ids = function(){
			if (!is.null(private$m) && length(private$m) == length(private$y)) {
				return(private$m)
			}
			# A sequential design pre-allocates y to the full n but holds match ids only for the
			# t subjects enrolled so far, so mid-trial the ids are sized to t, not n
			# (v1.0.6-TODO-11: get_block_ids() errored "improperly sized" until the trial was full).
			if (!is.null(private$m) && !is.null(private$t) && length(private$m) == private$t) {
				return(private$m)
			}
			block_ids = private$m
			Xraw = private$Xraw
			if (is.null(block_ids) && private$has_private_method("get_or_compute_block_ids")) {
				block_ids = private$get_or_compute_block_ids()
			}
			if (is.null(block_ids) &&
					isTRUE(private$blocking_capable) &&
					nrow(Xraw) == length(private$y)) {
				strata_keys = private$get_strata_keys()
				if (length(strata_keys) == length(private$y)) {
					block_ids = match(strata_keys, unique(strata_keys))
				}
			}
			if (is.null(block_ids)) {
				stop("Block identifiers are undefined for this design.")
			}
			block_ids = as.integer(block_ids)
			if (length(block_ids) != length(private$y)) {
				stop("Block identifiers are improperly sized for this design.")
			}
			private$m = block_ids
			block_ids
		},
		# @description Summarize the covariates within blocks.
		#
		# @param block_ids A vector of block identifiers to summarize. If NULL, defaults to all blocks.
		#
		# @return A list of data.tables, one for each block.
		summarize_blocks = function(block_ids = NULL) {
			if (should_run_asserts()) {
				private$assert_blocking_design()
			}
			all_block_ids = self$get_block_ids()
			if (is.null(block_ids)) {
				block_ids = sort(unique(all_block_ids))
			}
			Xraw = self$get_X_raw()
			res = list()
			for (bid in block_ids) {
				idx = which(all_block_ids == bid)
				if (length(idx) == 0) {
					warning(paste("Block ID", bid, "not found in the design."))
					next
				}
				X_block = Xraw[idx, ]
				col_summaries = list()
				for (col_name in names(X_block)) {
					col_data = X_block[[col_name]]
					if (is.numeric(col_data)) {
						col_summaries[[col_name]] = data.table::data.table(
							variable = col_name,
							level = NA_character_,
							mean_or_pct = mean(col_data, na.rm = TRUE),
							sd = stats::sd(col_data, na.rm = TRUE)
						)
					} else {
						counts = table(col_data, useNA = "no")
						pcts = prop.table(counts) * 100
						if (length(pcts) == 0) {
							col_summaries[[col_name]] = data.table::data.table(
								variable = col_name,
								level = "N/A",
								mean_or_pct = NA_real_,
								sd = NA_real_
							)
						} else {
							col_summaries[[col_name]] = data.table::data.table(
								variable = col_name,
								level = names(pcts),
								mean_or_pct = as.numeric(pcts),
								sd = NA_real_
							)
						}
					}
				}
				res[[as.character(bid)]] = data.table::rbindlist(col_summaries)
			}
			res
		}
	)

# Numeric strata columns that are integer-valued with at most this many distinct
# values are treated as categorical (one stratum per value) rather than binned.
BLOCKING_MAX_INTEGER_LEVELS_AS_CATEGORICAL = 10L

DESIGN_BLOCKING_STRUCTURE_PRIVATE = list(
		# @description Checks whether all blocks have the same number of subjects.
		#
		# @return `TRUE` invisibly if the block sizes are equal.
		assert_equal_block_sizes = function(){
			private$assert_blocking_design()
			block_ids = self$get_block_ids()
			block_sizes = as.integer(table(block_ids))
			if (should_run_asserts()) {
				if (length(block_sizes) > 1L && any(block_sizes != block_sizes[1L])) {
					stop("All blocks must have the same number of subjects.")
				}
			}
			invisible(TRUE)
		},
		# @description Checks whether this design is a blocking design.
		assert_blocking_design = function(){
			if (should_run_asserts()) {
				if (!self$is_blocking_design()){
					stop("This design requires a blocking design.")
				}
			}
		},
		assert_min_block_size = function(n, B) {
			if (should_run_asserts() && floor(n / B) < 2L) {
				stop(
					"Cannot use B = ", B, " with n = ", n, ": ",
					"floor(n / B) = ", floor(n / B), " < 2. Minimum block size is 2."
				)
			}
			invisible(NULL)
		},
		m = NULL,
		strata_cols = NULL,
		preferred_num_bins_for_continuous_covariate = NULL,
		B_target = NULL,
		exact_num_blocks = FALSE,
		# FALSE unless the class's constructor takes equal_block_sizes and the user asks for it
		# (DesignFixedBlocking defaults it to TRUE). Classes without the argument, notably
		# DesignFixedBlockedCluster, whose randomization unit is the cluster, accept unequal
		# strata (v1.0.6-TODO-36: the old TRUE default rejected real cluster trials and told
		# the user to set an argument the class does not have).
		equal_block_sizes = FALSE,
		blocking_capable = FALSE,
		cmh_se_w_mat = NULL,
		get_strata_keys = function(){
			n = private$t
			if (n == 0) return(character(0))
			strata_cols = if (is.null(private$strata_cols)) names(private$Xraw) else private$strata_cols
			target = if (!is.null(private$B_target)) {
				if (is.na(private$B_target)) floor(sqrt(n)) else as.integer(private$B_target)
			} else {
				NULL
			}
			# TODO-105: integer-valued numeric columns with few distinct values (e.g. a
			# site code 1..4) are categorical labels, not continuous covariates.
			is_few_level_integer = function(vec) {
				if (!is.numeric(vec)) return(FALSE)
				v = vec[is.finite(vec)]
				if (length(v) == 0L || any(v != round(v))) return(FALSE)
				length(unique(v)) <= BLOCKING_MAX_INTEGER_LEVELS_AS_CATEGORICAL
			}
			col_to_str = function(col, num_bins = private$preferred_num_bins_for_continuous_covariate, categorical_ok = TRUE) {
				vec = private$Xraw[[col]]
				if (is.numeric(vec) && !(categorical_ok && is_few_level_integer(vec))) {
					probs = seq(0, 1, length.out = num_bins + 1)
					breaks = unique(stats::quantile(vec, probs = probs, na.rm = TRUE))
					s = if (length(breaks) > 1) as.character(cut(vec, breaks = breaks, include.lowest = TRUE)) else as.character(vec)
				} else {
					s = as.character(vec)
				}
				s[is.na(s)] = "NA"
				s
			}
			append_key = function(keys, col_str) {
				if (all(nchar(keys) == 0L)) col_str else paste(keys, col_str, sep = "|")
			}
			has_equal_block_sizes = function(keys) {
				block_counts = as.integer(table(keys))
				length(block_counts) <= 1L || all(block_counts == block_counts[1L])
			}
			choose_column_keys = function(keys, col) {
				vec = private$Xraw[[col]]
				# few-level integer column: categorical if that fits the target,
				# otherwise fall back to quantile binning (target-driven if exact)
				if (is_few_level_integer(vec)) {
					cat_keys = append_key(keys, col_to_str(col))
					if (is.null(target) || length(unique(cat_keys)) <= target) return(cat_keys)
				}
				if (!isTRUE(private$exact_num_blocks) || is.null(target) || !is.numeric(vec)) {
					return(append_key(keys, col_to_str(col, categorical_ok = FALSE)))
				}
				max_bins = max(1L, min(n, target))
				candidate_bins = unique(c(
					as.integer(private$preferred_num_bins_for_continuous_covariate),
					seq_len(max_bins)
				))
				best_keys = keys
				best_num_blocks = length(unique(keys))
				for (num_bins in candidate_bins) {
					candidate_keys = append_key(keys, col_to_str(col, num_bins = num_bins, categorical_ok = FALSE))
					num_blocks = length(unique(candidate_keys))
					if (num_blocks > target) next
					if (isTRUE(private$equal_block_sizes) && !has_equal_block_sizes(candidate_keys)) next
					if (num_blocks > best_num_blocks) {
						best_keys = candidate_keys
						best_num_blocks = num_blocks
					}
					if (num_blocks == target) break
				}
				best_keys
			}
			keys = rep("", n)
			if (!is.null(target)) {
				for (col in strata_cols) {
					new_keys = choose_column_keys(keys, col)
					if (length(unique(new_keys)) <= target) {
						keys = new_keys
					}
				}
			} else {
				for (col in strata_cols) {
					keys = append_key(keys, col_to_str(col))
				}
			}
			num_blocks = length(unique(keys))
			if (isTRUE(private$equal_block_sizes)) {
				block_counts = as.integer(table(keys))
				if (length(block_counts) > 1L && any(block_counts != block_counts[1L])) {
					# Name only the arguments this class's constructor takes (v1.0.6-TODO-36).
					ctor_args = names(formals(self$initialize))
					# The advice depends on whether B_target was given and on whether any stratum is
					# binned (continuous): B_target cannot equalise the categories of a categorical
					# stratum (factorial F6: B_target = 2 with blocks of 100 and 98).
					all_categorical = all(vapply(strata_cols, function(col) {
						vec = private$Xraw[[col]]
						!is.numeric(vec) || is_few_level_integer(vec)
					}, logical(1)))
					advice = if (all(c("equal_block_sizes", "B_target") %in% ctor_args)) {
						how = if (all_categorical) {
							"adjust the strata_cols so that every block has the same size"
						} else if (is.null(private$B_target)) {
							"adjust the strata_cols / covariate binning (or pass an explicit B_target) so that every block has the same size"
						} else {
							"adjust the strata_cols / covariate binning or B_target so that every block has the same size"
						}
						lead = if (is.null(private$B_target)) {
							"Because strata_cols was named without B_target, all of it is used and the block sizes are determined by the data."
						} else if (all_categorical) {
							paste0("B_target = ", private$B_target, " was given, but the strata are categorical, so their ",
								"categories fix the block sizes and B_target cannot make them equal.")
						} else {
							paste0("With B_target = ", private$B_target, " the chosen blocks still have unequal sizes.")
						}
						paste0(lead, " Set equal_block_sizes = FALSE to allow unequal blocks, or ", how, ".")
					} else {
						"Adjust the blocking covariates or their binning so that every block has the same size."
					}
					stop("This design requires equal block sizes but the strata produced unequal block sizes (",
						paste(sort(unique(block_counts)), collapse = ", "),
						") for n = ", n, " (", length(block_counts), " blocks from strata_cols = ",
						paste(strata_cols, collapse = ", "), "). ", advice)
				}
			}
			if (isTRUE(private$exact_num_blocks)) {
				if (is.null(private$B_target)) {
					stop("exact_num_blocks requires B_target.")
				}
				target = if (is.na(private$B_target)) floor(sqrt(n)) else as.integer(private$B_target)
				if (num_blocks != target) {
					stop("exact_num_blocks = TRUE but the greedy blocking key construction produced ", num_blocks,
						" blocks instead of the requested ", target, ".")
				}
			}
			keys
		}
	)

#' @R6method DesignFixedBlocking$get_block_ids
#' @description Return the block identifier of every subject, one integer per subject, in
#'   subject order. Blocks are the strata the design randomizes within; for a matching
#'   design they are the matched pairs. Block-aware inference classes read this vector, and
#'   you can use it yourself to group subjects, for example to tabulate block sizes or to
#'   cluster standard errors.
#'
#'   The ids come from, in order: ids already stored (by the design's own blocking step,
#'   by \code{set_m()}, or by \code{add_all_subject_matched_pair_ids()}); the design's own
#'   block computation, if it has one; otherwise a blocking-capable design numbers the
#'   distinct strata formed from its covariates in order of first appearance. The result is
#'   stored, so later calls return the same ids. In a sequential design the vector covers
#'   only the subjects enrolled so far, so it can be shorter than the planned sample size
#'   mid-trial. Errors if the design has no block identifiers, or if they do not have one
#'   entry per subject.
#' @return An integer vector of block identifiers.
NULL

#' @R6method DesignFixedBlocking$is_complete_blocking_design
#' @description Check whether the design has a usable blocking structure: it is a blocking
#'   design (see \code{is_blocking_design()}) and every subject has a finite, positive
#'   block id. Returns \code{FALSE}, rather than an error, when the design is not a
#'   blocking design. Unlike \code{get_block_ids()}, a block id of zero (the reservoir
#'   flag used by sequential designs for subjects not yet placed in a block) makes this
#'   \code{FALSE}.
#' @return A single logical: \code{TRUE} if blocking is defined and all block ids are
#'   positive, \code{FALSE} otherwise.
NULL

#' @R6method DesignFixedBlocking$add_all_subject_matched_pair_ids
#' @description Record block or matched-pair identifiers that were defined outside the
#'   design, one per subject. This is meant for analysing a completed experiment whose
#'   blocks or pairs were formed by other software; afterwards \code{get_block_ids()}
#'   returns these ids and block-aware inference uses them. Replaces any ids already
#'   stored. A design that randomizes within its own covariate strata (for example
#'   \code{DesignFixedBlockedCluster}) refuses ids that disagree with those strata.
#' @param m A vector of positive integers (no missing values) with one block id per
#'   subject, in subject order.
#' @return Invisibly returns \code{self}, for method chaining.
NULL

#' @R6method DesignFixedBlocking$summarize_blocks
#' @description Summarize the subjects' covariates within each block. For a numeric
#'   covariate the table gives its mean and standard deviation (missing values ignored);
#'   for a categorical covariate it gives one row per level with the percentage of the
#'   block's subjects in that level (\code{sd} is \code{NA}). Errors if the design is not a
#'   blocking design. A requested block id that no subject has is skipped with a warning.
#' @param block_ids A vector of block ids to summarize. If \code{NULL} (the default), every
#'   block is summarized, in increasing order of id.
#' @return A named list with one \code{data.table} per block, named by block id, with
#'   columns \code{variable}, \code{level} (\code{NA} for numeric covariates),
#'   \code{mean_or_pct} (the mean, or the percentage in that level) and \code{sd}.
NULL
