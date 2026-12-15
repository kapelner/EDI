Sys.setenv(OMP_NUM_THREADS=2, OPENBLAS_NUM_THREADS=2)
suppressMessages(pkgload::load_all("R/EDI", compile = FALSE, quiet = TRUE, export_all = TRUE, helpers = FALSE))
