# Analysis functions. Each function takes inputs and returns a result; the pipeline
# in _targets.R decides the order. See ../example-study/R/functions.R for a full example.

clean_data <- function(raw_file) {
  readr::read_csv(raw_file, show_col_types = FALSE)
  # |> dplyr::filter(...) |> dplyr::mutate(...)
}

fit_main <- function(data) {
  stats::lm(y ~ x, data = data)
}

plot_main <- function(data, path) {
  p <- ggplot2::ggplot(data, ggplot2::aes(x, y)) + ggplot2::geom_point() + ggplot2::theme_minimal()
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  ggplot2::ggsave(path, p, width = 6.5, height = 4, dpi = 300, bg = "white")
  path
}
