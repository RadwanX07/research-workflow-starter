# Installs the R packages a modern, reproducible statistics project needs.
# Run:  Rscript setup/r-packages.R
# Safe to re-run: only missing packages are installed.

pkgs <- c(
  # Data handling and plots
  "tidyverse",   # dplyr, tidyr, readr, ggplot2, purrr, stringr, ...
  "here",        # file paths that work from any folder of the project
  "janitor",     # clean column names, quick tables
  "ggrepel",     # readable point labels on plots
  "jsonlite",    # read JSON (e.g. World Bank API)
  "httr2",       # download data from web APIs

  # Reproducibility
  "renv",        # records exact package versions (renv.lock)
  "targets",     # pipeline: reruns only what changed
  "tarchetypes", # targets helpers, incl. rendering Quarto documents
  "quarto",      # run Quarto from R
  "knitr",
  "rmarkdown",

  # Statistics
  "broom",       # model results as tidy tables
  "sandwich",    # robust (heteroskedasticity-consistent) standard errors
  "lmtest",      # coefficient tests with robust standard errors
  "pwr"          # power and sample size
)

lib <- Sys.getenv("R_LIBS_USER")
if (!nzchar(lib)) lib <- file.path(Sys.getenv("HOME"), "R", "library")
lib <- path.expand(strsplit(lib, .Platform$path.sep)[[1]][1])
dir.create(lib, recursive = TRUE, showWarnings = FALSE)
.libPaths(c(lib, .libPaths()))

options(repos = c(CRAN = "https://cloud.r-project.org"),
        Ncpus = max(1L, parallel::detectCores() - 1L))
Sys.setenv(MAKEFLAGS = paste0("-j", getOption("Ncpus")))

missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing)) {
  message("Installing ", length(missing), " packages into ", lib, " (this can take 10-30 minutes the first time)")
  install.packages(missing, lib = lib)
}

failed <- setdiff(pkgs, rownames(installed.packages()))
if (length(failed)) {
  message("\nThese packages failed to install: ", paste(failed, collapse = ", "),
          "\nScroll up for the first 'ERROR' line; it usually names a missing system library.")
  quit(status = 1)
}
message("\nAll ", length(pkgs), " R packages are installed.")
