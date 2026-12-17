# Stage 4 · Download the raw data ONCE and freeze it.
#
# Run from the project folder:   Rscript R/download_data.R
#
# The pipeline (_targets.R) never downloads anything: it reads the frozen files in
# data/raw/. That way the results don't change when the World Bank revises its data,
# and the analysis runs offline. Re-run this script only on purpose, then record why
# in research-log.md.

library(jsonlite)

indicators <- c(
  u5mr        = "SH.DYN.MORT",
  completion  = "SE.SEC.CMPT.LO.FE.ZS",
  enrolment   = "SE.SEC.ENRR.FE",
  gdppc       = "NY.GDP.PCAP.PP.KD",
  water       = "SH.H2O.BASW.ZS"
)
years <- "2015:2023"
api <- "https://api.worldbank.org/v2"

fetch <- function(path) {
  url <- sprintf("%s/%s%sformat=json&per_page=20000", api, path, if (grepl("\\?", path)) "&" else "?")
  res <- fromJSON(url, flatten = TRUE)
  if (length(res) < 2 || is.null(res[[2]])) stop("No data returned for ", url)
  res[[2]]
}

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

# Indicator values, long format: one row per country x indicator x year
values <- do.call(rbind, lapply(names(indicators), function(nm) {
  d <- fetch(sprintf("country/all/indicator/%s?date=%s", indicators[[nm]], years))
  data.frame(iso3c = d$countryiso3code, variable = nm, indicator = indicators[[nm]],
             year = as.integer(d$date), value = d$value)
}))
values <- values[nzchar(values$iso3c) & !is.na(values$value), ]
write.csv(values, "data/raw/wdi_values.csv", row.names = FALSE)

# Country metadata: region and income group (aggregates have region "Aggregates")
meta <- fetch("country")
countries <- data.frame(iso3c = meta$id, country = meta$name,
                        region = meta$region.value, income = meta$incomeLevel.value)
write.csv(countries, "data/raw/wdi_countries.csv", row.names = FALSE)

writeLines(c(
  "# Raw data provenance",
  "",
  sprintf("- Downloaded: %s", format(Sys.time(), "%Y-%m-%d %H:%M %Z")),
  "- Source: World Bank World Development Indicators API (https://api.worldbank.org/v2)",
  sprintf("- Years requested: %s", years),
  sprintf("- Indicators: %s", paste(sprintf("%s (%s)", indicators, names(indicators)), collapse = ", ")),
  "- Licence: Creative Commons Attribution 4.0 (CC BY 4.0), World Bank open data terms",
  "- Do not edit these files by hand. All cleaning happens in R/functions.R."
), "data/raw/SOURCE.md")

message("Saved ", nrow(values), " values for ", length(unique(values$iso3c)), " economies.")
