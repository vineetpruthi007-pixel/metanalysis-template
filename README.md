# Systematic Review & Meta-Analysis Template

A reusable project skeleton for a PRISMA 2020–compliant systematic review and meta-analysis.
Copy this repository for each new review and fill in the templates in order.

## Workflow

| Step | Folder | What you do | Key files |
|------|--------|-------------|-----------|
| 1. Protocol | `protocol/` | Define the question (PICO), eligibility criteria and planned analyses; register on PROSPERO / OSF | `protocol.md` |
| 2. Search | `search/` | Document database search strings, dates and hit counts; save raw exports | `search_strategy.md`, `exports/` |
| 3. Screening | `screening/` | Title/abstract, then full-text screening by two independent reviewers | `screening_log.csv`, `exclusion_reasons.md` |
| 4. Extraction | `extraction/` | Extract study characteristics and outcome data in duplicate | `extraction_data.csv`, `data_dictionary.md` |
| 5. Risk of bias | `risk_of_bias/` | RoB 2 (RCTs), ROBINS-I or Newcastle–Ottawa (observational) | `rob_assessment.csv` |
| 6. Analysis | `analysis/` | Pool effects, assess heterogeneity, sensitivity and publication bias | `meta_analysis.R`, `output/` |
| 7. Certainty | `grade/` | Rate certainty of evidence per outcome (GRADE) | `summary_of_findings.md` |
| 8. Write-up | `manuscript/` | Draft the paper and complete the PRISMA 2020 checklist | `manuscript.md`, `prisma_checklist.md` |

## Folder layout

```
protocol/            Protocol and registration details
search/              Search strategies; exports/ holds raw database exports (.ris, .nbib, .csv)
screening/           Screening log and exclusion reasons
extraction/          Extraction sheet and data dictionary
risk_of_bias/        Risk-of-bias assessments
analysis/            R scripts; output/ holds generated plots and tables
grade/               GRADE summary of findings
manuscript/          Manuscript draft and PRISMA checklist
fulltexts/           Full-text PDFs (git-ignored — do not commit copyrighted PDFs)
```

## Running the analysis

Requires R (≥ 4.2) and the `meta` package (≥ 7.0):

```r
install.packages("meta")
```

From the repository root:

```
Rscript analysis/meta_analysis.R
```

The script reads `extraction/extraction_data.csv`, runs a random-effects meta-analysis for each
outcome, and writes forest plots, funnel plots (when ≥ 10 studies), leave-one-out results and a
text summary to `analysis/output/`.

To try it before you have real data, run it on the made-up demo dataset:

```
Rscript analysis/meta_analysis.R analysis/example_data.csv
```

## Conventions

- **Study IDs**: `FirstAuthorYear` (e.g. `Smith2021`; add a letter for duplicates: `Smith2021a`).
- **Dual review**: record each reviewer's decision separately; resolve conflicts by discussion or a third reviewer, and log the resolution.
- **Dates**: ISO format `YYYY-MM-DD`.
- **Never edit raw exports** in `search/exports/`; derive cleaned files instead.

## Reporting standards

- PRISMA 2020 statement — <https://www.prisma-statement.org/>
- Cochrane Handbook for Systematic Reviews of Interventions — <https://training.cochrane.org/handbook>
- GRADE Handbook — <https://gdt.gradepro.org/app/handbook/handbook.html>
