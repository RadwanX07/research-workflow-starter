# Stage 5 · The analysis pipeline.
#
# Run everything:        Rscript -e 'targets::tar_make()'
# See what is outdated:  Rscript -e 'targets::tar_outdated()'
# Dependency graph:      Rscript -e 'targets::tar_visnetwork()'   (needs the visNetwork package)
#
# targets only reruns steps whose code or inputs changed, and the paper is the last step,
# so every number in it is always up to date with the code and data.

library(targets)
library(tarchetypes)

tar_option_set(packages = c("dplyr", "tidyr", "readr", "ggplot2", "ggrepel",
                            "sandwich", "lmtest", "pwr"))
tar_source("R/functions.R")

list(
  # Raw data (frozen by R/download_data.R). format = "file" means: rerun if the file changes.
  tar_target(values_file,    "data/raw/wdi_values.csv",    format = "file"),
  tar_target(countries_file, "data/raw/wdi_countries.csv", format = "file"),

  # Clean and select
  tar_target(analysis_data, clean_data(values_file, countries_file)),
  tar_target(main_data,     complete_rows(analysis_data, main_vars())),
  tar_target(dropped,       dropped_summary(analysis_data, main_data)),
  tar_target(descriptives,  describe(main_data)),

  # Pre-planned analyses
  tar_target(main_fit,    lm(log_u5mr ~ completion10 + log_gdppc + water + region, data = main_data)),
  tar_target(main_effect, robust_effect(main_fit, "completion10", "Main model")),
  tar_target(sensitivity, run_sensitivity(analysis_data, main_effect)),
  tar_target(boot,        bootstrap_effect(main_data, reps = 2000, seed = 2026)),
  tar_target(power,       power_check(main_fit)),

  # Exploratory (not in the analysis plan; labelled as exploratory in the paper)
  tar_target(steps,      adjustment_steps(main_data)),
  tar_target(bangladesh, country_check(main_fit, main_data, "BGD")),

  # Figures
  tar_target(fig_scatter,     plot_scatter(main_data, "paper/figures/fig-scatter.png"), format = "file"),
  tar_target(fig_sensitivity, plot_sensitivity(sensitivity, boot, "paper/figures/fig-sensitivity.png"), format = "file"),

  # The paper (Quarto -> Typst -> PDF), rebuilt whenever any result it uses changes
  tar_quarto(paper, "paper/manuscript.qmd", quiet = FALSE)
)
