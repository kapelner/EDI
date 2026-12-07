#' Reporting class for SimulationFramework results
#'
#' @description An R6 class for accessing and summarizing the results of a
#' \code{SimulationFramework} run.  It can be constructed either from a completed
#' \code{SimulationFramework} object (via \code{SimulationFrameworkReport$new(sim)})
#' or by loading results from a previously saved CSV / CSV.BZ2
#' file (via \code{SimulationFrameworkReport$new("path/to/results.csv")}).
#'
#' @details When constructed from a \code{SimulationFramework} object all
#' design/inference parameter metadata is preserved, so \code{$summarize()} can
#' annotate each row with human-readable parameter strings.  When constructed from
#' a file only the raw results are available; parameter annotation columns will be
#' empty strings.
#'
#' @examples
#' sim <- SimulationFramework$new(
#'   response_type = "continuous",
#'   design_classes_and_params = list(DesignFixedBernoulli),
#'   inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
#'   inference_procedures = list(wald = edi_wald(), bootstrap = edi_bootstrap(type = "percentile")),
#'   n = 20L, Nrep_W = 5L, betaT = 1,
#'   results_filename = tempfile(fileext = ".csv"),
#'   verbose = FALSE, continue_from_last_result_row = FALSE
#' )
#' \donttest{
#' sim$run()
#' report <- SimulationFrameworkReport$new(sim)
#' report$get_results()
#' report$summarize()
#' }
#' @export
SimulationFrameworkReport = R6::R6Class("SimulationFrameworkReport",
  lock_objects = FALSE,
  public = list(
    #' @description Create a new
    #'   \code{\link[EDI:SimulationFrameworkReport]{SimulationFrameworkReport}}
    #'   object that stores simulation results, captured errors, and summary
    #'   helpers returned by \code{\link[EDI:SimulationFramework]{SimulationFramework}}.
    #'
    #' @param sim_or_filename Either a completed \code{SimulationFramework} object
    #'   or a character string giving the path to a \code{.csv} or \code{.csv.bz2}
    #'   results file written by \code{SimulationFramework}.
    #' @param alpha Numeric in \eqn{(0,1)}.  Significance level for the power and
    #'   size calculations (a p-value below \code{alpha} rejects).  When
    #'   \code{sim_or_filename} is a \code{SimulationFramework} object and
    #'   \code{alpha} is \code{NULL} (default), the framework's own alpha is used.
    #'   Coverage (and \code{coverage_pval}, the test of coverage
    #'   \eqn{= 1 - \alpha}) always uses the alpha the confidence intervals were
    #'   built at, the framework's, whatever \code{alpha} is given here.  When
    #'   loading from a file, defaults to \code{0.05} and is used for both.
    #' @template return-new
    initialize = function(sim_or_filename, alpha = NULL) {
      if (is.character(sim_or_filename)) {
        private$.init_from_file(sim_or_filename, alpha %||% 0.05)
      } else if (inherits(sim_or_filename, "SimulationFramework")) {
        private$.init_from_sim(sim_or_filename, alpha)
      } else {
        stop("'sim_or_filename' must be a SimulationFramework object or a character filename")
      }
    },
    #' @description Get the per-replication results.
    #'
    #' @param wide \code{FALSE} (default): the long results, a \code{data.table} with one row per call
    #'   (replication, design, inference class, request, quantity) plus one
    #'   estimate row per replication, design and inference class
    #'   (\code{request = NA}); see \code{SimulationFramework$new()}'s
    #'   \code{inference_procedures} for the columns.  \code{TRUE}: the wide
    #'   view, one row per replication, design, inference class and request,
    #'   with \code{estimate} (and \code{se} when the SE quantity ran), \code{pval},
    #'   \code{pval_status}, \code{ci_lower}, \code{ci_upper},
    #'   \code{ci_status}, \code{truth} and \code{covered}.
    #' @return A \code{data.table}.
    #'   Its \code{simulation_mode} column records which custom data-generating
    #'   hooks of the \code{SimulationFramework} were active for that row:
    #'   \code{"standard"} (none), \code{"custom_dgp"}, or a \code{"+"}-joined
    #'   combination of \code{"crdg"} (\code{custom_replication_data_generator}),
    #'   \code{"catn"} (\code{custom_apply_treatment_and_noise}) and
    #'   \code{"cte"} (\code{make_estimand_fn}), e.g. \code{"crdg+catn+cte"}.
    #'   \code{$summarize()} groups by this column, and for any mode other than
    #'   \code{"standard"} it decides whether a cell is a null (size) or an
    #'   alternative (power) cell from the mean \code{truth} instead of
    #'   from \code{betaT}.
    get_results = function(wide = FALSE) {
      if (isTRUE(wide)) private$.wide_results() else private$results_dt
    },
    #' @description Return all errors captured during the simulation run.
    #'
    #' @return A list of named lists, one per captured error.  Each element
    #'   includes the simulation cell metadata, replication number,
    #'   design / inference path, user-supplied parameters, error stage, and
    #'   error message.  Empty when constructed from a file.
    get_errors = function() {
      private$errors
    },
    #' @description Aggregate and summarize simulation results.
    #'
    #' @return A \code{data.table} with one row per unique
    #'   (response_type, cond_exp_func_model, n, p, betaT, design,
    #'   inference_class, request, simulation_mode) combination
    #'   (\code{simulation_mode} only when the results carry that column; see
    #'   \code{$get_results()}).  Columns include \code{MSE} (from the estimate
    #'   rows of the design and inference class, the same for each of its
    #'   requests), \code{coverage}, \code{ci_length}, and \code{coverage_pval}
    #'   (from the CI rows, when CIs were run; \code{coverage_pval} is the exact
    #'   two-sided binomial test p-value of H0: true coverage = 1 - alpha),
    #'   \code{power} (when betaT != 0 and p-values were run), \code{size} and
    #'   \code{size_pval} (when betaT == 0 and p-values were run;
    #'   \code{size_pval} is the exact two-sided binomial test p-value of H0:
    #'   true size = alpha, suitable for multiplicity-corrected calibration
    #'   checks across settings), the counts behind each, and parameter
    #'   annotation strings (\code{procedure}: the requested spec).  Only finite
    #'   values enter each metric.
    summarize = function() {
      if (length(private$valid_combos) == 0L) {
        message("No results."); return(invisible(NULL))
      }
      dt         = private$results_dt
      has_sim_mode = "simulation_mode" %in% names(dt)
      cell_cols = c("response_type", "cond_exp_func_model", "n", "p", "betaT", "design", "inference_class",
                    if (has_sim_mode) "simulation_mode")
      by_cols = c(cell_cols, "request")
      # ── Reference grid: every planned (cell, design, inference class, request) ──
      ref_grid = data.table::rbindlist(lapply(private$valid_combos, as.list), use.names = TRUE, fill = TRUE)
      if (!"inference_class" %in% names(ref_grid)) ref_grid[, inference_class := inference]
      if (!"request" %in% names(ref_grid)) ref_grid[, request := sim_key_request(inference_type)]
      if (has_sim_mode && !"simulation_mode" %in% names(ref_grid)) ref_grid[, simulation_mode := NA_character_]
      ref_grid = unique(ref_grid[, by_cols, with = FALSE])
      if (any(!is.na(ref_grid$request))) ref_grid = ref_grid[!is.na(request)]
      ref_grid[, n := as.integer(n)]
      ref_grid[, p := as.integer(p)]
      ref_grid[, betaT := as.numeric(betaT)]
      # ── Per-class params strings ──────────────────────────────────────────────
      if (!is.null(private$design_labels)) {
        design_params_map = stats::setNames(
          lapply(seq_along(private$design_labels), function(di)
            private$.params_to_str(if (!is.null(private$design_params)) private$design_params[[di]] else NULL)),
          private$design_labels)
      } else {
        unique_designs = unique(dt$design)
        design_params_map = stats::setNames(rep("", length(unique_designs)), unique_designs)
      }
      if (!is.null(private$inference_labels)) {
        inf_params_map = stats::setNames(
          lapply(seq_along(private$inference_labels), function(ii)
            private$.params_to_str(private$inference_constructor_params[[ii]])),
          private$inference_labels)
      } else {
        unique_infs = unique(dt$inference_class)
        inf_params_map = stats::setNames(rep("", length(unique_infs)), unique_infs)
      }
      ref_grid[, design_params    := vapply(design, function(d) as.character(design_params_map[[d]] %||% ""), "")]
      ref_grid[, inference_params := vapply(inference_class, function(i) as.character(inf_params_map[[i]] %||% ""), "")]
      # v1.1.0-TODO-299: the requested spec of each request (was the 1.0.x per-type argument string).
      ref_grid[, procedure := vapply(request, private$.params_for_request_to_str, "")]
      # ── Aggregate the long results ────────────────────────────────────────────
      # (not `alpha`: the long results have an `alpha` column, which data.table would read instead)
      test_alpha = private$alpha
      # v1.0.6-TODO-222: the CIs were built at the framework's alpha; an alpha
      # override applies to power and size only.
      ci_alpha   = private$ci_alpha %||% private$alpha
      report_cov = any(grepl("_ci$",   private$inf_types))
      report_pow = any(grepl("_pval$", private$inf_types))
      est = dt[quantity == "estimate", {
        fin = is.finite(value) & is.finite(truth)
        list(MSE = if (any(fin)) mean((value[fin] - truth[fin])^2) else NA_real_, n_est = sum(fin))
      }, by = cell_cols]
      result = merge(ref_grid, est, by = cell_cols, all.x = TRUE, sort = FALSE)
      if (report_cov) {
        cov = dt[quantity == "ci", {
          ci_fin = is.finite(lower) & is.finite(upper) & is.finite(truth)
          hit = lower[ci_fin] <= truth[ci_fin] & truth[ci_fin] <= upper[ci_fin]
          list(
            coverage  = if (any(ci_fin)) mean(hit) else NA_real_,
            n_cov     = sum(ci_fin),
            ci_length = if (any(ci_fin)) mean(upper[ci_fin] - lower[ci_fin]) else NA_real_,
            # Exact two-sided binomial test of H0: true coverage = 1 - ci_alpha,
            # the CI analogue of size_pval below
            coverage_pval = if (any(ci_fin)) stats::binom.test(sum(hit), sum(ci_fin), p = 1 - ci_alpha)$p.value else NA_real_
          )
        }, by = by_cols]
        if (!nrow(cov)) cov = data.table::data.table(coverage = numeric(), n_cov = integer(), ci_length = numeric(), coverage_pval = numeric())[, (by_cols) := lapply(ref_grid[, by_cols, with = FALSE], function(x) x[0L])]
        result = merge(result, cov, by = by_cols, all.x = TRUE, sort = FALSE)
      }
      if (report_pow) {
        pw = dt[quantity == "pval", {
          pv_fin = is.finite(value)
          # For custom DGPs, use mean(truth) to classify null vs alternative;
          # fall back to betaT for the standard DGP path.
          uses_custom_estimand = has_sim_mode &&
            length(simulation_mode) > 0L && isTRUE(simulation_mode[1L] != "standard")
          is_zero = if (uses_custom_estimand) {
            abs(mean(truth[is.finite(truth)])) < 1e-12
          } else {
            abs(betaT) < 1e-12
          }
          pv_fin_zero    = pv_fin & is_zero
          pv_fin_nonzero = pv_fin & !is_zero
          list(
            power  = if (any(pv_fin_nonzero)) mean(value[pv_fin_nonzero] < test_alpha) else NA_real_,
            n_pow  = sum(pv_fin_nonzero),
            size   = if (any(pv_fin_zero)) mean(value[pv_fin_zero] < test_alpha) else NA_real_,
            n_size = sum(pv_fin_zero),
            # Exact two-sided binomial test of H0: true size = alpha, so users
            # can flag miscalibrated tests across settings (e.g. with Bonferroni)
            size_pval = if (any(pv_fin_zero)) stats::binom.test(sum(value[pv_fin_zero] < test_alpha), sum(pv_fin_zero), p = test_alpha)$p.value else NA_real_
          )
        }, by = by_cols]
        if (!nrow(pw)) pw = data.table::data.table(power = numeric(), n_pow = integer(), size = numeric(), n_size = integer(), size_pval = numeric())[, (by_cols) := lapply(ref_grid[, by_cols, with = FALSE], function(x) x[0L])]
        result = merge(result, pw, by = by_cols, all.x = TRUE, sort = FALSE)
      }
      if (!"n_est"  %in% names(result)) result[, n_est  := 0L]
      result[is.na(n_est),  n_est  := 0L]
      if ("n_pow" %in% names(result)) result[is.na(n_pow),  n_pow  := 0L]
      if ("n_size" %in% names(result)) result[is.na(n_size), n_size := 0L]
      if ("n_cov" %in% names(result)) result[is.na(n_cov), n_cov := 0L]
      metric_cols = intersect(c("MSE", "n_est", "coverage", "n_cov", "ci_length", "coverage_pval",
        "power", "n_pow", "size", "n_size", "size_pval"), names(result))
      data.table::setcolorder(result, c(by_cols, metric_cols, "design_params", "inference_params", "procedure"))
      result[order(cond_exp_func_model, n, p, betaT, design, inference_class, request)]
    },
    #' @description Print a concise summary of the report.
    #' @return The report object, invisibly. Called for its side effect of printing the summary
    #'   table to the console.
    print = function() {
      cat("SimulationFrameworkReport\n")
      sm = self$summarize()
      if (!is.null(sm) && nrow(sm) > 0L) {
        cat(sprintf("Summary (alpha = %g):\n", private$alpha))
        print(sm)
      } else {
        cat("  No results.\n")
      }
      invisible(self)
    }
  ),
  # ── private ──────────────────────────────────────────────────────────────────
  private = list(
    results_dt                   = NULL,
    errors                       = NULL,
    valid_combos                 = NULL,
    alpha                        = NULL,
    ci_alpha                     = NULL,
    inf_types                    = NULL,
    design_labels                = NULL,
    design_params                = NULL,
    inference_labels             = NULL,
    inference_constructor_params = NULL,
    inference_type_params        = NULL,

    .init_from_sim = function(sim, alpha_override) {
      p = sim$.__enclos_env__$private
      if (!p$has_run) stop("SimulationFramework must be run first (call $run()).")
      private$results_dt = if (p$results_idx == 0L) {
        sim_empty_results_dt()
      } else {
        data.table::rbindlist(p$raw_results[seq_len(p$results_idx)], use.names = TRUE, fill = TRUE)
      }
      private$errors                       = p$error_log
      private$valid_combos                 = p$valid_combos
      private$alpha                        = if (!is.null(alpha_override)) alpha_override else p$alpha
      private$ci_alpha                     = p$alpha
      private$inf_types                    = p$inf_types
      private$design_labels                = p$design_labels
      private$design_params                = p$design_params
      private$inference_labels             = p$inference_labels
      private$inference_constructor_params = p$inference_constructor_params
      private$inference_type_params        = p$inference_type_params
    },

    .init_from_file = function(filename, alpha) {
      if (!file.exists(filename)) stop("File not found: ", filename)
      fmt = if (grepl("\\.csv\\.bz2$", filename, ignore.case = TRUE)) "csv.bz2"
            else if (grepl("\\.csv$", filename, ignore.case = TRUE)) "csv"
            else stop("Unsupported file format; must end in .csv or .csv.bz2")
      if (identical(fmt, "csv")) {
        dt = data.table::fread(filename, showProgress = FALSE)
      } else {
        extracted = tempfile("sfr_", fileext = ".csv")
        input_con  = bzfile(filename, open = "rb")
        output_con = file(extracted, open = "wb")
        tryCatch({
          repeat {
            bytes = readBin(input_con, what = "raw", n = 1024L * 1024L)
            if (length(bytes) == 0L) break
            writeBin(bytes, output_con)
          }
        }, finally = {
          try(close(input_con),  silent = TRUE)
          try(close(output_con), silent = TRUE)
        })
        dt = data.table::fread(extracted, showProgress = FALSE)
        unlink(extracted, force = TRUE)
      }
      # DECISION-v1.1.0-TODO-299y: long rows; a pre-1.1.0 results file errors (no converter).
      dt = sim_coerce_results_dt(dt, "SimulationFrameworkReport$new()")
      private$results_dt = dt
      private$errors     = list()
      private$alpha      = alpha
      private$ci_alpha   = alpha
      if (nrow(dt) > 0L) {
        combo_cols = c("response_type", "cond_exp_func_model", "n", "p", "betaT", "design", "inference_class",
          "request", "quantity", "simulation_mode")
        combos_dt = unique(dt[, combo_cols, with = FALSE])
        combos_dt[, inference_type := sim_call_key(request, quantity)]
        combos_dt[, c("request", "quantity") := NULL]
        private$valid_combos = lapply(seq_len(nrow(combos_dt)), function(i) as.list(combos_dt[i]))
        private$inf_types = unique(combos_dt$inference_type)
      } else {
        private$valid_combos = list()
        private$inf_types    = character(0L)
      }
      private$design_labels                = NULL
      private$design_params                = NULL
      private$inference_labels             = NULL
      private$inference_constructor_params = NULL
      private$inference_type_params        = NULL
    },

    .params_to_str = function(p) {
      if (is.null(p) || length(p) == 0L) return("")
      kv = mapply(function(k, v) paste0(k, "=", paste(deparse(v), collapse = "")),
                  names(p), p, SIMPLIFY = TRUE)
      paste(kv, collapse = ", ")
    },

    # The requested spec of one request (v1.1.0-TODO-299): format(spec), or the suite kind a default
    # request runs; "" when loaded from a file.
    .params_for_request_to_str = function(request) {
      if (is.null(private$inference_type_params) || is.na(request)) return("")
      reqs = Filter(function(r) identical(r$id, request) && !identical(r$quantity, "se"), private$inference_type_params)
      if (!length(reqs)) return("")
      req = reqs[[1L]]
      if (is.null(req$spec)) sprintf("suite kind \"%s\"", req$id) else format(req$spec)
    },

    # The wide view of the long results: one row per replication, design, inference class and request.
    .wide_results = function() {
      dt = private$results_dt
      key_cols = intersect(c("response_type", "cond_exp_func_model", "n", "p", "betaT", "rep", "design", "inference_class",
        "simulation_mode"), names(dt))
      est = dt[quantity == "estimate", c(key_cols, "value", "truth"), with = FALSE]
      data.table::setnames(est, "value", "estimate")
      base = unique(dt[quantity != "estimate", c(key_cols, "request"), with = FALSE])
      if (!nrow(base)) {
        out = data.table::copy(est)
        out[, request := NA_character_]
      } else {
        out = merge(base, est, by = key_cols, all.x = TRUE, sort = FALSE)
      }
      side = function(v, cols, new) {
        x = dt[quantity == v, c(key_cols, "request", cols), with = FALSE]
        data.table::setnames(x, cols, new)
        x
      }
      if (any(dt$quantity == "se")) out = merge(out, side("se", "value", "se"), by = c(key_cols, "request"), all.x = TRUE, sort = FALSE)
      out = merge(out, side("pval", c("value", "status"), c("pval", "pval_status")), by = c(key_cols, "request"), all.x = TRUE, sort = FALSE)
      out = merge(out, side("ci", c("lower", "upper", "status", "covered"), c("ci_lower", "ci_upper", "ci_status", "covered")),
        by = c(key_cols, "request"), all.x = TRUE, sort = FALSE)
      data.table::setcolorder(out, intersect(c(key_cols, "request", "estimate", "se", "pval", "pval_status", "ci_lower", "ci_upper",
        "ci_status", "truth", "covered"), names(out)))
      out[]
    }
  )
)
