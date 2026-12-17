# The analysis pipeline. Run with:  Rscript -e 'targets::tar_make()'
# See ../example-study/_targets.R for a complete example.

library(targets)
library(tarchetypes)

tar_option_set(packages = c("dplyr", "readr", "ggplot2"))
tar_source("R/functions.R")

list(
  tar_target(raw_file, "data/raw/data.csv", format = "file"),
  tar_target(data,     clean_data(raw_file)),
  tar_target(fit,      fit_main(data)),
  tar_target(fig_main, plot_main(data, "paper/figures/fig-main.png"), format = "file"),
  tar_quarto(paper, "paper/manuscript.qmd")
)
