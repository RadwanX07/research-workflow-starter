# Idea memo

*Stage 1 · one page · written before reading in depth*

**Working title:** Female education and under-five mortality across countries: how much is explained beyond income and clean water?

## Question
Across countries today, is a higher share of girls completing lower-secondary school associated with lower under-five mortality, after accounting for national income and access to basic drinking water?

## Why it matters
Under-five mortality is a core Sustainable Development Goal indicator (SDG 3.2). If female education carries information beyond income, education policy is also child-health policy. Bangladesh is an interesting case: child mortality fell sharply while income was still low.

## Data
World Bank World Development Indicators (free, public API, no registration): under-five mortality, female lower-secondary completion, GDP per capita (PPP), basic drinking water, region and income group. Most recent value per country, 2015–2023.

## Method
Cross-sectional regression of log under-five mortality on female completion, adjusting for log GDP per capita, water access and region, with robust standard errors. Sensitivity analyses with a second education measure, without region adjustment, excluding high-income countries, and a bootstrap.

## What result would be interesting
- **A clear negative association that survives adjustment:** supports education as a marker of child-health capacity beyond income.
- **No association after adjustment:** suggests the raw correlation is mostly income and infrastructure, which is also worth reporting.
- **Bangladesh far below the prediction:** points to factors (e.g. community health programmes) the model leaves out.

## Limits I already know
Cross-country and observational, so not causal. One time point. Country averages hide within-country inequality.

## Feasibility (FINER)
Feasible (public data, standard methods) · Interesting (policy relevance) · Novel (an updated, reproducible analysis with recent data; not a new finding by itself) · Ethical (aggregate public data, no human subjects) · Relevant (SDG 3.2, Bangladesh).
