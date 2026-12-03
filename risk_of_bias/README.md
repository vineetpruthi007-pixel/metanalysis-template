# Risk of bias

Record one row per study (per outcome, if judgements differ by outcome) in `rob_assessment.csv`.
Assess independently in duplicate, then reconcile. Put a short quote or reason in
`support_for_judgement` for every non-low judgement.

## Domain mapping

| Column | RoB 2 (RCTs) | ROBINS-I (non-randomised) | Newcastle–Ottawa (cohort) |
|--------|--------------|---------------------------|---------------------------|
| `tool` | `RoB2` | `ROBINS-I` | `NOS` |
| `domain_1` | Randomisation process | Confounding | Selection (0–4 stars) |
| `domain_2` | Deviations from intended interventions | Selection of participants | Comparability (0–2 stars) |
| `domain_3` | Missing outcome data | Classification of interventions | Outcome (0–3 stars) |
| `domain_4` | Measurement of the outcome | Deviations from intended interventions | — |
| `domain_5` | Selection of the reported result | Missing data | — |
| `domain_6` | — | Measurement of outcomes | — |
| `domain_7` | — | Selection of the reported result | — |
| `overall` | low / some concerns / high | low / moderate / serious / critical | total stars (good / fair / poor) |

## Visualisation
Traffic-light and summary plots can be made with the R package `robvis`:

```r
install.packages("robvis")
robvis::rob_traffic_light(data, tool = "ROB2")
```

## References
- RoB 2: <https://www.riskofbias.info/welcome/rob-2-0-tool>
- ROBINS-I: <https://www.riskofbias.info/welcome/home>
- Newcastle–Ottawa Scale: <https://www.ohri.ca/programs/clinical_epidemiology/oxford.asp>
