# Example study: female education and child mortality

A complete, real, small research project, from first idea to a submission-ready paper. Use it to learn the workflow, then start your own with `bash ../scripts/new-project.sh my-study`.

**Question.** Across countries today, is a higher share of girls completing lower-secondary school associated with lower under-five mortality, after accounting for national income and clean water?

**What we found.** A strong raw association (about 24% lower mortality per 10 points of completion) that **almost entirely disappears** after adjusting for income, water and region. A null result, reported honestly, with a clear reason why a single cross-section can't separate these factors and what design could (a panel). Read the result: [`paper/manuscript.pdf`](paper/manuscript.pdf).

## Run it yourself

```bash
cd example-study
Rscript -e 'renv::restore()'          # install the exact package versions (first time only)
Rscript -e 'targets::tar_make()'      # run the analysis and build paper/manuscript.pdf
```

Change anything in `R/functions.R` and run `tar_make()` again: only the affected steps rerun, and the paper updates itself.

## Walkthrough, stage by stage

| Stage | What happened | File |
|---|---|---|
| 1 · Idea | One-page memo: question, why it matters, data, method, what would be interesting either way | [`00-idea-memo.md`](00-idea-memo.md) |
| 2 · Literature | Search log with tools and search strings; literature matrix, one row per paper | [`01-literature/`](01-literature/) |
| 3 · Plan | Estimand, model, 4 sensitivity analyses and power, fixed **before** fitting the model | [`02-analysis-plan.md`](02-analysis-plan.md) |
| 4 · Data | Downloaded once from the World Bank API and frozen, with provenance | [`R/download_data.R`](R/download_data.R), [`data/raw/SOURCE.md`](data/raw/SOURCE.md) |
| 5 · Analysis | Functions for cleaning, robust regression, sensitivity, bootstrap, power, figures; a `targets` pipeline runs them | [`R/functions.R`](R/functions.R), [`_targets.R`](_targets.R) |
| 5 · Versions | `renv.lock` pins 116 package versions; `_dependencies.R` lists indirect ones | [`renv.lock`](renv.lock) |
| 6 · Writing | Quarto → Typst → PDF; every number is computed, none typed by hand | [`paper/manuscript.qmd`](paper/manuscript.qmd) |
| Every stage | What was done, what broke, decisions, surprises | [`research-log.md`](research-log.md) |
| 7–10 · Submit | Checklist, cover letter, response-to-reviewers format | [`submission/`](submission/) |

## Three real lessons from this project

These happened while building it; they are in the research log.

1. **The data broke the plan.** Only one North American country had complete data, so its robust standard error was undefined. The fix (merging regions) was decided after seeing the data, so the paper reports it as a **deviation from the plan**.
2. **The prewritten interpretation was wrong.** Sentences written before running the model claimed education mattered beyond income. The data said otherwise. Write conclusions from results, and generate key sentences from the numbers.
3. **The expected case study went the other way.** Bangladesh was expected to do *better* than predicted. It does about 75% *worse*. Exploratory findings are reported as exploratory.

## Folder layout

```
00-idea-memo.md           stage 1
01-literature/            stage 2
02-analysis-plan.md       stage 3 (commit before analysing)
data/raw/                 frozen raw data, never edited by hand
R/download_data.R         run once to (re)download raw data
R/functions.R             all analysis code
_targets.R                the pipeline
_dependencies.R           packages renv can't detect on its own
renv.lock                 exact package versions
paper/manuscript.qmd      the paper (Quarto)
paper/manuscript.pdf      the built paper
paper/references.bib      references (exported from Zotero in a real project)
submission/               checklist, cover letter, response to reviewers
research-log.md           dated notes for every stage
```
