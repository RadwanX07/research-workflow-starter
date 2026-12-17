# Stage 5 · Analysis functions. Every number and figure in the paper comes from here.
# The pipeline (_targets.R) calls these; nothing in this file reads or writes data by itself
# except the plotting functions, which save figures to the paths they are given.

# ---- Cleaning ---------------------------------------------------------------

#' Latest value (2015-2023) per country and indicator, one row per country.
clean_data <- function(values_file, countries_file) {
  values <- readr::read_csv(values_file, show_col_types = FALSE)
  countries <- readr::read_csv(countries_file, show_col_types = FALSE) |>
    dplyr::filter(region != "Aggregates")

  latest <- values |>
    dplyr::group_by(iso3c, variable) |>
    dplyr::slice_max(year, n = 1, with_ties = FALSE) |>
    dplyr::ungroup() |>
    dplyr::select(iso3c, variable, value) |>
    tidyr::pivot_wider(names_from = variable, values_from = value)

  countries |>
    dplyr::inner_join(latest, by = "iso3c") |>
    dplyr::mutate(
      # Deviation from the analysis plan (see research-log.md, 2026-12-17): North America has
      # only one country with complete data, so its region dummy fits it perfectly (leverage 1)
      # and its HC3 standard error is undefined. It is merged with Europe & Central Asia.
      region       = factor(dplyr::if_else(region %in% c("North America", "Europe & Central Asia"),
                                           "Europe, Central Asia & North America", region)),
      log_u5mr     = log(u5mr),
      log_gdppc    = log(gdppc),
      completion10 = completion / 10,
      enrolment10  = enrolment / 10,
      high_income  = income == "High income"
    )
}

main_vars <- function() c("log_u5mr", "completion10", "log_gdppc", "water", "region")

complete_rows <- function(data, vars) {
  data[stats::complete.cases(data[vars]), , drop = FALSE]
}

#' How many countries the complete-case rule drops, by region (reported in the paper).
dropped_summary <- function(all, kept) {
  all |>
    dplyr::mutate(kept = iso3c %in% kept$iso3c) |>
    dplyr::count(region, kept) |>
    tidyr::pivot_wider(names_from = kept, values_from = n, values_fill = 0) |>
    dplyr::rename(included = `TRUE`, dropped = `FALSE`) |>
    dplyr::arrange(dplyr::desc(dropped))
}

describe <- function(data) {
  vars <- c(
    "Under-five mortality (per 1,000)"     = "u5mr",
    "Female lower-secondary completion (%)" = "completion",
    "GDP per capita (PPP, int. $)"          = "gdppc",
    "Basic drinking water (%)"              = "water"
  )
  data.frame(
    Variable = names(vars),
    Mean   = sapply(vars, \(v) mean(data[[v]])),
    SD     = sapply(vars, \(v) stats::sd(data[[v]])),
    Min    = sapply(vars, \(v) min(data[[v]])),
    Median = sapply(vars, \(v) stats::median(data[[v]])),
    Max    = sapply(vars, \(v) max(data[[v]])),
    row.names = NULL
  )
}

# ---- Models -----------------------------------------------------------------

#' Effect of `term` as % difference in U5MR, with HC3 robust 95% CI.
robust_effect <- function(fit, term, label) {
  V  <- sandwich::vcovHC(fit, type = "HC3")
  ct <- lmtest::coeftest(fit, vcov. = V)
  ci <- lmtest::coefci(fit, vcov. = V, level = 0.95)
  pct <- function(b) 100 * (exp(b) - 1)
  data.frame(
    analysis = label,
    n        = stats::nobs(fit),
    beta     = ct[term, "Estimate"],
    se       = ct[term, "Std. Error"],
    p        = ct[term, "Pr(>|t|)"],
    pct      = pct(ct[term, "Estimate"]),
    pct_low  = pct(ci[term, 1]),
    pct_high = pct(ci[term, 2])
  )
}

#' The four pre-planned analyses (see 02-analysis-plan.md).
run_sensitivity <- function(data, main_effect) {
  enrol_data <- complete_rows(data, c("log_u5mr", "enrolment10", "log_gdppc", "water", "region"))
  main_data  <- complete_rows(data, main_vars())

  rbind(
    main_effect,
    robust_effect(stats::lm(log_u5mr ~ enrolment10 + log_gdppc + water + region, data = enrol_data),
                  "enrolment10", "Secondary enrolment instead of completion"),
    robust_effect(stats::lm(log_u5mr ~ completion10 + log_gdppc + water, data = main_data),
                  "completion10", "Without region adjustment"),
    robust_effect(stats::lm(log_u5mr ~ completion10 + log_gdppc + water + region,
                            data = droplevels(subset(main_data, !high_income))),
                  "completion10", "Excluding high-income countries")
  )
}

#' Exploratory: how the education estimate changes as covariates are added one at a time.
adjustment_steps <- function(data) {
  steps <- list(
    "Unadjusted"                         = log_u5mr ~ completion10,
    "Adjusted for income"                = log_u5mr ~ completion10 + log_gdppc,
    "Adjusted for income and water"      = log_u5mr ~ completion10 + log_gdppc + water,
    "Income, water and region (main)"    = log_u5mr ~ completion10 + log_gdppc + water + region
  )
  do.call(rbind, lapply(names(steps), \(nm)
    robust_effect(stats::lm(steps[[nm]], data = data), "completion10", nm)))
}

#' Percentile bootstrap CI for the main education coefficient (country resampling).
bootstrap_effect <- function(data, reps = 2000, seed = 2026) {
  set.seed(seed)
  f <- log_u5mr ~ completion10 + log_gdppc + water + region
  betas <- replicate(reps, {
    d <- data[sample.int(nrow(data), replace = TRUE), , drop = FALSE]
    stats::coef(stats::lm(f, data = droplevels(d)))[["completion10"]]
  })
  q <- stats::quantile(betas, c(0.025, 0.975), names = FALSE)
  data.frame(reps = reps, seed = seed,
             pct_low = 100 * (exp(q[1]) - 1), pct_high = 100 * (exp(q[2]) - 1))
}

#' Power to detect a small partial effect (Cohen's f2 = 0.05) for one coefficient.
power_check <- function(fit, f2 = 0.05) {
  k <- ncol(stats::model.matrix(fit)) - 1
  n <- stats::nobs(fit)
  data.frame(n = n, predictors = k, f2 = f2,
             power = pwr::pwr.f2.test(u = 1, v = n - k - 1, f2 = f2, sig.level = 0.05)$power)
}

#' Observed vs model-predicted U5MR for one country (exploratory).
country_check <- function(fit, data, iso) {
  row <- data[data$iso3c == iso, , drop = FALSE]
  pred <- exp(stats::predict(fit, newdata = row))
  data.frame(country = row$country, observed = row$u5mr, predicted = pred,
             pct_diff = 100 * (row$u5mr / pred - 1),
             completion = row$completion, gdppc = row$gdppc, water = row$water)
}

# ---- Figures ----------------------------------------------------------------

plot_scatter <- function(data, path) {
  hl <- data[data$iso3c == "BGD", ]
  p <- ggplot2::ggplot(data, ggplot2::aes(completion, u5mr)) +
    ggplot2::geom_point(ggplot2::aes(colour = region), alpha = 0.75, size = 1.8) +
    ggplot2::geom_smooth(method = "lm", formula = y ~ x, colour = "grey25", linewidth = 0.6, se = TRUE) +
    ggplot2::geom_point(data = hl, shape = 21, size = 3.6, stroke = 1.1, colour = "black", fill = NA) +
    ggrepel::geom_label_repel(data = hl, ggplot2::aes(label = country), size = 3.2,
                              nudge_y = 0.35, min.segment.length = 0, label.size = 0.2) +
    ggplot2::scale_y_log10() +
    ggplot2::labs(x = "Female lower-secondary completion rate (%)",
                  y = "Under-five mortality per 1,000 (log scale)", colour = NULL) +
    ggplot2::theme_minimal(base_size = 10) +
    ggplot2::theme(legend.position = "bottom", panel.grid.minor = ggplot2::element_blank()) +
    ggplot2::guides(colour = ggplot2::guide_legend(nrow = 3))
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  ggplot2::ggsave(path, p, width = 6.5, height = 4.6, dpi = 300, bg = "white")
  path
}

plot_sensitivity <- function(sens, boot, path) {
  d <- rbind(sens[, c("analysis", "pct", "pct_low", "pct_high")],
             data.frame(analysis = "Main model, bootstrap CI", pct = sens$pct[1],
                        pct_low = boot$pct_low, pct_high = boot$pct_high))
  d$analysis <- factor(d$analysis, levels = rev(d$analysis))
  p <- ggplot2::ggplot(d, ggplot2::aes(pct, analysis)) +
    ggplot2::geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50") +
    ggplot2::geom_errorbar(ggplot2::aes(xmin = pct_low, xmax = pct_high), width = 0.2, orientation = "y") +
    ggplot2::geom_point(size = 2.4) +
    ggplot2::scale_x_continuous(breaks = scales::breaks_pretty(n = 8)) +
    ggplot2::labs(x = "% difference in under-five mortality per 10-point higher completion (95% CI)",
                  y = NULL) +
    ggplot2::theme_minimal(base_size = 10) +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank())
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  ggplot2::ggsave(path, p, width = 6.5, height = 2.8, dpi = 300, bg = "white")
  path
}
