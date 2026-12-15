# School early-warning model

**Status: working prototype on synthetic data. It has not been run on real school records.**

## Question
Can routine school data (prior-term score, attendance, continuous assessment, assignment completion) flag students at risk of falling behind, early enough to help them?

## Data
800 simulated students in two cohorts of 400, created by `R/01_make_data.R`. No real student or school data is in this repository. "Struggled" means an end-of-term average below 40.

## Method
- Logistic regression, trained on the 2024 cohort and tested on the 2025 cohort.
- Compared with a simple baseline: prior-term score only.
- Assumes the school can support 20% of students, so the 80 highest-risk students are flagged.

## Results (synthetic test cohort)

| Model | Recall | Precision | AUC |
|---|---|---|---|
| Prior score only | 0.43 | 0.75 | 0.808 |
| All four indicators | 0.48 | 0.85 | 0.875 |

141 of 400 students struggled, so flagging 80 can reach at most 57% of them.

 ![Calibration plot](output/calibration.png)

**How to read this:** the data were simulated so that attendance and assignments affect the outcome. The improvement over the baseline shows that the pipeline works. It is not evidence about real Tanzanian students.

## Run it
From the project folder:

    Rscript R/01_make_data.R
    Rscript R/02_model.R

Base R only, no packages needed.

## Next steps
1. Get written permission to use anonymised school records.
2. Re-run on real data and check performance by sex and class stream.
3. Check calibration and choose the flagging share with teachers.
4. Test whether acting on the flags improves results: see [evaluation design](docs/evaluation_design.md).
