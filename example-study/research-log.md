# Research log

*Every stage · dated, short, honest. What you did, what happened, what's next. Future-you will thank you.*

## 2026-12-17
- **Idea.** Wrote `00-idea-memo.md`. Question: female education vs under-five mortality across countries, beyond income and water.
- **Literature.** Two anchor papers: Caldwell (1979) and Gakidou et al. (2010). Logged searches in `01-literature/search-log.md`.
- **Plan.** Wrote and committed `02-analysis-plan.md` *before* fitting any model. Main exposure: female lower-secondary completion; four sensitivity analyses fixed in advance.
- **Data.** Ran `R/download_data.R`. Froze WDI values for 2015–2023 in `data/raw/` (provenance in `data/raw/SOURCE.md`).
- **Decision.** Completion rather than enrolment as the main exposure: it measures education actually completed rather than attendance. (Both are gross ratios and can exceed 100%; found later that 26 countries do for completion, noted in the paper.) Enrolment kept as a sensitivity analysis.
- **Pipeline.** Built `_targets.R`; the paper renders from the pipeline, so numbers can't drift from the code.
- **Problem.** First run: HC3 standard error undefined (NaN). Cause: North America had only one country with complete data (United States), so its region dummy fitted it exactly (leverage = 1).
- **Deviation from plan.** Merged North America into Europe & Central Asia. Decided after seeing the data, so it is reported as a deviation in the paper's Methods.
- **Result (main).** Unadjusted: about 24% lower U5MR per 10 points of completion. Adjusted: about 0% (CI roughly −4% to +4%). All sensitivity CIs include zero. Most of the raw association disappears once log GDP is added (exploratory stepwise table).
- **Surprise.** Expected Bangladesh to be *below* the model's prediction (idea memo). It is about 75% *above*. Reported as exploratory.
- **Lesson.** I had pre-written interpretive sentences ("education matters beyond income") before running the model. They were wrong. Rewrote the paper from the results; key sentences in the abstract and discussion are now generated from the numbers.
- **renv.** `renv::init()` missed the `quarto` R package (used indirectly by `tar_quarto`). Added `_dependencies.R`; lockfile now has 116 packages; clean rebuild works.
- **Next.** Show supervisor. Main follow-up: a panel (1990–2023) with country fixed effects, which compares each country with itself over time and can separate education from income far better than one cross-section.
