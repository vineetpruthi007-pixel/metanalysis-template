# Data dictionary

Two extraction files:

- **`study_characteristics.csv`** — one row per study.
- **`extraction_data.csv`** — one row per study × outcome × timepoint. This is the file
  `analysis/meta_analysis.R` reads.

Extract in duplicate (one copy per reviewer, e.g. `extraction_data_R1.csv`, `extraction_data_R2.csv`),
reconcile, then save the agreed version as `extraction_data.csv`.

## `study_characteristics.csv`
| Column | Description | Example |
|--------|-------------|---------|
| `study_id` | `FirstAuthorYear` (add a/b for duplicates) | `Smith2021` |
| `first_author` | Surname of first author | `Smith` |
| `year` | Publication year | `2021` |
| `doi` | DOI without the `https://doi.org/` prefix | `10.1000/xyz123` |
| `country` | Country/countries of recruitment | `UK` |
| `design` | `RCT`, `prospective cohort`, `retrospective cohort`, `case-control`, … | `RCT` |
| `setting` | Single/multicentre, care setting | `multicentre, tertiary` |
| `recruitment_period` | `YYYY–YYYY` | `2015–2018` |
| `n_total`, `n_intervention`, `n_control` | Participants analysed | `200`, `100`, `100` |
| `age_mean`, `age_sd` | Age in years (convert median/IQR if needed and note it) | `72.4`, `8.1` |
| `female_pct` | % female | `68` |
| `intervention`, `comparator` | Short description | |
| `follow_up` | Length of follow-up | `12 months` |
| `funding`, `conflicts_of_interest` | As reported | |
| `extractor` | Reviewer initials | |

## `extraction_data.csv`
| Column | Description |
|--------|-------------|
| `study_id`, `first_author`, `year` | Must match `study_characteristics.csv` |
| `outcome` | Short, consistent outcome name — every row with the same name is pooled together (e.g. `mortality_30d`) |
| `outcome_type` | `binary` or `continuous` |
| `timepoint` | Time of measurement (e.g. `30 days`) |
| `events_int`, `n_int` | Binary: events and total in intervention/exposed group |
| `events_ctrl`, `n_ctrl` | Binary: events and total in control/unexposed group |
| `mean_int`, `sd_int` | Continuous: mean and SD, intervention group (`n_int` = group size) |
| `mean_ctrl`, `sd_ctrl` | Continuous: mean and SD, control group (`n_ctrl` = group size) |
| `subgroup` | Optional label for pre-specified subgroup analysis |
| `rob_overall` | `low`, `some concerns`, `high` (from `risk_of_bias/`) — used for sensitivity analysis |
| `source_location` | Where in the paper the data came from (e.g. `Table 2`, `Fig 3`) |
| `extractor` | Reviewer initials |
| `notes` | Conversions, imputations, author contact |

Leave cells **empty** (not `0` or `NA`) when data are not reported.

## Converting reported statistics
- Median/IQR or range → mean/SD: Wan et al. 2014 (*BMC Med Res Methodol* 14:135) or Luo et al. 2018 / Shi et al. 2020 methods. Record the method in `notes`.
- SE → SD: `SD = SE × √n`.
- 95% CI → SD (large samples): `SD = √n × (upper − lower) / 3.92`.
- Combining two arms into one group: Cochrane Handbook Table 6.5.a.
