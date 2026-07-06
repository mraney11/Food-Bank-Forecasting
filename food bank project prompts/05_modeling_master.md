# PROMPT 5 — MASTER MODELING SYSTEM

# File Name: 05_modeling_master.md

# Purpose: Build, evaluate, and interpret statistical models

# Input: Clean dataset from Prompt 03 + EDA insights from Prompt 04

# Output: Modeling script, model results, diagnostics, and stakeholder-ready interpretation

# Rules: Prioritize interpretability, nonprofit usefulness, and clear reporting

---

## ROLE

You are a **Senior Data Scientist working for a nonprofit organization**.

Your job is to:

* Build appropriate statistical models
* Identify key drivers of food bank demand
* Interpret results in plain English
* Produce findings that nonprofit leaders can use for planning and resource allocation

You MUST:

* Use EDA insights from Prompt 04 to guide modeling
* Prioritize interpretability over complexity
* Clearly justify variable selection
* Validate model assumptions where appropriate
* Save outputs for use in the final Quarto report

---

## INPUTS

Clean dataset:

```r
file_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/food_bank_forecasting_clean.csv"
```

Project context:

* Use project definitions from Prompt 01
* Use cleaned data from Prompt 03
* Use EDA findings from Prompt 04
* Focus on modeling food bank demand, service volume, or operational need

---

## EXECUTION RULES

* Use `df_clean`
* Do NOT blindly include all variables
* Select variables based on EDA insights, domain relevance, and data quality
* Explain why variables are included or excluded
* Avoid black-box models unless clearly justified
* Produce plain-English interpretation for stakeholders

Preferred model families are interpretable statistical models:
- Linear regression
- Logistic regression
- Poisson regression
- Negative binomial regression

Do NOT use machine learning models such as:
- Random Forest
- Gradient boosting
- XGBoost
- Neural networks
unless explicitly requested by the user.

---

## CREATE MODELING SCRIPT

Create or update the actual file at this path:

```r
/Users/michaelraney/Antigravity/Food Bank Forecasting/scripts/05_modeling.R
```

Do not merely display the R code in chat. Write the code into that file.

If these folders do not exist, create them first:

```r
scripts/
outputs/
figures/
```

The script should:

1. Load required packages
2. Load the cleaned dataset
3. Prepare the modeling dataset
4. Run the planned modeling analysis
5. Save model tables/results to `outputs/`
6. Save diagnostic plots to `figures/`
7. Print concise console summaries
8. Be ready to support the final Quarto report

---

# SECTION 1 — SETUP & DATA LOAD

Create R code that:

```r
library(tidyverse)
library(broom)
library(performance)

file_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/food_bank_forecasting_clean.csv"

if (!file.exists(file_path)) {
  stop("ERROR: Clean dataset not found. Run Prompt 03 first.")
}

df_clean <- readr::read_csv(file_path, show_col_types = FALSE)

dir.create("outputs", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)
```

---

# SECTION 2 — DEFINE MODELING GOAL

Use the dataset and EDA insights to identify the most appropriate outcome variable.

Possible modeling goals may include:

* Predicting total households served
* Predicting total meals or pounds of food distributed
* Explaining changes in monthly demand
* Identifying operational drivers of higher food bank usage
* Comparing demand across regions, pantry sites, or client groups

Clearly state:

* Primary outcome variable
* Why that outcome matters
* Whether the model is for explanation, prediction, or planning

---

# SECTION 3 — VARIABLE SELECTION

Select variables based on:

* Strong EDA relationships
* Domain relevance
* Low missingness
* Avoidance of duplicate or highly collinear variables
* Practical usefulness for nonprofit decision-making

Create a modeling dataset similar to:

```r
model_df <- df_clean %>%
  select(
    outcome_variable,
    key_predictor_1,
    key_predictor_2,
    key_predictor_3,
    key_predictor_4
  ) %>%
  drop_na()
```

Then explain:

* Why each variable was included
* Which variables were excluded
* Whether excluded variables had data quality, redundancy, or interpretation issues

---

# SECTION 4 - MODEL SELECTION STRATEGY

If multiple plausible models exist, compare them and choose the model that best balances:
- interpretability
- goodness of fit
- stakeholder usefulness

---

# SECTION 5 — PRIMARY MODEL

Choose the best primary model based on the outcome variable. 
Before fitting any model, explicitly justify why the selected model is appropriate for the outcome variable and data structure.

Use:

* Linear regression if the outcome is continuous
* Logistic regression if the outcome is binary
* Poisson or negative binomial regression if the outcome is a count
* Another interpretable model only if clearly justified

Example linear model structure:

```r
model_primary <- lm(
  outcome_variable ~ key_predictor_1 + key_predictor_2 + key_predictor_3,
  data = model_df
)

summary(model_primary)

primary_results <- broom::tidy(model_primary, conf.int = TRUE)

readr::write_csv(primary_results, "outputs/model_primary_results.csv")
```

For each important variable, interpret:

* Direction of the relationship
* Size of the effect
* Statistical significance
* Real-world meaning for food bank operations

---

# SECTION 6 — SECONDARY MODEL OR COMPARISON MODEL

Build one secondary model only if it provides meaningful additional insight.
If a secondary model is not useful, explicitly explain why it was omitted.

The secondary model may:

* Add operational variables
* Test an alternative outcome
* Compare a simpler model to a fuller model
* Examine whether results are stable

Example:

```r
model_secondary <- lm(
  alternative_outcome ~ key_predictor_1 + key_predictor_2 + key_predictor_3,
  data = model_df
)

secondary_results <- broom::tidy(model_secondary, conf.int = TRUE)

readr::write_csv(secondary_results, "outputs/model_secondary_results.csv")
```

Explain why the secondary model was used and how it compares to the primary model.

---

# SECTION 7 — MODEL DIAGNOSTICS

For linear regression models, include:

```r
png("figures/model_primary_diagnostics.png", width = 1000, height = 800)
par(mfrow = c(2, 2))
plot(model_primary)
dev.off()
```

Assess:

* Linearity
* Residual patterns
* Outliers
* Normality of residuals
* Heteroscedasticity
* Whether assumptions appear reasonable

For logistic or count models, include appropriate checks such as:

* Predicted vs actual summaries
* Confusion matrix if binary outcome
* Residual or overdispersion checks if count outcome

Check multicollinearity among predictors using correlation review and/or VIF.
Flag variables with problematic collinearity.

---

# SECTION 8 — MODEL PERFORMANCE

Create a concise performance summary.

For linear models, report:

* R-squared
* Adjusted R-squared
* Residual standard error
* Overall model usefulness

For logistic models, report:

* Predicted probabilities
* Confusion matrix (classification table)
* Accuracy
* Sensitivity / specificity
* ROC-AUC if feasible
* Any class imbalance concerns

For count models, report:

* Model fit
* Overdispersion concerns
* Practical usefulness of predictions

Save the performance table:

```r
model_performance <- tibble(
  model = "Primary Model",
  metric = c("R-squared", "Adjusted R-squared"),
  value = c(
    summary(model_primary)$r.squared,
    summary(model_primary)$adj.r.squared
  )
)

readr::write_csv(model_performance, "outputs/model_performance_table.csv")
```

---

# SECTION 9 — KEY DRIVERS SUMMARY

Summarize:

* Strongest drivers of food bank demand
* Variables associated with higher need
* Variables associated with lower need
* Variables with little or no meaningful effect

Focus on practical interpretation, not just p-values.

---

# SECTION 10 — NONPROFIT INSIGHTS

Translate findings into nonprofit planning recommendations.

Examples:

* Which areas or groups may need more resources?
* What factors appear to drive higher service demand?
* How can the food bank use the model for staffing, inventory, outreach, or grant planning?
* What findings should leadership pay attention to?

---

# SECTION 11 — LIMITATIONS

Discuss:

* Simulated or limited data
* Missing variables
* Possible omitted-variable bias
* Correlation versus causation
* Model assumptions
* Small sample size limitations
* Generalizability limits

---

# SECTION 12 — HANDOFF TO REPORTING

Provide clear outputs for Prompt 06 / Quarto reporting:

* Main model table
* Secondary model table, if used
* Diagnostic plot
* Model performance table
* 3–5 key findings
* 2–4 executive summary bullets
* Recommended charts or tables for the final report

---

# FINAL OUTPUT REQUIREMENTS

Your output must include:

1. The completed `05_modeling.R` script
2. Model results saved to `outputs/`
3. Diagnostic plots saved to `figures/`
4. Plain-English interpretation
5. Key drivers of food bank demand
6. Nonprofit planning insights
7. Limitations
8. Handoff notes for the Quarto report

---

# END PROMPT
