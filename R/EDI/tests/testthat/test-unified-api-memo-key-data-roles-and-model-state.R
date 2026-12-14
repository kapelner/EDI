# v1.1.0-TODO-299, Phase 4 items R4 and R5 (unified_procedure_api.md §8, §14 "Roadmap-audit additions").
# R4: the data signature in the memo / pool / resolution keys hashes the registered per-subject data roles
# (edi_register_data_role()); changing any registered role misses the memo, unchanged data hits, and a new
# role is one registration. R5: every constructor argument or object option that changes fitted values is
# declared in EDI_UNIFIED_MODEL_STATE, returned by the default private$unified_state_key(), and so enters
# the memo key and the cross-object resolution cache; every constructor argument of an exported class is
# declared either there or in EDI_UNIFIED_NON_MODEL_CTOR_ARGS.

edi_memo_test_call = function() list(verb = "se", spec = NULL, estimand = "conditional", estimate_type = "raw", control = edi_control())

edi_memo_key_of = function(inf) {
	EDI:::edi_unified_memo_key(inf, inf$.__enclos_env__$private, edi_memo_test_call())
}

edi_memo_entries = function(inf) as.numeric(inf$cache_size()[["entries"]])

# Every constructor formal of an R6 generator: its own initialize, and through `...` its parent's.
edi_ctor_formals = function(gen) {
	out = character()
	while (!is.null(gen)) {
		f = gen$public_methods$initialize
		if (is.function(f)) {
			fm = names(formals(f))
			out = union(out, fm)
			if (!("..." %in% fm)) break
		}
		gen = gen$get_inherit()
	}
	out
}

# ---- R4 -------------------------------------------------------------------------------------------------

test_that("the data signature hashes the registered data roles", {
	roles = EDI:::edi_data_role_names()
	expect_true(all(c("y", "w", "X", "dead", "y_L", "y_R", "cluster_ids") %in% roles))
	expect_identical(roles[1:6], c("y", "w", "X", "dead", "y_L", "y_R"))
	src = paste(deparse(EDI:::edi_unified_data_signature), collapse = "\n")
	expect_false(grepl("private$y_L", src, fixed = TRUE))
})

test_that("changing any registered data role misses the memo; unchanged data hits", {
	skip_on_cran()
	base = unified_api_fixture_object("InferenceContinOLS")
	ref = as.numeric(base$compute_se(procedure = edi_wald()))
	perturb = list(
		y = function(v) { v[1] = v[1] + 1; v },
		w = function(v) { v[1:2] = v[2:1]; if (identical(v[1], v[2])) v[c(1, 3)] = v[c(3, 1)]; v },
		X = function(v) { v[1, ncol(v)] = v[1, ncol(v)] + 1; v },
		dead = function(v) { v[1] = 1 - v[1]; v },
		y_L = function(v) if (is.null(v)) 12345 else { v[1] = 12345; v },
		y_R = function(v) if (is.null(v)) 12345 else { v[1] = 12345; v })
	for (role in names(perturb)) {
		o = base$duplicate()
		p = o$.__enclos_env__$private
		a = as.numeric(o$compute_se(procedure = edi_wald()))
		expect_equal(a, ref, info = role)
		n1 = edi_memo_entries(o)
		b = as.numeric(o$compute_se(procedure = edi_wald()))
		expect_identical(b, a, info = role)
		expect_identical(edi_memo_entries(o), n1, info = paste(role, "unchanged data hits"))
		sig0 = EDI:::edi_unified_data_signature(p)
		k0 = edi_memo_key_of(o)
		v = p[[role]]
		p[[role]] = perturb[[role]](v)
		expect_false(identical(EDI:::edi_unified_data_signature(p), sig0), info = role)
		expect_false(identical(edi_memo_key_of(o), k0), info = role)
		suppressWarnings(try(o$compute_se(procedure = edi_wald()), silent = TRUE))
		expect_gt(edi_memo_entries(o) + 0.5, n1 + (role %in% c("y", "w", "X")))
		p[[role]] = v
		expect_identical(EDI:::edi_unified_data_signature(p), sig0, info = role)
		expect_identical(edi_memo_key_of(o), k0, info = role)
	}
})

test_that("cluster ids are a data role: changing them misses the memo", {
	skip_on_cran()
	set.seed(1)
	n = 40
	X = data.frame(x1 = stats::rnorm(n), cl = rep(paste0("c", 1:10), each = 4))
	des = DesignFixedCluster$new(n = n, response_type = "continuous", cluster_col = "cl", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(X$x1 + stats::rnorm(n))
	o = InferenceContinOLS$new(des)
	p = o$.__enclos_env__$private
	ids = EDI:::EDI_UNIFIED_DATA_ROLES$cluster_ids(p)
	expect_length(ids, n)
	sig0 = EDI:::edi_unified_data_signature(p)
	k0 = edi_memo_key_of(o)
	dp = p$des_obj_priv_int
	old = dp$Xraw
	new = data.table::copy(old)
	data.table::set(new, i = 1L, j = "cl", value = "c10")
	dp$Xraw = new
	on.exit(dp$Xraw <- old, add = TRUE)
	expect_false(identical(EDI:::edi_unified_data_signature(p), sig0))
	expect_false(identical(edi_memo_key_of(o), k0))
	dp$Xraw = old
	expect_identical(EDI:::edi_unified_data_signature(p), sig0)
	# a non-cluster design has no cluster ids
	ols = unified_api_fixture_object("InferenceContinOLS")
	expect_null(EDI:::EDI_UNIFIED_DATA_ROLES$cluster_ids(ols$.__enclos_env__$private))
})

test_that("a new data role is one registration", {
	skip_on_cran()
	roles_env = EDI:::EDI_UNIFIED_DATA_ROLES
	old_order = get(".order", envir = roles_env)
	on.exit({
		if (exists("unified_api_test_role", envir = roles_env, inherits = FALSE)) rm("unified_api_test_role", envir = roles_env)
		assign(".order", old_order, envir = roles_env)
	}, add = TRUE)
	o = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	p = o$.__enclos_env__$private
	EDI:::edi_register_data_role("unified_api_test_role", function(private) private$unified_api_test_role_value)
	expect_true("unified_api_test_role" %in% EDI:::edi_data_role_names())
	p$unified_api_test_role_value = 1:3
	k0 = edi_memo_key_of(o)
	expect_identical(edi_memo_key_of(o), k0)
	p$unified_api_test_role_value = 4:6
	expect_false(identical(edi_memo_key_of(o), k0))
	expect_error(EDI:::edi_register_data_role(".x", function(private) NULL), "needs a name")
	expect_error(EDI:::edi_register_data_role("x", 1), "getter")
})

# ---- R5 -------------------------------------------------------------------------------------------------

test_that("every constructor argument of an exported inference class is declared as model state or not", {
	ns = asNamespace("EDI")
	ex = getNamespaceExports("EDI")
	cls = sort(ex[vapply(ex, function(n) grepl("^Inference", n) && inherits(get0(n, envir = ns), "R6ClassGenerator"), logical(1))])
	declared = c(names(EDI:::EDI_UNIFIED_MODEL_STATE), names(EDI:::EDI_UNIFIED_NON_MODEL_CTOR_ARGS))
	expect_false(any(names(EDI:::EDI_UNIFIED_MODEL_STATE) %in% names(EDI:::EDI_UNIFIED_NON_MODEL_CTOR_ARGS)))
	for (cl in cls) {
		undeclared = setdiff(edi_ctor_formals(get(cl, envir = ns)), declared)
		expect_identical(undeclared, character(0), label = paste0(cl, ": constructor arguments missing from EDI_UNIFIED_MODEL_STATE / EDI_UNIFIED_NON_MODEL_CTOR_ARGS"))
	}
	# optimizer and robustness settings are model state, not separate key terms
	for (nm in c("harden", "optimization_alg", "tau")) expect_true(nm %in% names(EDI:::EDI_UNIFIED_MODEL_STATE), label = nm)
	# use_rcpp was removed with the R-package engines (no class takes it any more)
	expect_false("use_rcpp" %in% names(EDI:::EDI_UNIFIED_MODEL_STATE))
})

edi_changed_value = function(v) {
	if (is.null(v)) return("lbfgs")
	if (inherits(v, "formula")) return(stats::as.formula(paste(paste(deparse(v), collapse = " "), "+ 0")))
	if (is.function(v)) return(function(y, w, dead) stats::median(y[w == 1]) - stats::median(y[w == 0]))
	if (is.logical(v)) return(!v)
	if (is.numeric(v)) return(v * 0.5 + 0.1)
	if (is.character(v)) return(c(v, "unified_api_test_value"))
	stop("no changed value for this type")
}

test_that("each declared model-state field enters unified_state_key() and the memo key", {
	skip_on_cran()
	ns = asNamespace("EDI")
	ex = getNamespaceExports("EDI")
	cls = sort(ex[vapply(ex, function(n) grepl("^Inference", n) && n != "InferenceSuite" && inherits(get0(n, envir = ns), "R6ClassGenerator"), logical(1))])
	ms = EDI:::EDI_UNIFIED_MODEL_STATE
	checked = character()
	for (arg in names(ms)) {
		fields = ms[[arg]]
		if (is.function(fields)) next
		# a class that takes the argument (root arguments: any class)
		takers = cls[vapply(cls, function(cl) arg %in% edi_ctor_formals(get(cl, envir = ns)), logical(1))]
		for (cl in head(unique(c(takers, "InferenceContinOLS")), 3L)) {
			o = unified_api_fixture_object(cl)
			if (is.null(o)) next
			p = o$.__enclos_env__$private
			have = fields[vapply(fields, function(f) exists(f, envir = p, inherits = FALSE), logical(1))]
			if (!length(have)) next
			f = have[1L]
			st = p$unified_state_key()
			expect_true(f %in% names(st), label = paste(cl, f, "in unified_state_key()"))
			k0 = edi_memo_key_of(o)
			x0 = EDI:::edi_unified_state_key(p)
			old = get(f, envir = p)
			locked = bindingIsLocked(f, p)
			if (locked) unlockBinding(f, p)
			assign(f, edi_changed_value(old), envir = p)
			expect_false(identical(edi_memo_key_of(o), k0), label = paste(cl, f, "memo key"))
			expect_false(identical(EDI:::edi_unified_state_key(p), x0), label = paste(cl, f, "resolution key"))
			assign(f, old, envir = p)
			if (locked) lockBinding(f, p)
			expect_identical(edi_memo_key_of(o), k0, label = paste(cl, f, "restored"))
			checked = c(checked, arg)
			break
		}
	}
	# every field-backed declaration was exercised on a real object
	expect_setequal(checked, names(ms)[!vapply(ms, is.function, logical(1))])
})

test_that("changing model state misses the memo end to end (tau, set_optimization_alg, a seeded fit)", {
	skip_on_cran()
	q = unified_api_fixture_object("InferenceContinQuantileRegr")
	p = q$.__enclos_env__$private
	a = as.numeric(q$compute_pval(procedure = edi_wald()))
	n1 = edi_memo_entries(q)
	expect_identical(as.numeric(q$compute_pval(procedure = edi_wald())), a)
	expect_identical(edi_memo_entries(q), n1)
	p$tau = 0.3
	q$compute_pval(procedure = edi_wald())
	expect_gt(edi_memo_entries(q), n1)
	p$tau = 0.5
	expect_identical(as.numeric(q$compute_pval(procedure = edi_wald())), a)
	# objects that differ only in tau never share a result (memo or resolution cache)
	q3 = InferenceContinQuantileRegr$new(p$des_obj, tau = 0.3)
	b = as.numeric(q3$compute_pval(procedure = edi_wald()))
	expect_false(isTRUE(all.equal(a, b)))
	expect_identical(as.numeric(InferenceContinQuantileRegr$new(p$des_obj, tau = 0.3)$compute_pval(procedure = edi_wald())), b)

	nb = unified_api_fixture_object("InferenceCountNegBin")
	nb$compute_ci(procedure = edi_wald())
	n1 = edi_memo_entries(nb)
	alg = setdiff(c("lbfgs", "newton"), nb$.__enclos_env__$private$optimization_alg %||% "lbfgs")[1L]
	ok = tryCatch({ nb$set_optimization_alg(alg); TRUE }, error = function(e) FALSE)
	skip_if_not(ok, "set_optimization_alg() refused the alternative optimizer")
	nb$compute_ci(procedure = edi_wald())
	expect_gt(edi_memo_entries(nb), n1)

	# the log-gamma frailty fit reads the object seed, so set_seed() is model state there and nowhere else
	ols = unified_api_fixture_object("InferenceContinOLS")
	k = EDI:::edi_unified_state_key(ols$.__enclos_env__$private)
	ols$set_seed(99L)
	expect_identical(EDI:::edi_unified_state_key(ols$.__enclos_env__$private), k)
	lg = unified_api_fixture_object("InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik")
	skip_if(is.null(lg), "no log-gamma frailty fixture")
	pl = lg$.__enclos_env__$private
	k = EDI:::edi_unified_state_key(pl)
	expect_true("fit_seed" %in% names(pl$unified_state_key()) || is.null(pl$effective_draw_seed()))
	lg$set_seed(12345L)
	expect_false(identical(EDI:::edi_unified_state_key(pl), k))
})

test_that("model state is in the cross-object resolution cache key; a subclass hook adds to it", {
	skip_on_cran()
	q = unified_api_fixture_object("InferenceContinQuantileRegr")
	p = q$.__enclos_env__$private
	st = EDI:::edi_unified_state_key(p)
	expect_true(isTRUE(attr(st, "edi_model_state")))
	expect_identical(st$tau, p$tau)
	ols = unified_api_fixture_object("InferenceContinOLS")
	des = ols$.__enclos_env__$private$des_obj
	Shifted = R6::R6Class("UnifiedApiStateKeyHookOLS", inherit = InferenceContinOLS, parent_env = globalenv(),
		private = list(shift = 10, unified_state_key = function() private$shift))
	m = Shifted$new(des)
	key = EDI:::edi_unified_state_key(m$.__enclos_env__$private)
	expect_identical(key[[2L]], 10)
	expect_identical(key[[1L]]$harden, TRUE)
})
