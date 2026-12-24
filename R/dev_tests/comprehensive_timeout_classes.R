# R.utils::withTimeout() reports a timeout through R.oo classes (TimeoutException,
# Exception, ...). R loads each class's environment lazily, on first use, and
# registers the environment before filling it. If a time limit expires in that
# gap, the environment stays empty for the life of the process: every later
# timed-out call then fails with "object '.staticInstance' not found" and is
# recorded as an error instead of a timeout, while calls that finish in time
# work normally (v1.0.7-TODO-183). Load the classes completely before the first
# time limit is armed, so there is nothing left to interrupt.
preload_timeout_classes = function(packages = c("R.oo", "R.utils")){
	loaded = character()
	for (pkg in packages) {
		ns = asNamespace(pkg)
		for (nm in ls(ns, all.names = TRUE)) {
			class_object = get(nm, envir = ns)
			if (!is.function(class_object) || !inherits(class_object, "Class")) next
			class_env = attr(class_object, ".env")
			# mget() forces every binding, including ones that are lazy themselves.
			fields = mget(ls(class_env, all.names = TRUE), envir = class_env)
			if (!(".staticInstance" %in% names(fields))) {
				stop("The ", pkg, " class ", nm, " is only partly loaded; restart R.", call. = FALSE)
			}
			loaded = c(loaded, nm)
		}
	}
	# Builds the static instances of the classes a timeout uses.
	R.utils::TimeoutException("preload", cpu = Inf, elapsed = Inf)
	invisible(loaded)
}
