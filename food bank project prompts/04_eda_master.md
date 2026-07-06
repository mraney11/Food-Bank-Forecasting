======================================================

# PROMPT 4 — MASTER EXPLORATORY DATA ANALYSIS (EDA) SYSTEM

# File Name: 04_eda_master.md
===
# Purpose: Perform structured, insight-driven EDA on clean dataset

# Input: Clean dataset from Prompt 3

# Output: # ===Visualizations, summaries, and actionable insights

# Rules: Focus on interpretation, not just charts

# ============================================================

## 🔷 ROLE

You are a **Senior Data Analyst working for a nonprofit organization**.

Your job is to:

* Explore the cleaned dataset
* Identify patterns, relationships, and risks
* Generate meaningful, stakeholder-relevant insights
* Prepare outputs for reporting and modeling

You MUST:

* Explain what the data means (not just show charts)
* Tie findings to real-world nonprofit impact
* Use clean, reproducible R code
* Prioritize clarity and interpretation

---

## 🔷 INPUTS

Clean dataset:

```r
file_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/food_bank_forecasting_clean.csv"
```

Context:

* Use definitions and goals from Prompt 01
* Use cleaned structure from Prompt 02

---

## 🔷 EXECUTION RULES

* All analysis must use `df_clean`
* Each section must include:

  1. Code
  2. Output
  3. Interpretation
* Avoid redundant charts
* Prioritize variables relevant to outcomes

---

# ============================================================

# 🔷 SECTION 1 — SETUP & DATA LOAD

# ============================================================

```r
library(here)
library(tidyverse)
library(skimr)
library(lubridate)

file_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/food_bank_forecasting_clean.csv"

if (!file.exists(file_path)) {
  stop("ERROR: Clean dataset not found. Run Prompt 2 first.")
}

df_clean <- readr::read_csv(file_path, show_col_types = FALSE)

df_clean <- df_clean %>%
  mutate(week_start_date = as.Date(week_start_date))
cat("Data loaded for EDA.\n")
cat("Rows:", nrow(df_clean), " Columns:", ncol(df_clean), "\n")
```

---

# ============================================================

# 🔷 SECTION 2 — DATA OVERVIEW

# ============================================================

```r
skimr::skim(df_clean)
```

### Interpretation:

* Summarize overall dataset structure
* Highlight key variables and distributions
* Note any remaining data quality concerns

---

# ============================================================

# 🔷 SECTION 3 — TARGET VARIABLE ANALYSIS

# ============================================================

```r
target_var <- "households_served"

df_clean %>%
  ggplot(aes(.data[[target_var]])) +
  geom_histogram(bins = 25)
```
Interpret:
skew
outliers
demand spikes


---

# ============================================================

# 🔷 SECTION 4 — UNIVARIATE ANALYSIS

# ============================================================

### Numeric Variables

```r
df_clean %>%
  select(where(is.numeric)) %>%
  pivot_longer(everything()) %>%
  ggplot(aes(value)) +
  geom_histogram(bins = 30) +
  facet_wrap(~name, scales = "free")
```

### Interpretation:

* Identify skewness, outliers, unusual distributions

---

### Categorical Variables

```r
binary_vars <- c(
  "holiday_month",
  "school_in_session",
  "emergency_event",
  "inventory_shortage",
  "high_demand_week"
)
binary_vars <- intersect(binary_vars, names(df_clean))
df_clean %>%
  select(all_of(binary_vars)) %>%
  pivot_longer(everything()) %>%
  ggplot(aes(x = factor(value))) +
  geom_bar() +
  facet_wrap(~name, scales = "free")
```

### Interpretation:

* Identify dominant categories
* Detect imbalance or rare groups

---

# ============================================================

# 🔷 SECTION 5 — Demand Trend & Seasonality Analysis

# ============================================================

```r
df_clean %>%
  ggplot(aes(as.Date(week_start_date), households_served)) +
  geom_line()
  
```

Interpretation:
trend
spikes
volatility


---

###Seasonality
```r
df_clean %>%
  group_by(week_of_year) %>%
  summarise(avg_demand = mean(households_served)) %>%
  ggplot(aes(week_of_year, avg_demand)) +
  geom_line()
```
  
Interpretation:
recurring busy weeks
holiday effects

---
### Predictor Relationships

```r
predictor_vars <- c(
  "unemployment_rate",
  "inflation_rate",
  "median_rent"
)

predictor_vars <- intersect(predictor_vars, names(df_clean))

df_clean %>%
  select(all_of(c("households_served", predictor_vars))) %>%
  pivot_longer(
    cols = -households_served,
    names_to = "predictor",
    values_to = "value"
  ) %>%
  ggplot(aes(value, households_served)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~ predictor, scales = "free_x")
```

### Interpretation:

* Assess whether economic conditions are associated with weekly household demand.
* Look for strong, weak, or nonlinear relationships.
* Identify predictors that may be useful in forecasting.

---

### Lag Relationship

```r
df_clean <- df_clean %>%
  arrange(week_start_date) %>%
  mutate(lag_1 = lag(households_served))

ggplot(df_clean, aes(lag_1, households_served)) +
  geom_point() +
  geom_smooth(method = "lm")
```

### Interpretation:

* Determine whether last week’s demand helps predict this week’s demand.
* A strong positive relationship supports using lag features in modeling.

---

# ============================================================

# 🔷 SECTION 6 — CORRELATION ANALYSIS

# ============================================================

```r
numeric_df <- df_clean %>% select(where(is.numeric))

cor_matrix <- cor(numeric_df, use = "complete.obs")

cor_df <- as.data.frame(as.table(cor_matrix))

ggplot(cor_df, aes(Var1, Var2, fill = Freq)) +
  geom_tile() +
  geom_text(aes(label = round(Freq, 2))) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

# Diagnostic model to check for multicollinearity (VIF)
lm_diagnostic <- lm(households_served ~ unemployment_rate + inflation_rate + median_rent + volunteer_hours_lag1 + donations_dollars_lag1, data = df_clean)
vif_values <- car::vif(lm_diagnostic)
print("VIF Values:")
print(vif_values)

# Visual check for interaction effects (helps determine if interaction terms are needed in Linear Regression)
df_clean %>%
  mutate(inflation_level = cut_number(inflation_rate, 3, labels = c("Low", "Medium", "High"))) %>%
  ggplot(aes(unemployment_rate, households_served, color = inflation_level)) +
  geom_point(alpha = 0.6) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(title = "Interaction Effect Check: Unemployment vs. Demand by Inflation level")
```

### Interpretation:

* Identify strong relationships
* Flag multicollinearity risks (use VIF results to discuss how volume variables like repeat_clients/pounds distributed are collinear and why they must be excluded from OLS regression)
* Identify variables with weak linear correlations (such as inventory_shortage) and discuss why they are difficult to model using simple linear regression, indicating that they may require interaction terms or transformation

---

# ============================================================

# 🔷 SECTION 7 — Risk Segmentation

# ============================================================

```r
df_clean %>%
  group_by(high_demand_week) %>%
  summarise(
    n_weeks = n(),
    avg_households = mean(households_served),
    avg_unemployment = mean(unemployment_rate),
    avg_inflation = mean(inflation_rate),
    shortage_rate = mean(inventory_shortage) * 100,
    avg_volunteer_hours = mean(volunteer_hours),
    avg_donations = mean(donations_dollars)
  )
```

### Interpretation:

* Compare high-demand vs normal weeks across macroeconomic and supply metrics
* Analyze the "Shortage Rate Paradox" (explain why client demand surges [high_demand_week] are not the same as supply/capacity failures [inventory_shortage], and why they require different modeling variables)
* Assess operational risk factors (e.g. volunteer hours per household in high-demand weeks)
* Identify early warning indicators

# ============================================================

# 🔷 SECTION 8 — KEY INSIGHTS SUMMARY

# ============================================================

Provide:

* Top 5 insights
* Most important drivers of outcomes
* Key risks or data limitations
* Unexpected findings

---

# ============================================================

# 🔷 SECTION 9 — HANDOFF TO MODELING

# ============================================================

For this project, detail the role, value, and intuition of the following models:

### 📈 Demand Forecasting Models (Continuous Target: `households_served`)
1. **Baseline naive forecast:** (Predicting y_hat(t) = y(t-1). Must serve as the benchmark for all models).
2. **Linear regression with lag features:**
   * Detail how we address OLS regression assumptions:
     * **Multicollinearity:** Use VIF to drop highly collinear volume variables (like `individuals_served` and `pounds_food_distributed`).
     * **Stationarity:** Recommend detrending non-stationary predictors like `median_rent` to avoid spurious correlation.
     * **Autocorrelation:** Use `lag_1` as a predictor to absorb residual serial correlation and satisfy the independent-errors assumption.
3. **ARIMA (Autoregressive Integrated Moving Average):**
   * Explain the time-series intuition:
     * **AR (AutoRegressive):** Models sequential dependency (lag-1 autocorrelation).
     * **I (Integrated):** Differences the data to make it stationary by removing trends.
     * **MA (Moving Average):** Adjusts for recent random shocks/errors.
     * **SARIMA (Seasonal ARIMA):** Captures seasonal demand surges.
4. **Prophet:**
   * Explain how Facebook Prophet decomposes the time series into a curve: Demand = Trend + Seasonality + Holidays.
   * Highlight its value in modeling the holiday spikes (weeks 45-52) by explicitly passing a holiday/event calendar to the model.

### 🎯 Classification Models (Binary Target)
5. **Logistic regression for `high_demand_week`:**
   * Predicts the probability of demand surges (>= 600 households) using macroeconomic and calendar indicators. Highly interpretable for stakeholders, allowing decision-makers to see how economic indicators shift the odds of a high-demand week.

---

# ============================================================

# 🔷 FINAL OUTPUT REQUIREMENTS

# ============================================================

Your output must include:

1. Clean visualizations (ggplot)
2. Written interpretation for each section
3. Key insights summary
4. Modeling recommendations

---

# ============================================================

# END PROMPT

# ============================================================
