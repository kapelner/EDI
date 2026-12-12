#' A Sequential Bernoulli (Independent-Coin-Flip) Randomized Design
#'
#' A \code{\link[EDI:DesignSeqOneByOne]{DesignSeqOneByOne}} in which each arriving
#' subject's treatment assignment is drawn independently as
#' \eqn{w_t \stackrel{iid}{\sim} \mathrm{Bernoulli}(prob\_T)}, with no dependence on
#' covariates or on prior assignments — the direct sequential-enrollment analog of
#' \code{\link[EDI:DesignFixedBernoulli]{DesignFixedBernoulli}}. As in the fixed-sample
#' version, the realized number of treated subjects after \eqn{t} arrivals is random
#' (\eqn{\mathrm{Binomial}(t, prob\_T)}), in contrast to sequential designs that
#' actively balance assignment counts or covariates (e.g.
#' \code{\link[EDI:DesignSeqOneByOneAtkinson]{DesignSeqOneByOneAtkinson}}).
#'
#' @section Nonparametric bootstrap:
#' The ordinary row bootstrap for this design is supported under a prespecified
#' fixed sample size: choose \code{n} before enrollment and stop after exactly
#' \code{n} subjects, without using interim outcomes to decide when to stop.
#' EDI does not implement sequential monitoring or check that this stopping
#' condition was followed. In particular, \code{n = NULL} does not satisfy the
#' documented fixed-sample justification, even though the bootstrap method is
#' not blocked at runtime. The usual assumptions of iid subjects and potential
#' outcomes, and a regular estimator, also apply.
#'
#' @examples
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 6, response_type = 'continuous')
#' seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' @export
DesignSeqOneByOneBernoulli = define_design_class(
	classname = "DesignSeqOneByOneBernoulli",
	inherit = DesignSeqOneByOne,
	components = character(),
	public = list(
		#' @description Characterization: this design draws each subject's treatment
		#'   assignment as an independent \eqn{\mathrm{Bernoulli}(prob\_T)} coin flip
		#'   (see class documentation), so it is Bernoulli-capable by construction.
		#' @return Always \code{TRUE} for this class.
		is_a_bernoulli_capable = function() TRUE,
		#' @description Initialize a Bernoulli (independent-coin-flip) sequential
		#'   experimental design.
		#'
		#' @param  response_type 	The data type of response values which must be one of the following:
		#' 								"continuous",
		#' 								"incidence",
		#' 								"proportion",
		#' 								"count",
		#' 								"survival",
		#' 								"ordinal".
		#' @param  prob_T  The probability of the treatment assignment. This defaults to \code{0.5}.
		#' @param include_is_missing_as_a_new_feature     If missing data is present in a variable,
		#'   should we include another dummy variable for its missingness? The default is \code{TRUE}.
		#' @param  n  		The prespecified sample size for fixed-sample inference.
		#'   Default is \code{NULL}; the nonparametric bootstrap justification
		#'   above requires a fixed \code{n}.
		#' @param verbose A flag indicating whether messages should be displayed.
		#' @param missingness_method How to handle missing values in covariates.
		#' @param design_formula A formula object.
		#' @param seed Integer seed for reproducibility.
		#' @param sequential_imputation How missing covariate values are imputed as subjects arrive
		#'   (with \code{missingness_method = "impute"}). \code{"incremental"} (default) imputes each new
		#'   arrival with the forests of the last full imputation and refits them once \code{t} has grown
		#'   by \code{imputation_refit_proportion}, using only subjects \code{1..t}: fast, but earlier
		#'   subjects keep their imputed values between refits. \code{"full"} re-imputes all \code{t}
		#'   rows at every arrival: exact but slow (about one random-forest imputation per arrival).
		#'   This design's rule does not read the covariate model matrix, so it only stores the setting.
		#' @param imputation_refit_proportion With \code{"incremental"}, refit the imputation forests once
		#'   \code{t} has grown by this proportion since the last fit (default \code{0.25}). A number > 0.
		#' @return  A new `DesignSeqOneByOneBernoulli` object
		#'
		initialize = function(
						response_type,
						prob_T = 0.5,
						include_is_missing_as_a_new_feature = TRUE,
						n = NULL,

						verbose = FALSE,
				missingness_method = "impute",
				design_formula = ~ .,
				seed = NULL,
				sequential_imputation = c("incremental", "full"),
				imputation_refit_proportion = 0.25
			) {
			super$initialize(response_type, prob_T, include_is_missing_as_a_new_feature, n, verbose, missingness_method, design_formula, seed = seed, sequential_imputation = sequential_imputation, imputation_refit_proportion = imputation_refit_proportion)
		},
		#' @description Draw the next subject's treatment assignment as a single
		#'   independent \eqn{\mathrm{Bernoulli}(prob\_T)} coin flip (see class
		#'   documentation); does not consult covariates or prior assignments.
		#'
		#' @return 	The treatment assignment (0 or 1) for the next subject.
		assign_wt = function(){
			rbinom(1, 1, private$prob_T)
		}
	),
	private = list(
		draw_ws_raw = function(r = 100){
			generate_permutations_bernoulli_cpp(as.integer(private$t), as.integer(r), as.numeric(private$prob_T))$w_mat
		}
	)
)
