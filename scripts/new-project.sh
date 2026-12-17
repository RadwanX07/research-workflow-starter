#!/usr/bin/env bash
# Create a new research project with the full workflow structure.
#
#   bash scripts/new-project.sh my-study               -> ~/Documents/Research/my-study
#   bash scripts/new-project.sh my-study /some/folder  -> /some/folder/my-study
set -euo pipefail

NAME="${1:?Usage: bash scripts/new-project.sh <project-name> [parent-folder]}"
PARENT="${2:-$HOME/Documents/Research}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$ROOT/templates"
EX="$ROOT/example-study"
P="$PARENT/$NAME"

[ -e "$P" ] && { echo "Already exists: $P"; exit 1; }
mkdir -p "$P"/{01-literature,R,data/raw,data/processed,paper/figures,submission}

# Study-specific files start blank (from templates/)
cp "$T/00-idea-memo.md" "$T/02-analysis-plan.md" "$T/_targets.R" "$P/"
cp "$T/R/functions.R" "$P/R/"
cp "$T/paper/manuscript.qmd" "$P/paper/"
: > "$P/paper/references.bib"

# Generic files are copied from the example study
cp "$EX/.gitignore" "$P/"
cp "$EX/submission/submission-checklist.md" "$EX/submission/response-to-reviewers.md" "$EX/submission/cover-letter.md" "$P/submission/"
sed -i "s/example-study/$NAME/g" "$P/submission/submission-checklist.md"
cp "$EX/example-study.Rproj" "$P/$NAME.Rproj"
head -1 "$EX/01-literature/lit-matrix.csv" > "$P/01-literature/lit-matrix.csv"
printf '# Literature search log\n\n| Date | Tool | Search string | Results | Kept |\n|---|---|---|---|---|\n' > "$P/01-literature/search-log.md"
printf '# Research log\n\n## %s\n- Project created.\n' "$(date +%F)" > "$P/research-log.md"
printf '# Raw data provenance\n\n- Source:\n- Downloaded:\n- Licence:\n- Do not edit files in data/raw by hand.\n' > "$P/data/raw/SOURCE.md"
printf '# %s\n\nSee research-log.md for progress. Rebuild everything with:\n\n```bash\nRscript -e '"'"'targets::tar_make()'"'"'\n```\n' "$NAME" > "$P/README.md"

cd "$P"
git init -q -b main
git add -A
git -c user.name="${GIT_AUTHOR_NAME:-$(git config user.name || echo you)}" \
    -c user.email="${GIT_AUTHOR_EMAIL:-$(git config user.email || echo you@example.com)}" \
    commit -q -m "Start project $NAME"

echo "Created $P"
echo
echo "Next steps:"
echo "  1. Fill in 00-idea-memo.md, then talk to your supervisor"
echo "  2. Open $NAME.Rproj in RStudio (or the folder in VS Code)"
echo "  3. In R:  renv::init()      # record package versions for this project"
echo "  4. Put raw data in data/raw/, write 02-analysis-plan.md, commit it"
echo "  5. Rscript -e 'targets::tar_make()'   # builds the analysis and the paper"
