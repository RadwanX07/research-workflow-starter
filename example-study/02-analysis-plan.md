# Analysis plan

*Stage 3 · written and committed to Git before running the main model. For a confirmatory study, post this on OSF (osf.io) as a preregistration; the commit date is the time stamp.*

## Research question
Is female lower-secondary completion associated with under-five mortality across countries, after adjusting for income, basic water access and region?

## Estimand
The percentage difference in under-five mortality associated with a **10 percentage-point** higher female lower-secondary completion rate, holding log GDP per capita, basic drinking-water access and region fixed. Country-level, observational, **not causal**.

## Data
World Bank WDI, downloaded once by `R/download_data.R` and frozen in `data/raw/` with its download date.

| Variable | Indicator | Role |
|---|---|---|
| Under-five mortality (per 1,000 live births) | `SH.DYN.MORT` | Outcome (log scale) |
| Female lower-secondary completion (%) | `SE.SEC.CMPT.LO.FE.ZS` | Exposure, per 10 points |
| Female secondary enrolment, gross (%) | `SE.SEC.ENRR.FE` | Alternative exposure (sensitivity) |
| GDP per capita, PPP, constant international $ | `NY.GDP.PCAP.PP.KD` | Confounder (log scale) |
| Basic drinking water (% of population) | `SH.H2O.BASW.ZS` | Confounder |
| Region, income group | country metadata | Confounder / subgroup |

For each country and indicator, use the **most recent value from 2015 to 2023**. Exclude regional and income aggregates.

## Hypothesis
H1: the education coefficient is negative (more completion, lower mortality) after adjustment.

## Main model
OLS: `log(U5MR) ~ completion/10 + log(GDPpc) + water + region`, with HC3 robust standard errors (MacKinnon & White 1985; Zeileis 2004). Report `100 × (exp(β) − 1)`, the % difference per 10 points, with a 95% CI.

## Sensitivity analyses (decided now, all reported)
1. Female secondary **enrolment** instead of completion.
2. **Without region** adjustment.
3. **Excluding high-income** countries.
4. **Bootstrap** CI (2,000 country resamples) for the main coefficient.

## Missing data
Complete cases on all main-model variables. Report how many countries were dropped and from which regions.

## Power
With about 150 countries and 6 other predictors, the study should detect a small partial effect (Cohen's f² = 0.05) with at least 80% power at α = 0.05. This is checked in the pipeline (`power_check`, `pwr::pwr.f2.test`).

## Not decided in advance (exploratory, labelled as such)
Where Bangladesh sits relative to the model's prediction.
