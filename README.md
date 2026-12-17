# Research Workflow Starter

A modern, reproducible research setup for statistics and data science students, with a **real worked example** that goes from first idea to a submission-ready paper.

- **`setup/setup.sh`** installs the whole toolkit in one command: R and packages, Quarto, LaTeX, Typst, Zotero helpers, Git and VS Code extensions.
- **`example-study/`** is a complete small study with real World Bank data, carried through every stage: idea memo, literature log, analysis plan, a `targets` pipeline, a Quarto paper, and submission documents. [Read the paper (PDF)](example-study/paper/manuscript.pdf).
- **`scripts/new-project.sh`** creates your own project with the same structure.

## Quick start

```bash
git clone https://github.com/RadwanX07/research-workflow-starter.git
cd research-workflow-starter

DRY_RUN=1 bash setup/setup.sh     # see what would be installed
bash setup/setup.sh               # install (asks for your password)

cd example-study
Rscript -e 'renv::restore()'      # exact package versions
Rscript -e 'targets::tar_make()'  # rebuild the whole analysis and the paper
```

Start your own project:

```bash
bash scripts/new-project.sh my-study      # creates ~/Documents/Research/my-study
```

## The workflow

| # | Stage | Output | Tools |
|---|---|---|---|
| 1 | Find the idea | One-page idea memo | arXiv listings, Google Scholar alerts, Obsidian |
| 2 | Read the literature | Search log, literature matrix, Zotero collection | Google Scholar, Semantic Scholar, ResearchRabbit, Elicit, Zotero + Better BibTeX |
| 3 | Question and design | Analysis plan (preregistration) committed before analysis | `pwr`, OSF |
| 4 | Get the data | Frozen raw data with provenance | R, Git |
| 5 | Analyse | Pipeline that rebuilds every result from raw data | `targets`, `renv`, tidyverse, `sandwich` |
| 6 | Write | Paper where every number comes from code | Quarto (→ Typst or LaTeX), Zotero |
| 7 | Internal review | Supervisor and peer feedback; fresh-clone rebuild | Git |
| 8 | Preprint | arXiv / OSF preprint; code and data on Zenodo with a DOI | arXiv, Zenodo |
| 9 | Choose a venue | Ranked list of 3–4 journals or conferences | Scimago, Web of Science list, DOAJ, Think. Check. Submit. |
| 10 | Submit | Cover letter, statements, AI-use declaration | `submission/` templates |
| 11 | Peer review | Point-by-point response letter | `submission/response-to-reviewers.md` |
| 12 | After acceptance | Open-access version, talk or explainer, next question | |

## What `setup.sh` installs

| Tool | Why |
|---|---|
| R, `gcc-fortran` | Analysis. Fortran is needed to compile packages such as `lmtest`, `igraph`, `glmnet` on Linux |
| R packages | tidyverse, here, janitor, ggrepel, jsonlite, httr2, renv, targets, tarchetypes, quarto, knitr, rmarkdown, broom, sandwich, lmtest, pwr |
| Quarto | Reports and papers from code (AUR or official package; falls back to the copy inside RStudio) |
| TeX Live, latexmk, biber | For journals that need LaTeX |
| Typst | Fast modern typesetting (Quarto can output Typst directly) |
| Zotero + Better BibTeX `.xpi` | References that export to `.bib` automatically |
| Git, GitHub CLI | Version control and publishing |
| Python, uv | If parts of a project are in Python |
| VS Code extensions | LaTeX Workshop, Tinymist (Typst), Quarto, R |

Supported: **CachyOS / Arch / EndeavourOS / Manjaro** (tested), Fedora, Debian and Ubuntu (same package lists, not yet tested on a real install; run with `DRY_RUN=1` first). GitHub downloads still work when GitHub's anonymous rate limit is reached.

## Licence

Code and templates: MIT (see `LICENSE`). Example data: World Bank, CC BY 4.0.
