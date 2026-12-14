# Refs: v1.0.7-TODO-229
#' Kapelner and Krieger's (2021) Outcome-Weighted Sequential Matching-on-the-Fly Design
#'
#' A \code{\link[EDI:DesignSeqOneByOneKK14]{DesignSeqOneByOneKK14}} extension that
#' replaces KK14's unweighted Mahalanobis matching distance with a
#' \strong{response-weighted} squared distance: at each assignment, a per-covariate
#' weight vector is re-estimated from the responses observed so far (weighting each
#' covariate by the estimated strength of its association with the response, e.g. an
#' absolute standardized regression coefficient), and the new subject is matched to its
#' nearest reservoir subject under that weighted distance rather than the raw
#' (unweighted) Mahalanobis distance KK14 uses. Weighting the match by outcome
#' association means matching effort is spent preferentially on \emph{prognostic}
#' covariates (those that actually explain outcome variance) rather than equally on
#' every covariate, which is intended to improve estimator efficiency beyond what
#' outcome-agnostic matching achieves. The \code{morrison} argument is reserved for
#' Morrison's (2025) alternative calibration of the matching-acceptance threshold; it is
#' not implemented yet, and \code{morrison = TRUE} gives a warning and changes nothing.
#'
#' @details
#' \strong{Weight estimation.} \code{compute_weights()} dispatches on
#' \code{response_type} to a corresponding \code{kk21_*_weights_cpp()} backend that fits
#' a per-covariate simple regression of the response on that covariate (given all
#' responses observed so far) and returns the absolute t-statistic (coefficient over its
#' standard error) as that covariate's weight: OLS for \code{"continuous"}, logistic for
#' \code{"incidence"}, negative-binomial (or, if \code{count_use_speedup = TRUE}, OLS on
#' \code{log(y + 1)}) for \code{"count"}, beta regression (or OLS on the logit scale if
#' \code{proportion_use_speedup = TRUE}) for \code{"proportion"}, Weibull/lognormal/
#' log-logistic AFT (or OLS on \code{log(y)} if
#' \code{survival_use_speedup_for_no_censoring = TRUE} and there is no censoring yet)
#' for \code{"survival"}, and proportional-odds (or OLS on the numeric-coerced level if
#' \code{ordinal_use_speedup = TRUE}) for \code{"ordinal"}. (The proportion speedup's logit
#' is infinite at a response of exactly 0 or 1, so when any response so far is 0 or 1,
#' every response is first compressed to \eqn{(y(n - 1) + 0.5) / n}, where \eqn{n} is the
#' number of responses in the regression. This is the standard transformation of
#' Smithson and Verkuilen (2006) for proportions that include the extremes (restated in
#' Cribari-Neto and Zeileis 2010, p. 3). It maps \eqn{[0, 1]} affinely onto
#' \eqn{[0.5/n, 1 - 0.5/n]}, so the order of the responses is kept and the logits lie
#' within \eqn{\pm\log(2n - 1)}, instead of a clamp to machine epsilon that turned a 0
#' or 1 into a \eqn{\pm 36} outlier dominating the OLS t-statistics. When every response
#' is strictly inside \eqn{(0, 1)} the plain logit is used.) Weights are normalized to
#' sum to 1 and cached per-iteration in \code{private$iteration_weights} (retrievable
#' via \code{get_iteration_weights()}); the \code{*_use_speedup} flags trade weight
#' accuracy for speed by substituting a fast continuous-regression proxy for the
#' response-type-appropriate GLM/AFT/ordinal fit on every single assignment call.
#'
#' \emph{How much weight accuracy do the speedups cost?} A weight-level simulation
#' (October 2026; eight standard-normal covariates with decaying true coefficients,
#' \eqn{n} from 15 to 250, count, proportion and ordinal responses) found the loss to be
#' negligible. Across all three response types the fast OLS-on-transform weights were as
#' close to the GLM's own large-sample target (its normalized weights at
#' \eqn{n = 20000}) as the GLM's finite-sample weights themselves were: the
#' total-variation distance between the normalized fast and GLM weight vectors was 0.02 to
#' 0.16, versus 0.1 to 0.43 for each method's own sampling noise, and the two large-sample
#' weight vectors differed by under 2\% of total weight mass. The two weight vectors
#' selected the same nearest reservoir match 75 to 98\% of the time, and the disagreements
#' were near-ties between two reservoir candidates. Running the full design end to end
#' (\eqn{n = 200}, 150 replications per setting, with \code{DesignSeqOneByOneKK14} as the
#' unweighted reference) confirmed this downstream: the share of the true linear
#' predictor's variance remaining inside matched pairs was indistinguishable between the
#' fast and GLM weights for count (0.192 vs 0.191), sparse count with about 70\% zeros
#' (0.187 vs 0.188), proportion (0.147 vs 0.148) and four-level ordinal (0.181 vs 0.183)
#' responses, with Monte Carlo standard errors near 0.004 and the same number of matched
#' pairs (about 90 of 200) under both. That within-pair imbalance is the design-side term
#' in the matched-pairs estimator's variance, so it is the channel through which the
#' weights affect power; power itself was not simulated, because a gap this small (under
#' 2\% of a term that is itself only part of the total variance) is far below what a
#' direct power simulation of feasible size could resolve. The approximation error is
#' therefore swamped by the estimation noise both methods share, which is why the
#' \code{*_use_speedup} flags default to \code{TRUE}.
#'
#' \strong{Weighted matching test.} The weighted squared distance from the new subject
#' to every reservoir subject is computed
#' (\code{compute_weighted_sqd_distances_cpp()}), and the match is accepted only if the
#' minimum weighted distance falls below the \code{private$compute_lambda()} quantile of
#' a \emph{bootstrapped} reference distribution of weighted pairwise distances among
#' subjects enrolled so far (\code{compute_bootstrapped_weighted_sqd_distances_cpp()},
#' \code{num_boot} resamples) — a nonparametric, simulation-based acceptance threshold,
#' in contrast to KK14's closed-form F-distribution threshold. As in KK14, an accepted
#' match receives the opposite treatment of its match; a rejected (or empty-reservoir)
#' draw is randomized and added to the reservoir.
#'
#' \strong{Fallback to KK14.} Before enough responses have accumulated to fit the
#' weight-estimation regressions reliably (fewer than \code{2 * (ncol(X) + 2)}
#' non-missing responses — two observations per regression parameter, at minimum
#' \code{ncol(X) + 2}), \code{assign_wt()} falls back to the inherited (unweighted) KK14
#' assignment rule entirely, via \code{super$assign_wt()}.
#'
#' \strong{Randomization draws.} The weights are fitted to the responses, so the pairs
#' depend on them. Randomization tests and intervals use \code{condition_on_ws_for_rand_tests}:
#' \itemize{
#'   \item \code{TRUE} (default): each draw keeps the realized pairs, flipping each pair's
#'     assignments with probability 1/2 and redrawing the reservoir, as in
#'     \code{\link[EDI:DesignSeqOneByOneKK14]{DesignSeqOneByOneKK14}}. The test of no effect is
#'     exact: with the responses fixed, the marginal weights and so the pairs do not depend on
#'     the assignment. (The pairs also depend on the matching cutoff, a quantile of
#'     \code{num_boot} bootstrapped distances drawn with the design's random numbers; those draws
#'     do not depend on the assignment either.) A test of a nonzero shift \code{delta}, and so a confidence interval, is
#'     approximate: the design matched on responses that include the treatment effect, so under
#'     that null the pairs depend on the assignment. In simulation (continuous response,
#'     \eqn{n = 40} and \eqn{100}, effects up to 4 SD of the response, \eqn{r = 199}, 400
#'     trials per setting) the default randomization intervals covered at 0.955-0.978 for a
#'     nominal 0.95.
#'   \item \code{FALSE}: exact. Every draw replays the whole sequential design from subject 1,
#'     showing each subject only the responses of earlier subjects, and those responses are the
#'     ones implied by the null being tested and by the draw's own assignments (the observed
#'     responses with \code{delta} removed, plus \code{delta} for treated subjects). Each draw
#'     then uses the pairs its replay formed. Draws are regenerated for every \code{delta}
#'     (draw \eqn{j} uses the same seed at every \code{delta}), so a confidence interval costs
#'     one full design replay per draw for each \code{delta} the interval search evaluates, and
#'     the closed-form interval shortcut of some inference classes is not used. Not available
#'     for a nonzero \code{delta} under interval or left censoring. A replay assumes each
#'     earlier subject's response was known when the next subject arrived. Each replay redraws
#'     the bootstrapped matching cutoff, so even at \code{delta = 0} most replays form pairs
#'     different from the observed ones; with the cutoff held fixed they reproduce the observed
#'     pairs exactly whatever their assignments.
#'     So the score randomization statistic (\code{edi_randomization(statistic = "score")})
#'     scores the observed pairs against the replayed assignments and is exact at
#'     \code{delta = 0}; its \code{delta != 0} p-value and interval are refused under
#'     \code{FALSE}.
#' }
#' Choosing between them:
#' \itemize{
#'   \item Coverage: both give valid intervals. In a pre-specified simulation (\eqn{n = 100},
#'     effects 3 and 10, 4,000 trials each) the exact intervals covered at 0.952 and 0.950
#'     (pooled 0.951, 95\% CI 0.946-0.956) and the conditional ones at 0.957 and 0.968. The
#'     conditional intervals are slightly conservative and were never below nominal in any
#'     setting studied.
#'   \item Cost: one randomization interval (\eqn{r = 199}) took about 11-20 s exact against
#'     about 0.5-1.3 s conditional.
#'   \item So \code{FALSE} buys a guarantee of exactness at about 20 times the run time.
#'     \code{TRUE} stays the default; use \code{FALSE} when exactness at every \code{delta}
#'     matters more than speed.
#' }
#'
#' @references Kapelner, A., and Krieger, A. M. (2014). "Matching on-the-fly: Sequential
#'   allocation with higher power and efficiency." \emph{Biometrics}, 70(2), 378-388,
#'   \doi{10.1111/biom.12148}, for the base matching-on-the-fly algorithm this class
#'   extends with outcome-weighted distances; Kapelner, A., and Krieger, A. M. (2023). "A matching procedure for sequential
#'   experiments that iteratively learns which covariates improve power."
#'   \emph{Biometrics}, 79(1), 216-229 (published online 2021), \doi{10.1111/biom.13561}. See also
#'   Morrison, T. (2025), "Reservoir Designs for Online Paired Experiments",
#'   arXiv:2505.17247, for the alternative threshold calibration the (not yet
#'   implemented) \code{morrison} argument is reserved for. Smithson, M., and Verkuilen, J.
#'   (2006). "A better lemon squeezer? Maximum-likelihood regression with beta-distributed
#'   dependent variables." \emph{Psychological Methods}, 11(1), 54-71,
#'   \doi{10.1037/1082-989X.11.1.54}, for the \eqn{(y(n - 1) + 0.5) / n} compression of 0/1
#'   responses in the proportion speedup; restated in Cribari-Neto, F., and Zeileis, A.
#'   (2010). "Beta regression in R." \emph{Journal of Statistical Software}, 34(2), 1-24,
#'   \doi{10.18637/jss.v034.i02}.
#' @examples
#' set.seed(1)
#' n = 30
#' seq_des = DesignSeqOneByOneKK21$new(n = n, response_type = 'continuous')
#' # Responses must arrive as subjects enroll: the weights are estimated from the
#' # responses seen so far, and weighted matching starts once the burn-in
#' # (t_0_pct = 35\% of n) is over and 2 * (p + 2) responses are in.
#' for (t in 1 : n) {
#'   x_t = data.frame(x1 = rnorm(1), x2 = rnorm(1))
#'   seq_des$add_one_subject_to_experiment_and_assign(x_t)
#'   seq_des$add_one_subject_response(t, 2 * x_t$x1 + rnorm(1))
#' }
#' seq_des$get_covariate_weights()           # x1 (prognostic) should dominate
#' length(seq_des$get_iteration_weights())   # one weight vector per weighted assignment
#' @export
DesignSeqOneByOneKK21 = R6::R6Class("DesignSeqOneByOneKK21",
	inherit = DesignSeqOneByOneKK14,
	# DesignSeqOneByOneKK14 is built via define_design_class(), which requires
	# lock_objects = FALSE; R6 resolves lock_objects from the leaf class actually
	# instantiated, not inherited from a parent generator, so this subclass must repeat
	# it explicitly or super$initialize() fails trying to set fields KK14 itself owns
	# ("cannot add bindings to a locked environment" -- confirmed empirically).
	lock_objects = FALSE,
	public = list(
		#'
		#' @description Initialize a matching-on-the-fly sequential experimental design which matches based on
		#' Kapelner and Krieger (2021).
		#'   There is no \code{prob_T} argument: allocation is always 1:1
		#'   (\code{prob_T = 0.5}) because each matched pair adds one treated and one control subject.
		#'
		#' @param  response_type 	The data type of response values which must be one of the following:
		#' 								"continuous",
		#' 								"incidence",
		#' 								"proportion",
		#' 								"count",
		#' 								"survival",
		#' 								"ordinal".
		#'                                                                 This package will enforce
		#' that all added responses via the \code{add_one_subject_response} method will be
		#' 								of the appropriate type.
		#' @param include_is_missing_as_a_new_feature     If missing data is present in a variable,
		#'   should we include another dummy variable for its
		#'                                                                 missingness in addition to
		#' imputing its value? If the feature is type factor, instead of creating
		#' 								a new column, we allow missingness to be its own level. The default is \code{TRUE}.
		#' @param  n  		The sample size (if fixed). Default is \code{NULL} for not fixed.
		#' @param verbose A flag indicating whether messages should be
		#'   displayed to the user. Default is \code{FALSE}.
		#' @param lambda   The quantile cutoff of the subject distance distribution for determining
		#'   matches. If unspecified, default is 10\%.
		#' @param t_0_pct  The percentage of total sample size n where matching begins. If unspecified,
		#'   default is 35\%.
		#'  With \code{n = NULL} there is no planned sample size, so \code{t_0_pct} is not used: matching begins once the
		#'   covariate model matrix exists (more than p + 2 subjects have arrived).
		#' @param morrison        Reserved for Morrison's (2025) alternative matching-threshold
		#'   calibration, which is not implemented yet: the value is recorded but no code path
		#'   reads it, and \code{morrison = TRUE} gives a warning and runs the standard
		#'   \code{lambda} / \code{t_0_pct} schedule. Default is \code{FALSE}.
		#' @param p                       Reserved for the Morrison calibration (the number of
		#'   covariate features); recorded but not used.
		#' @param num_boot the number of bootstrap samples taken to approximate the subject-distance
		#'   distribution. Default is 500.
		#' @param count_use_speedup               Should we speed up the estimation of the weights in
		#'   the response = count case via a continuous regression on log(y + 1)
		#'   instead of fitting EDI's native negative-binomial regression (log link, dispersion
		#'   estimated) for each covariate each time? This is at the expense of the weights being
		#'   less accurate. Default is \code{TRUE}.
		#'   See the \emph{How much weight accuracy do the speedups cost?} paragraph of the Details
		#'   section for simulation evidence that the accuracy lost is negligible.
		#' @param proportion_use_speedup  Should we speed up the estimation of the weights in the
		#'   response = proportion case via a continuous regression on log(y / (1 - y))
		#'                                                         instead of a beta regression each
		#' time? This is at the expense of the weights being less accurate. Default is \code{TRUE}.
		#'   If any response so far is exactly 0 or 1, all responses are first compressed to
		#'   \eqn{(y(n - 1) + 0.5) / n} (Smithson and Verkuilen 2006; see Details).
		#'   See the \emph{How much weight accuracy do the speedups cost?} paragraph of the Details
		#'   section for simulation evidence that the accuracy lost is negligible.
		#' @param survival_use_speedup_for_no_censoring   Should we speed up the estimation of the
		#'   weights in the response = survival case via a continuous regression on log(y)
		#'                                                         instead of a Weibull AFT regression
		#' each time, but only when there is no censoring in the data collected so far?
		#'                                                         This is at the expense of the
		#' weights being less accurate when censoring is present. Default is \code{TRUE}.
		#' @param ordinal_use_speedup     Should we speed up the estimation of the weights in the
		#'   response = ordinal case via a continuous regression on the ordinal levels coerced to
		#'   numeric
		#'                                                         instead of a proportional odds
		#' model each time? This is at the expense of the weights being less accurate. Default is
		#' \code{TRUE}.
		#'   See the \emph{How much weight accuracy do the speedups cost?} paragraph of the Details
		#'   section for simulation evidence that the accuracy lost is negligible.
		#' @param missingness_method How to handle missing values in covariates.
		#' @param design_formula A formula object.
		#' @param seed Integer seed for reproducibility.
		#' @param sequential_imputation How missing covariate values are imputed as subjects arrive
		#'   (with \code{missingness_method = "impute"}). \code{"incremental"} (default) imputes each new
		#'   arrival with the forests of the last full imputation and refits them once \code{t} has grown
		#'   by \code{imputation_refit_proportion}, using only subjects \code{1..t}: fast, but earlier
		#'   subjects keep their imputed values between refits. \code{"full"} re-imputes all \code{t}
		#'   rows at every arrival: exact but slow (about one random-forest imputation per arrival).
		#' @param imputation_refit_proportion With \code{"incremental"}, refit the imputation forests once
		#'   \code{t} has grown by this proportion since the last fit (default \code{0.25}). A number > 0.
		#' @param condition_on_ws_for_rand_tests Should randomization draws (used by
		#'   randomization tests and randomization confidence intervals) condition on the
		#'   realized reservoir/matched-pair structure, as in KK14? If \code{TRUE} (default),
		#'   each draw flips each matched pair and redraws the reservoir. That is exact for the
		#'   test of no effect, but approximate when testing a nonzero effect \code{delta} (and
		#'   so for confidence intervals): the weights, and so the pairs, were fitted to responses
		#'   that include the treatment effect, so they depend on the assignment. If
		#'   \code{FALSE}, each draw replays the entire sequential design on that draw's own
		#'   responses under the null being tested, so every test and interval is exact, at the
		#'   cost of one full design replay per draw and per \code{delta}. See the class
		#'   documentation.
		#' @param ... Extra arguments passed to the \code{DesignSeqOneByOneKK14} superclass.
		#'
		#' @return  A new `DesignSeqOneByOneKK21` object
		#'
		#' @examples
		#' \donttest{
		#' seq_des = DesignSeqOneByOneKK21$new(n = 6, response_type = "continuous")
		#' seq_des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
		#' }
		#'
		initialize = function(
			response_type,
			include_is_missing_as_a_new_feature = TRUE,
			n = NULL,

			verbose = FALSE,
			lambda = NULL,
			t_0_pct = NULL,
			morrison = FALSE,
			p = NULL,
			num_boot = NULL,
			count_use_speedup = TRUE,
			proportion_use_speedup = TRUE,
			survival_use_speedup_for_no_censoring = TRUE,
			ordinal_use_speedup = TRUE,
			missingness_method = "impute",
			design_formula = ~ .,
			seed = NULL,
			sequential_imputation = c("incremental", "full"),
			imputation_refit_proportion = 0.25,
			condition_on_ws_for_rand_tests = TRUE,
			...
		){
			super$initialize(response_type, include_is_missing_as_a_new_feature, n, verbose, lambda, t_0_pct, morrison, p, missingness_method, design_formula, seed = seed, sequential_imputation = sequential_imputation, imputation_refit_proportion = imputation_refit_proportion, ...)
			if (should_run_asserts()) {
				assertFlag(condition_on_ws_for_rand_tests)
			}
			private$condition_on_ws_for_rand_tests = condition_on_ws_for_rand_tests
			# Shared by reference with every duplicate (clone() is shallow), so the replay plan
			# built for one delta is reused for every other delta of a CI search.
			private$replay_plan_store = new.env(parent = emptyenv())
			if (is.null(num_boot)){
				num_boot = 500
			} else {
				if (should_run_asserts()) {
					assertCount(num_boot, positive = TRUE)
				}
			}
			private$num_boot = num_boot
			if (should_run_asserts()) {
				assertFlag(count_use_speedup)
				assertFlag(proportion_use_speedup)
				assertFlag(survival_use_speedup_for_no_censoring)
				assertFlag(ordinal_use_speedup)
			}
			private$count_use_speedup = count_use_speedup
			private$proportion_use_speedup = proportion_use_speedup
			private$survival_use_speedup_for_no_censoring = survival_use_speedup_for_no_censoring
			private$ordinal_use_speedup = ordinal_use_speedup
			private$uses_covariates = TRUE
			private$iteration_weights = list()
		},
		#' @description Retrieve the full history of normalized covariate weight
		#'   vectors computed by \code{compute_weights()} across every assignment call
		#'   so far (see class documentation), keyed by subject index \code{t}, for
		#'   inspecting how the outcome-informed weighting evolved as data accrued.
		#'
		#' @return A list of numeric weight vectors (one per assignment call at which
		#'   weights were computed), each summing to 1 and named by covariate.
		get_iteration_weights = function(){
			private$iteration_weights
		},
		#' @description Retrieve the normalized covariate weight vector from the most
		#'   recent assignment call (see class documentation for how weights are
		#'   estimated).
		#'
		#' @return  A numeric vector of weights, one per covariate, summing to 1 and
		#'   named by covariate; \code{NULL} if weights have not yet been computed
		#'   (e.g. still in the KK14 fallback regime).
		get_covariate_weights = function(){
			private$covariate_weights
		},
		#' @description Draw the next subject's treatment assignment via the KK21
		#'   outcome-weighted matching-on-the-fly rule (see class documentation):
		#'   falls back to unweighted KK14 matching if too few responses have
		#'   accumulated to estimate covariate weights, otherwise re-estimates weights,
		#'   matches to the nearest reservoir subject under the weighted distance if it
		#'   clears the bootstrapped acceptance threshold (assigning the opposite
		#'   treatment), or randomizes into the reservoir otherwise.
		#'
		#' @return 	The treatment assignment (0 or 1) for the next subject.
		assign_wt = function(){
			wt = 	if (private$too_early_to_match()){
						#we're early or the reservoir is empty, so randomize
						#cat("    assign_wt", class(self)[1], " t", private$t, "\n")
						private$m[private$t] = 0
						private$assign_wt_Bernoulli()
					} else if (is.null(private$X) | (sum(!is.na(private$y)) < 2 * (ncol(private$X) + 2))){
						#This is the number of responses collected before
						#the algorithm begins estimating the covariate-specific weights. If left unspecified this defaults to \code{2 * (p + 2)} i.e. two data points
						#for every glm regression parameter estimated (p covariates, the intercept and the coefficient of the additive treatment effect). The minimum
						#value is p + 2 to allow OLS to estimate. If this number of not met, we default to KK14 matching (which is better than nothing as it matches
						#the covariate distributions at the very least).
						super$assign_wt()
					} else {
						all_subject_data = private$compute_all_subject_data()
						#1) need to calculate the weights - this is different between KK21 and KK21stepwise
						raw_weights = private$compute_weights(all_subject_data)
						if (should_run_asserts()) {
							if (any(is.na(raw_weights)) | any(is.infinite(raw_weights)) | any(is.nan(raw_weights)) | any(raw_weights < 0)){
								stop("raw weight values illegal in design ", class(self)[1])
							}
						}
						#ensure the weights are normalized. If no covariate carries usable signal
						#(all weights 0, e.g. the stepwise kernels leave every weight NA -> 0 when the
						#response is constant or fit exactly, so every residual variance is 0), the
						#sum is 0 and raw / sum would be NaN, crashing quantile() below
						#(v1.0.6-TODO-74). Fall back to equal weights, which is what KK21's own
						#kernels give in that case (eps for every covariate).
						sum_raw_weights = sum(raw_weights)
						if (!is.finite(sum_raw_weights) || sum_raw_weights <= 0){
							raw_weights = rep(1, length(raw_weights))
							sum_raw_weights = length(raw_weights)
						}
						private$covariate_weights = raw_weights / sum_raw_weights
						names(private$covariate_weights) = colnames(all_subject_data$X_all_with_y_scaled)
						private$iteration_weights[[private$t]] = private$covariate_weights
						#cat("    assign_wt_KK21 using sorted weights t", private$t, "weights", sort(weights), "\n")
						#2) now iterate over all items in reservoir and calculate the weighted sqd distiance vs new guy
						reservoir_indices = which(private$m == 0)
						if (length(reservoir_indices) == 0){
							private$m[private$t] = 0
							return(private$assign_wt_Bernoulli())
						}
						weighted_features = colnames(all_subject_data$X_all_with_y_scaled)
						available_features = colnames(all_subject_data$X_all_scaled)
						common_weighted_features = intersect(weighted_features, available_features)
							if (length(common_weighted_features) == 0){
								private$m[private$t] = 0
								private$assign_wt_Bernoulli()
							} else {
								x_new = all_subject_data$xt_all_scaled[common_weighted_features]
								X_all_scaled_col_subset = all_subject_data$X_all_scaled[, common_weighted_features, drop = FALSE]
								covariate_weights_for_distance = private$covariate_weights[common_weighted_features]
#						weighted_sqd_distances = array(NA, length(reservoir_indices))
#						for (r in 1 : length(reservoir_indices)){
#							x_r_x_new_delta = x_new - X_all_scaled_col_subset[reservoir_indices[r], ]
#							weighted_sqd_distances[r] = x_r_x_new_delta^2 %*% private$covariate_weights
#						}
								weighted_sqd_distances = compute_weighted_sqd_distances_cpp(
														x_new,
													    X_all_scaled_col_subset,
													    reservoir_indices,
													    covariate_weights_for_distance
													 )
								#3) find minimum weighted sqd distiance index
								min_weighted_sqd_dist_index = which(weighted_sqd_distances == min(weighted_sqd_distances))
								#generate a cutoff for the weighted minimum distance squared based on bootstrap
#						bootstrapped_weighted_sqd_distances = array(NA, private$num_boot)
#						for (b in 1 : private$num_boot){
#							two_xs  = X_all_scaled_col_subset[sample.int(private$t, 2), ] #private$X[sample_int_ccrank(private$t, 2, rep(1, (private$t))), ]
#							delta_x = two_xs[1, ] - two_xs[2, ]
#							bootstrapped_weighted_sqd_distances[b] = delta_x^2 %*% private$covariate_weights
#						}
								bootstrapped_weighted_sqd_distances = compute_bootstrapped_weighted_sqd_distances_cpp(
																    X_all_scaled_col_subset,
																    covariate_weights_for_distance,
																    private$t,
																    private$num_boot
																  )
								min_weighted_dsqd_cutoff_sq = stats::quantile(bootstrapped_weighted_sqd_distances, private$compute_lambda())
								#5) Now, does the minimum make the cut?
								if (length(weighted_sqd_distances[min_weighted_sqd_dist_index]) > 1 || length(min_weighted_dsqd_cutoff_sq) > 1){
									min_weighted_sqd_dist_index = min_weighted_sqd_dist_index[1] #if there's a tie, just take the first one
								}
								#  (a) if it's smaller than the threshold, we're in business: match it
								if (weighted_sqd_distances[min_weighted_sqd_dist_index] < min_weighted_dsqd_cutoff_sq){
									new_match_id = max(private$m, na.rm = TRUE) + 1 #the ID of a new match
									private$m[reservoir_indices[min_weighted_sqd_dist_index]] = new_match_id
									private$m[private$t] = new_match_id
									#assign opposite
									1 - private$w[reservoir_indices[min_weighted_sqd_dist_index]]
								# (b) otherwise, randomize and add it to the reservoir
								} else {
									private$m[private$t] = 0
									private$assign_wt_Bernoulli()
								}
							}
					}
			if (should_run_asserts()) {
				if (is.na(private$m[private$t])){ #this should never happen
					stop("no match data recorded")
				}
			}
			wt
		}
	),
	private = list(
		covariate_weights = NULL,
		iteration_weights = NULL,
		num_boot = NULL,
		count_use_speedup = NULL,
		proportion_use_speedup = NULL,
		survival_use_speedup_for_no_censoring = NULL,
		ordinal_use_speedup = NULL,
		condition_on_ws_for_rand_tests = TRUE,
		# With condition_on_ws_for_rand_tests = TRUE, KK14's paired redraw. KK21's
		# marginal weights regress y on each covariate alone (no treatment column), so
		# under the sharp null of NO effect (y fixed) the weights and the pairs do not
		# depend on the assignment and conditioning on the realized pairs is exact (the
		# bootstrapped matching cutoff is random too, but independent of w; replays redraw it,
		# which is why replays at delta = 0 rarely reproduce the observed pairs, v1.0.7-TODO-229). Under
		# H0: tau = delta != 0 the design matched on y(0) + delta * w, so the pairs depend
		# on w and the redraw is approximate (v1.0.7-TODO-226). KK21stepwise's weights
		# also regress on w, so for it the redraw is approximate even at delta = 0.
		# With FALSE, replay the whole sequential design (exact; see replay_sequential_draws()).
		draw_ws_raw = function(r = 100){
			if (isTRUE(private$condition_on_ws_for_rand_tests)) {
				return(super$draw_ws_raw(r))
			}
			private$replay_sequential_draws(r = r)
		},
		# Read by the randomization inference: TRUE when each draw replays the design, so
		# its draws (and pairs) must be regenerated for every nonzero delta.
		rand_draws_depend_on_response = function() !isTRUE(private$condition_on_ws_for_rand_tests),
		# Replays the full sequential rule once per draw, exposing to subject t only the
		# responses of subjects 1..t-1, and restores the completed design afterwards
		# (also after an error). Returns the n x r assignment matrix with two attributes:
		# "m_mat", each replay's match ids (0 = reservoir), so a draw's statistic uses its
		# own pairs (v1.0.6-TODO-236); and "draw_seeds", one seed per draw. Draw j runs
		# under set.seed(draw_seeds[j]), so passing the same seeds back reproduces it,
		# and the inference replays the same draws under each delta (common random
		# numbers keep the CI search's p-value curve smooth). null_responses, if given,
		# is list(control = , treated = ): each subject's response under the null being
		# tested if the replay assigns it control / treatment (v1.0.7-TODO-226); NULL
		# keeps the observed y. The caller's RNG stream continues as if only the seeds
		# had been drawn.
		#
		# engine "cpp" (the default, option EDI.kk21_replay_engine) runs the draws in
		# kk21_replay_draws_cpp() on a per-position plan built here once; "r" runs
		# replay_sequential_draws_r(), the line-for-line R reference. Both give identical
		# draws for the same seeds.
		replay_sequential_draws = function(r = 100, draw_seeds = NULL, null_responses = NULL,
				engine = getOption("EDI.kk21_replay_engine", "cpp")){
			# v1.0.6-TODO-83: a reusable bootstrap worker clears private$X (and marks it
			# stale) on a rank-deficient resample. assign_wt() reads private$X directly
			# (too_early_to_match(), KK21's is.null(X) check), so without this rebuild the
			# whole replay saw "no covariates" and randomized every subject. A no-op on a
			# completed design, whose matrix is already current.
			private$ensure_model_matrix_current()
			if (is.null(draw_seeds)) draw_seeds = sample.int(.Machine$integer.max, r)
			draw_seeds = as.integer(draw_seeds)
			n_completed = private$t
			state = list(
				t = private$t,
				w = private$w,
				m = private$m,
				y = private$y,
				y_L = private$y_L,
				y_R = private$y_R,
				covariate_weights = private$covariate_weights,
				iteration_weights = private$iteration_weights
			)
			had_rng = exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
			outer_rng = if (had_rng) get(".Random.seed", envir = .GlobalEnv, inherits = FALSE) else NULL
			on.exit({
				private$t = state$t
				private$w = state$w
				private$m = state$m
				private$y = state$y
				private$y_L = state$y_L
				private$y_R = state$y_R
				private$covariate_weights = state$covariate_weights
				private$iteration_weights = state$iteration_weights
				if (had_rng) assign(".Random.seed", outer_rng, envir = .GlobalEnv)
				else if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) rm(".Random.seed", envir = .GlobalEnv)
			}, add = TRUE)
			y_control = if (is.null(null_responses)) state$y else as.numeric(null_responses$control)
			y_treated = if (is.null(null_responses)) state$y else as.numeric(null_responses$treated)
			if (identical(engine, "r")) {
				out = private$replay_sequential_draws_r(draw_seeds, state, n_completed, y_control, y_treated)
			} else {
				plan = private$cached_replay_step_plan(state, n_completed)
				res = kk21_replay_draws_cpp(plan, draw_seeds,
					as.numeric(state$y), as.numeric(if (is.null(state$y_L)) rep(NA_real_, length(state$y)) else state$y_L),
					y_control, y_treated, as.integer(n_completed), as.numeric(private$prob_T),
					as.numeric(private$compute_lambda()), as.integer(private$num_boot),
					isTRUE(private$kk21_weights_are_stepwise()), as.character(private$response_type),
					isTRUE(private$count_use_speedup), isTRUE(private$proportion_use_speedup),
					isTRUE(private$survival_use_speedup_for_no_censoring), isTRUE(private$ordinal_use_speedup))
				out = list(w_mat = res$w_mat, m_mat = res$m_mat)
			}
			w_mat = out$w_mat
			attr(w_mat, "m_mat") = out$m_mat
			attr(w_mat, "draw_seeds") = draw_seeds
			w_mat
		},
		kk21_weights_are_stepwise = function() FALSE,
		replay_plan_store = NULL,
		# The plan depends only on the inputs in `key` (never on delta, the draw or the
		# response values), so it is built once and reused by every replay with the same key.
		cached_replay_step_plan = function(state, n_completed){
			key = list(n_completed = n_completed, X = private$X, lambda = private$compute_lambda(),
				t_0_pct = private$t_0_pct, n = self$get_n(), fixed_sample = private$fixed_sample,
				present_y = !is.na(state$y), present_yL = if (is.null(state$y_L)) NULL else !is.na(state$y_L),
				present_yR = if (is.null(state$y_R)) NULL else !is.na(state$y_R))
			store = private$replay_plan_store
			if (is.environment(store) && identical(store$key, key)) return(store$plan)
			plan = private$replay_step_plan(state, n_completed)
			if (!is.environment(store)) {
				store = new.env(parent = emptyenv())
				private$replay_plan_store = store
			}
			store$key = key
			store$plan = plan
			plan
		},
		# One entry per position t: what assign_wt() would do there that depends only on the
		# covariates and on which responses exist before t (the same in every draw). Built
		# with the design's own compute_all_subject_data() and KK14 algebra, so the C++
		# replay gets exactly the inputs the R code uses. branch 0 = randomize into the
		# reservoir; 1 = KK14 matching (X_prev, xt_prev, S_inv, T_cutoff_sq); 2 = KK21
		# weighted matching (Xw = X_all_with_y_scaled, rows behind it, common_idx = positions
		# of the matched features among the weights, X_sub / x_new = their scaled values).
		replay_step_plan = function(state, n_completed){
			plan = vector("list", n_completed)
			blank = function(v, t) { if (is.null(v)) return(v); v[t:n_completed] = NA_real_; v }
			for (t in seq_len(n_completed)) {
				private$t = t
				private$y = blank(state$y, t)
				private$y_L = blank(state$y_L, t)
				private$y_R = blank(state$y_R, t)
				if (private$too_early_to_match()) {
					plan[[t]] = list(branch = 0L)
				} else if (is.null(private$X) | (sum(!is.na(private$y)) < 2 * (ncol(private$X) + 2))) {
					asd = private$compute_all_subject_data()
					if (asd$rank_prev == 0L || NCOL(asd$X_prev) == 0L) {
						plan[[t]] = list(branch = 0L)
						next
					}
					S_xs = var(asd$X_prev)
					reg_eps = sqrt(.Machine$double.eps) * max(mean(diag(S_xs)), .Machine$double.eps)
					S_xs_inv = solve(S_xs + diag(reg_eps, asd$rank_prev), tol = .Machine$double.xmin)
					F_crit = qf(private$compute_lambda(), asd$rank_prev, t - asd$rank_prev)
					n = self$get_n()
					plan[[t]] = list(branch = 1L,
						X_prev = unname(as.matrix(asd$X_prev)), xt_prev = unname(as.numeric(asd$xt_prev)),
						S_inv = unname(as.matrix(S_xs_inv)),
						T_cutoff_sq = asd$rank_prev * (n - 1) / (n - asd$rank_prev) * F_crit)
				} else {
					asd = private$compute_all_subject_data()
					i_present_y = which(!(is.na(private$y) & is.na(private$y_L) & is.na(private$y_R)))
					rows = intersect(seq_len(t), i_present_y)
					weighted_features = colnames(asd$X_all_with_y_scaled)
					available_features = colnames(asd$X_all_scaled)
					common = intersect(weighted_features, available_features)
					plan[[t]] = list(branch = 2L,
						Xw = as.matrix(asd$X_all_with_y_scaled), rows = as.integer(rows),
						common_idx = as.integer(match(common, weighted_features)),
						X_sub = unname(as.matrix(asd$X_all_scaled[, common, drop = FALSE])),
						x_new = unname(as.numeric(asd$xt_all_scaled[common])))
				}
			}
			plan
		},
		# R reference implementation of the replay (engine = "r"): drives assign_wt() itself.
		replay_sequential_draws_r = function(draw_seeds, state, n_completed, y_control, y_treated){
			r = length(draw_seeds)
			w_mat = matrix(NA_real_, nrow = n_completed, ncol = r)
			m_mat = matrix(NA_integer_, nrow = n_completed, ncol = r)
			substitute_null = !identical(y_control, state$y) || !identical(y_treated, state$y)
			for (j in seq_len(r)) {
				set.seed(draw_seeds[j])
				private$w = rep(NA_real_, length(state$w))
				# As in a live trial, m grows one entry per subject (KK14's match id is
				# max(m) + 1, which an all-NA m would make NA).
				private$m = NULL
				private$covariate_weights = NULL
				private$iteration_weights = list()
				for (t_replay in seq_len(n_completed)) {
					private$t = t_replay
					private$y = state$y
					private$y_L = state$y_L
					private$y_R = state$y_R
					if (substitute_null && t_replay > 1L) {
						# Earlier subjects' responses under this draw's own assignments so far;
						# a response that was missing in the trial stays missing.
						known = seq_len(t_replay - 1L)
						y_null = ifelse(private$w[known] == 1, y_treated[known], y_control[known])
						private$y[known] = ifelse(is.na(state$y[known]), NA_real_, y_null)
					}
					private$y[t_replay:n_completed] = NA_real_
					private$y_L[t_replay:n_completed] = NA_real_
					private$y_R[t_replay:n_completed] = NA_real_
					private$w[t_replay] = self$assign_wt()
				}
				w_mat[, j] = private$w[seq_len(n_completed)]
				m_mat[, j] = as.integer(private$m[seq_len(n_completed)])
			}
			list(w_mat = w_mat, m_mat = m_mat)
		},
		duplicate = function(){
			d = super$duplicate()
			d
		},
		compute_weights = function(all_subject_data){
			xs = all_subject_data$X_all_with_y_scaled
			i_y_present = which(!(is.na(private$y) & is.na(private$y_L) & is.na(private$y_R)))
			y_eff = self$get_effective_time()
			dead_eff = self$get_effective_dead()
			ys = y_eff[i_y_present]
			deads = dead_eff[i_y_present]
			if (private$too_early_to_match()){
				return(rep(1, all_subject_data$rank_all_with_y_scaled))
			}
			if (private$response_type == "continuous"){
				return(kk21_continuous_weights_cpp(as.matrix(xs), as.numeric(ys)))
			}
			if (private$response_type == "incidence"){
				return(kk21_logistic_weights_cpp(as.matrix(xs), as.numeric(ys)))
			}
			if (private$response_type == "count" && private$count_use_speedup){
				return(kk21_continuous_weights_cpp(as.matrix(xs), as.numeric(log(ys + 1))))
			}
			if (private$response_type == "proportion" && private$proportion_use_speedup){
				# A response of exactly 0 or 1 would make every t-statistic non-finite
				# (v1.0.6-TODO-24); with one present, all responses are compressed to
				# (y(n - 1) + 0.5) / n (Smithson and Verkuilen 2006) before the logit.
				# All-interior responses get the plain logit, unchanged bit for bit.
				return(kk21_continuous_weights_cpp(as.matrix(xs), as.numeric(kk21_speedup_proportion_logit(ys))))
			}
			if (private$response_type == "survival"){
				if (private$survival_use_speedup_for_no_censoring && all(deads == 1)){
					return(kk21_continuous_weights_cpp(as.matrix(xs), as.numeric(log(ys))))
				}
				return(kk21_survival_weights_cpp(as.matrix(xs), as.numeric(ys), as.numeric(deads)))
			}
			if (private$response_type == "count" && !private$count_use_speedup){
				return(kk21_negbin_weights_cpp(as.matrix(xs), as.numeric(ys)))
			}
			if (private$response_type == "proportion" && !private$proportion_use_speedup){
				return(kk21_beta_weights_cpp(as.matrix(xs), as.numeric(ys)))
			}
			if (private$response_type == "ordinal" && private$ordinal_use_speedup){
				return(kk21_continuous_weights_cpp(as.matrix(xs), as.numeric(ys)))
			}
			if (private$response_type == "ordinal" && !private$ordinal_use_speedup){
				return(kk21_ordinal_weights_cpp(as.matrix(xs), as.numeric(ys)))
			}
			# Fallback loop for any future response types (should not reach here for current types)
			raw_weights = array(NA, all_subject_data$rank_all_with_y_scaled)
			for (j in 1 : all_subject_data$rank_all_with_y_scaled){
				raw_weights[j] = private[[paste0("compute_weight_KK21_", private$response_type)]](
					xs,
					ys,
					deads,
					j
				)
			}
			raw_weights
		},
		compute_weight_KK21_continuous = function(xs_to_date, ys_to_date, deaths_to_date, j){
			if (nrow(xs_to_date) == 1){
				.Machine$double.eps
			} else {
				mod = fast_ols_with_var_cpp(cbind(1, xs_to_date[, j, drop = FALSE]), ys_to_date)
				abs(mod$b[2] / sqrt(mod$ssq_b_j))
			}
#			ols_mod = lm(ys_to_date ~ xs_to_date[, j])
#			summary_ols_mod = suppressWarnings(stats::coef(summary(ols_mod)))
#
#
#			#1 - stats::coef(summary(logistic_regr_mod))[2, 4]
#			#if there was only one row, then this feature was all one unique value... so send back a weight of nada
#			ifelse(nrow(summary_ols_mod) >= 2, abs(summary_ols_mod[2, 3]) )
		},
		compute_weight_KK21_incidence = function(xs_to_date, ys_to_date, deaths_to_date, j){
			if (nrow(xs_to_date) == 1){
				.Machine$double.eps
			} else {
				mod = fast_logistic_regression_with_var(as.matrix(cbind(1, xs_to_date[, j, drop = FALSE])), as.numeric(ys_to_date))
				abs(mod$b[2] / sqrt(mod$ssq_b_2))
			}
		},
		compute_weight_KK21_count = function(xs_to_date, ys_to_date, deaths_to_date, j){
			if (!private$count_use_speedup){
				x_j = as.numeric(xs_to_date[, j])
				#a constant covariate carries no information... so send back a weight of nada
				#(checked here because the native kernel does not flag the aliased design)
				if (length(unique(x_j)) < 2L){
					return(.Machine$double.eps)
				}
				#EDI's native NB2 fit of y on (1, x_j), theta estimated (the same kernel compute_weights()
				#runs over all columns); returns |b_1 / SE(b_1)| with the model-based SE (dispersion 1),
				#which is MASS::glm.nb's summary z value
				weight = tryCatch(
					kk21_negbin_weights_cpp(matrix(x_j, ncol = 1L), as.numeric(ys_to_date)),
					error = function(e) NA_real_
				)
				if (length(weight) == 1L && is.finite(weight)){
					return(weight)
				}
			}
			#if that didn't work, let's just use the continuous weights on log(y + 1)
			private$compute_weight_KK21_continuous(xs_to_date, log(ys_to_date + 1), deaths_to_date, j)
		},
		compute_weight_KK21_proportion = function(xs_to_date, ys_to_date, deaths_to_date, j){
			#sometimes the beta regression is unstable...
			tryCatch({
				mod = fast_beta_regression_with_var(X = as.matrix(cbind(1, xs_to_date[, j])), y = as.numeric(ys_to_date))
				weight = abs(mod$b[2] / sqrt(mod$ssq_b_2))
				if (!is.na(weight)){
					return(weight)
				}
			}, error = function(e){})
			#if that didn't work, default to OLS and logit the proportions... again... this doesn't matter since we are just trying to get weights
			#and we are not relying on the model assumptions being true
			private$compute_weight_KK21_continuous(xs_to_date, kk21_speedup_proportion_logit(ys_to_date), deaths_to_date, j)
		},
		compute_weight_KK21_survival = function(xs_to_date, ys_to_date, deaths_to_date, j){
			surv_obj = survival::Surv(ys_to_date, deaths_to_date)
			#sometimes the weibull is unstable... so try other distributions... this doesn't matter since we are just trying to get weights
			#and we are not relying on the model assumptions
			for (dist in c("weibull", "lognormal", "loglogistic")){
				surv_regr_mod = robust_survreg_with_surv_object(surv_obj, xs_to_date[, j], dist = dist, jitter_seed = private$seed)
				if (is.null(surv_regr_mod)){
					next
				}
				summary_surv_regr_mod = suppressWarnings(summary(surv_regr_mod)$table)
				if (any(is.nan(summary_surv_regr_mod))){
					next
				}
				weight = ifelse(nrow(summary_surv_regr_mod) >= 2, abs(summary_surv_regr_mod[2, 3]), NA)
				#1 - summary(weibull_regr_mod)$table[2, 4]
				if (!is.na(weight)){ #sometimes these glm's blow up and we don't really care that much
					return(weight)
				}
			}
			#if that didn't work, default to OLS and log the survival times... again... this doesn't matter since we are just trying to get weights
			#and we are not relying on the model assumptions being true, this ignores censoring
			private$compute_weight_KK21_continuous(xs_to_date, log(ys_to_date), deaths_to_date, j)
		},
		compute_weight_KK21_ordinal = function(xs_to_date, ys_to_date, deaths_to_date, j){
			#sometimes the ordinal regression is unstable...
			tryCatch({
				ordinal_mod = suppressWarnings(MASS::polr(factor(y) ~ x, data = data.frame(x = xs_to_date[, j], y = ys_to_date), Hess = TRUE))
				summary_ordinal_mod = stats::coef(summary(ordinal_mod))
				return(ifelse(nrow(summary_ordinal_mod) >= 1, abs(summary_ordinal_mod[1, 3]), .Machine$double.eps))
			}, error = function(e){})
			#if that didn't work, default to OLS; a covariate with no usable signal (e.g. constant response) gets the minimal weight
			weight = private$compute_weight_KK21_continuous(xs_to_date, ys_to_date, deaths_to_date, j)
			if (!is.finite(weight)) .Machine$double.eps else weight
		}
	)
)

#' Logit of proportion responses for the KK21 weight speedups
#'
#' Used by the \code{proportion_use_speedup = TRUE} paths of
#' \code{DesignSeqOneByOneKK21} and \code{DesignSeqOneByOneKK21stepwise}, which
#' regress the logit of the responses observed so far on the covariates by OLS. When
#' any response is exactly 0 or 1, every response is first compressed to
#' \eqn{(y(n - 1) + 0.5) / n}, with \eqn{n} the number of responses in the fit
#' (Smithson and Verkuilen 2006, as restated by Cribari-Neto and Zeileis 2010, p. 3),
#' so the logits lie within \eqn{\pm\log(2n - 1)}. When every response is interior the
#' plain logit is returned, so such designs are unchanged.
#' @param ys Numeric vector of the proportion responses in the fit, in \eqn{[0, 1]}.
#' @return \code{logit()} of the (compressed, if needed) responses.
#' @noRd
kk21_speedup_proportion_logit = function(ys){
	n = sum(!is.na(ys))
	if (n > 0L && any(ys == 0 | ys == 1, na.rm = TRUE)){
		ys = (ys * (n - 1) + 0.5) / n
	}
	logit(ys)
}
