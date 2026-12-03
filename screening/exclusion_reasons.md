# Screening guide and exclusion codes

## Columns in `screening_log.csv`
| Column | Values |
|--------|--------|
| `stage` | `TA` (title/abstract) or `FT` (full text) |
| `reviewer1_decision`, `reviewer2_decision` | `include`, `exclude`, `maybe` |
| `conflict` | `yes` / `no` |
| `final_decision` | `include` / `exclude` |
| `exclusion_code` | Code from the table below (required for full-text exclusions) |

At title/abstract stage, `maybe` is treated as `include` (move to full text).

## Exclusion codes
Apply in order — record the **first** code that applies. Adapt to your protocol before screening.

| Code | Reason |
|------|--------|
| E1 | Wrong population |
| E2 | Wrong intervention / exposure |
| E3 | Wrong comparator |
| E4 | Wrong or no relevant outcome |
| E5 | Wrong study design (e.g. case report, review, editorial) |
| E6 | Duplicate or overlapping cohort (keep the most complete report) |
| E7 | Conference abstract only / insufficient data |
| E8 | Full text not retrievable |
| E9 | Language (only if restricted in protocol) |

## Agreement
Report Cohen's κ for each stage:

| Stage | Records | Agreement (%) | κ |
|-------|---------|---------------|---|
| Title/abstract | | | |
| Full text | | | |
