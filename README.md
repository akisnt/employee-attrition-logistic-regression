# Employee Attrition: Logistic Regression for Turnover Drivers

A statistical analysis in **R** of what drives employees to leave a company, based on 1,470 employee records.

The goal is **inference rather than prediction**: instead of building the most accurate classifier, the project looks for the factors that significantly separate employees who stay from those who leave, and quantifies their effect with odds ratios, so that the results can support evidence-based retention and exit-plan decisions.

This is the 1st project for the course *Statistics for Business Analytics II* (MSc in Business Analytics, Athens University of Economics and Business). The full report is in [`report/Project_I_Report.pdf`](report/Project_I_Report.pdf).

## Key results

| | |
|---|---|
| Dataset | 1,470 employees, 28 variables |
| Target | `Left`: whether the employee left the company (237 left, about 16%) |
| Method | Logistic regression with AIC, BIC and LASSO model selection |
| Final model | BIC-selected logistic regression |
| Main drivers of leaving | Overtime, business travel, number of previous employers, time since last promotion, commute distance |
| Main protective factors | Job involvement, environment satisfaction, stock options, income, total working experience |

### Model selection

Four candidate models were compared. Since the aim is inference, BIC and the overdispersion ratio were weighted more than AIC and pseudo R².

| Model | AIC | BIC | Pseudo R² | Overdispersion ratio |
|---|---|---|---|---|
| Base model (all predictors, no `Department`) | 936.30 | 1206.24 | 0.358 | 0.588 |
| AIC (stepwise) | **921.57** | 1138.58 | 0.353 | 0.588 |
| **BIC (stepwise), selected** | 955.26 | **1092.88** | 0.304 | **0.626** |
| LASSO (`lambda.1se`) | 930.82 | 1142.54 | 0.345 | 0.595 |

The BIC model is the most parsimonious, which suits an inference goal. It is also clearly more compact: it drops 12 predictors from the base model, including `Education`, `Gender`, `Age`, `MaritalStatus` and `WorkLifeBalance`. Wald tests confirmed that the grouped predictors `JobRole` and `JobLevel` are jointly significant (p < 0.001), so they stay in the model.

### What drives employee turnover

Odds ratios (OR) from the final model. An OR above 1 means higher odds of leaving, and an OR below 1 means lower odds.

**Higher odds of leaving**

| Factor | Compared with | OR |
|---|---|---|
| Works overtime | No overtime | **6.05** |
| Travels frequently for business | Does not travel | **5.88** |
| Travels rarely for business | Does not travel | 2.81 |
| Worked at 5 to 6 previous companies | 0 to 1 previous companies | 3.78 |
| Worked at 7 or more previous companies | 0 to 1 previous companies | 3.60 |
| Sales role | Healthcare representative | 2.86 |
| Each additional year since last promotion | | 1.11 (about +10.6% odds) |
| Each additional unit of distance from home | | 1.048 (about +4.8% odds) |

**Lower odds of leaving**

| Factor | Compared with | OR |
|---|---|---|
| Very high job involvement | Low job involvement | **0.12** |
| High job involvement | Low job involvement | 0.22 |
| Very high environment satisfaction | Low environment satisfaction | 0.28 |
| Stock option level 2 | No stock options | 0.24 |
| Stock option level 1 | No stock options | 0.30 |
| Mid job level | Junior job level | 0.35 |
| Each additional year of total work experience | | 0.93 (about -7.2% odds) |
| 10% higher monthly income | | about 0.90 (about -10% odds) |

Overtime stands out as the single strongest driver, with more than six times the odds of leaving. All odds ratios come with 95% confidence intervals in the full report (Table 14).

## Data

`data/companydataset.csv` contains one row per employee, with 28 columns: 8 text variables and 20 numeric ones. It is based on the fictional [IBM HR Analytics Employee Attrition & Performance](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset) dataset created by IBM data scientists and published on Kaggle. The version used here has fewer columns and some renamed variables (for example `Left` for the attrition flag).

| Group | Variables |
|---|---|
| Target | `Left` |
| Demographics | `Age`, `Gender`, `MaritalStatus`, `Education`, `EducationField` |
| Job | `Department`, `JobRole`, `JobLevel`, `BusinessTravel`, `OverTime`, `StockOptionLevel` |
| Pay and promotion | `MonthlyIncome`, `HourlyRate`, `AnnualSalaryIncrease`, `PerformanceRating`, `YearsSinceLastPromotion` |
| Tenure and experience | `TotalWorkingYears`, `YearsAtCompany`, `YearsInCurrentRole`, `YearsWithCurrManager`, `NumCompaniesWorked` |
| Satisfaction and conditions | `EnvironmentSatisfaction`, `JobSatisfaction`, `JobInvolvement`, `WorkLifeBalance`, `DistanceFromHome`, `TrainingTimesLastYear` |

There are no missing values. The file has an empty, unnamed column that R reads as `X`, which is removed during preprocessing.

## Methodology

**1. Preprocessing**

- Categorical variables are converted to factors with readable labels (for example `Low`, `Medium`, `High`, `Very High`), and integer variables to numeric.
- `NumCompaniesWorked` and `TrainingTimesLastYear` are binned into categories (`0-1`, `2-4`, `5-6`, `7+` and `Low`, `Medium`, `High`).
- To reduce degrees of freedom and improve interpretability, `JobRole` is grouped into four functional categories (R&D, Sales, Management, HR) and `JobLevel` into three (Junior, Mid, Senior).
- `MonthlyIncome` is log-transformed to reduce skewness and outlier influence, so its effect reads as a proportional change in income.

**2. Exploratory analysis**

- Descriptive statistics and density plots: most numeric variables are right-skewed.
- Lilliefors normality tests reject normality for all numeric variables, so correlations are measured with **Spearman's rank correlation** instead of Pearson's.
- The tenure variables `YearsAtCompany`, `YearsInCurrentRole` and `YearsWithCurrManager` are strongly correlated (above 0.7). `YearsAtCompany` was kept because it separates leavers and stayers best, and the other two were removed.
- Stacked bar plots against the target show higher turnover among frequent travellers, overtime workers, single employees, junior staff, and those with low involvement or poor work-life balance.

**3. Model selection**

- Multicollinearity check with the adjusted generalized variance inflation factor (threshold 3.16). `Department` is almost identical to `JobRole` and is removed, leaving the base model.
- Stepwise **AIC** and **BIC** selection, and **LASSO** with cross-validation and the `lambda.1se` rule, followed by a refit as a standard logistic regression.
- Comparison of the four models with AIC, BIC, pseudo R² and the overdispersion ratio, then likelihood ratio tests between the nested models.
- Hosmer-Lemeshow goodness-of-fit test on the final model, and Wald tests for the grouped predictors.

**4. Interpretation** of the final model through odds ratios and their confidence intervals.

## Limitations

- The results describe **associations in this dataset**, not proven causes of leaving.
- The Hosmer-Lemeshow test is significant (X² = 33.9, df = 8, p < 0.001), so calibration is not perfect. The test is sensitive to large samples, but it is a reminder that the model is built for explanation and not for scoring individual employees.
- The BIC model fits significantly worse than the base model in a likelihood ratio test (p < 0.001). It was still chosen on purpose, for parsimony and a clearer interpretation.
- Several `JobRole` categories (HR, Management, R&D) and the Senior job level are not individually significant compared with their reference groups, so conclusions about them should be cautious.
- The model is not evaluated on a held-out test set, because prediction is not the objective.

## Repository structure

```
.
├── code/
│   └── employee_attrition_analysis.R   # full analysis, from preprocessing to interpretation
├── data/
│   └── companydataset.csv
└── report/
    └── Project_I_Report.pdf            # full report with tables and figures
```

## How to run

1. Install [R](https://cran.r-project.org/) and optionally RStudio.
2. Clone or download this repository.
3. Set the working directory to the **repository root** (in RStudio: *Session → Set Working Directory → Choose Directory*). The script reads the data with the relative path `data/companydataset.csv`.
4. Run `code/employee_attrition_analysis.R`.

Packages used: `psych`, `nortest`, `corrplot`, `car`, `glmnet`, `ResourceSelection`, `aod`. Install any that are missing with `install.packages()`.

## Sources

- Dataset: IBM HR Analytics Employee Attrition & Performance (fictional data created by IBM data scientists), Kaggle, [pavansubhasht/ibm-hr-analytics-attrition-dataset](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset). A modified version was provided for the course.

## License

The data in `data/companydataset.csv` is derived from a dataset published under the Open Data Commons [Database Contents License (DbCL) v1.0](https://opendatacommons.org/licenses/dbcl/1-0/), which requires compliance with the [Open Database License (ODbL) v1.0](https://opendatacommons.org/licenses/odbl/1-0/). Please attribute the original source as listed above and keep the same terms if you redistribute the data. This repository does not add a separate license for the code yet.

## Author

Apostolos Georgios Ntouros, [GitHub: akisnt](https://github.com/akisnt)
