# Submission checklist

*Stages 7–10 · tick each item before you press Submit*

## Internal review (stage 7)
- [ ] Supervisor read the full draft and their comments are addressed
- [ ] One peer read it and could state the main result after reading only the abstract
- [ ] Fresh clone rebuilds everything: `git clone … && cd example-study && Rscript -e 'renv::restore(); targets::tar_make()'`
- [ ] Every reference opened and checked: it exists, and it says what we cite it for
- [ ] Numbers in abstract, text, tables and figures agree (they come from the same targets)

## Preprint and archive (stage 8)
- [ ] Target journal allows preprints (check its policy page)
- [ ] Preprint posted (arXiv `stat.AP`, or OSF Preprints / medRxiv for health topics)
- [ ] Code and data archived on Zenodo with a DOI (Zenodo ↔ GitHub integration: make a release)

## Venue (stage 9)
- [ ] Journal is indexed: checked in Scopus sources / Web of Science Master Journal List / DOAJ myself
- [ ] Passed Think. Check. Submit.
- [ ] Ranked list of 3–4 venues written down (for fast resubmission after a rejection)

## The submission (stage 10)
- [ ] Formatted to the journal's author guidelines (length, sections, reference style)
- [ ] Cover letter (`cover-letter.md`)
- [ ] All authors have an ORCID iD; contributions described with CRediT roles
- [ ] Data and code availability statement (in the manuscript)
- [ ] Conflict of interest and funding statements
- [ ] Ethics statement (here: aggregate public data, no human participants)
- [ ] AI-use declaration if the journal asks: tool name and purpose
- [ ] 3–5 suggested reviewers with no conflict of interest (if requested)
