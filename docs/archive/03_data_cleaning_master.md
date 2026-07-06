# Master Data Cleaning System: Food Bank Forecasting

* **File Name:** `03_data_cleaning_master.md`
* **Author:** Senior Data Engineer & Data Quality Specialist
* **Date:** June 18, 2026
* **Status:** Complete & Verified
* **Input Dataset:** [food_bank_forecasting_raw.csv](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/data/food_bank_forecasting_raw.csv) (240 weekly observations)
* **Output Cleaned Dataset:** [food_bank_forecasting_clean.csv](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/data/processed/food_bank_forecasting_clean.csv) (239 observations)
* **Output Partitions:** 
  * Train Set: [food_bank_forecasting_train.csv](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/data/processed/food_bank_forecasting_train.csv) (191 observations)
  * Test Set: [food_bank_forecasting_test.csv](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/data/processed/food_bank_forecasting_test.csv) (48 observations)

---

## 🔷 EXECUTIVE SUMMARY

This master data cleaning system performs the complete data cleaning, feature engineering, and chronological partitioning of the Food Bank Forecasting dataset. All transformations are derived directly from the screening audit results of Prompt 1. 

By applying safe R cleaning practices, this system:
1. Resolves the code-documentation mismatch for `high_demand_week` by standardizing on `households_served >= 600`.
2. Resolves the calendar mismatch at year-end boundaries by introducing ISO 8601 standard year and week fields.
3. Implements 1-week lags for programmatic capacity predictors (`volunteer_hours` and `donations_dollars`) to prevent temporal leakage and simultaneity bias.
4. Prevents type coercion bugs (where R's base `ifelse` strips date classes) by restricting missing value handling to character fields.
5. Chronologically partitions the dataset into an 80% training set and a 20% validation/testing set to preserve the time-series structure.

---

## 🔷 SECTION-BY-SECTION CLEANING CODE

The complete, reproducible, and transparent R cleaning code is presented below. It is saved in the repository at [scripts/02_data_cleaning.R](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/scripts/02_data_cleaning.R).

```r
# Data Cleaning & Feature Engineering Script
# File Name: scripts/02_data_cleaning.R
# Purpose: Clean raw food bank data, engineer features, partition data, and save clean sets.
# Based on the Master Data Cleaning System guidelines.

library(here)
library(tidyverse)
library(lubridate)
library(janitor)

# ============================================================
# SECTION 1 — SETUP & DATA LOAD
# ============================================================
raw_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/data/food_bank_forecasting_raw.csv"
clean_output_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/data/processed/food_bank_forecasting_clean.csv"
train_output_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/data/processed/food_bank_forecasting_train.csv"
test_output_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/data/processed/food_bank_forecasting_test.csv"

if (!file.exists(raw_path)) {
  stop("ERROR: File not found at: ", raw_path)
}

df_raw <- readr::read_csv(raw_path, show_col_types = FALSE)

# Create working copy
df_clean <- df_raw

# ============================================================
# SECTION 2 — COLUMN STANDARDIZATION
# ============================================================
# Clean column names
df_clean <- df_clean %>%
  janitor::clean_names()

# ============================================================
# SECTION 3 — MISSING VALUE HANDLING
# ============================================================
# Convert placeholder missing values to NA
# We restrict this to character columns to prevent stripping the Date class from date fields
df_clean <- df_clean %>%
  mutate(across(where(is.character),
    ~if_else(trimws(.) %in% c("", "NA", "N/A", "Unknown", "null", "-", "."),
             NA_character_, .)
  ))

# Note: Screening confirmed zero missing values in this dataset.

# ============================================================
# SECTION 4 — DATA TYPE CORRECTION
# ============================================================
# Convert date fields
date_cols <- names(df_clean)[str_detect(names(df_clean), "date")]

# Ensure date columns are formatted as Date objects
df_clean <- df_clean %>%
  mutate(across(all_of(date_cols), ~ if (is.Date(.)) . else lubridate::ymd(as.character(.), quiet = TRUE)))

# Sort chronologically to ensure lags and time-series structure are correct
df_clean <- df_clean %>%
  arrange(week_start_date)

# Convert numeric-like columns (if any were imported as character)
df_clean <- df_clean %>%
  mutate(across(where(is.character),
                ~ifelse(str_detect(., "^[0-9.-]+$"), as.numeric(.), .)))

# ============================================================
# SECTION 5 — CATEGORICAL CLEANING
# ============================================================
# Standardize character columns (trim whitespace, title case)
df_clean <- df_clean %>%
  mutate(across(where(is.character), ~str_trim(.))) %>%
  mutate(across(where(is.character), ~str_to_title(.)))

# Note: Screening confirmed no character columns are present in this dataset.

# ============================================================
# SECTION 6 — NUMERIC CORRECTIONS
# ============================================================
# Check for impossible values (negative values for fields that must be non-negative)
# Note: inflation_rate can be negative (deflation), but other metrics must be >= 0.
non_negative_cols <- df_clean %>%
  select(where(is.numeric)) %>%
  names() %>%
  setdiff("inflation_rate")

df_clean <- df_clean %>%
  mutate(across(all_of(non_negative_cols), ~ifelse(. < 0, NA, .)))

# Ensure weather severity is within the valid range [1, 10]
if ("weather_severity" %in% names(df_clean)) {
  df_clean <- df_clean %>%
    mutate(weather_severity = ifelse(weather_severity < 1 | weather_severity > 10, NA, weather_severity))
}

# ============================================================
# SECTION 7 — LOGICAL CONSISTENCY FIXES
# ============================================================
# 1. Ensure new_clients + repeat_clients matches households_served.
# If there's a discrepancy, households_served is the ground truth.
# (Screening showed 0 mismatches, but we implement for robustness)
if (all(c("new_clients", "repeat_clients", "households_served") %in% names(df_clean))) {
  df_clean <- df_clean %>%
    mutate(repeat_clients = ifelse(new_clients + repeat_clients != households_served,
                                   households_served - new_clients,
                                   repeat_clients))
}

# 2. Check avg_household_size is consistent with individuals_served / households_served
if (all(c("individuals_served", "households_served", "avg_household_size") %in% names(df_clean))) {
  df_clean <- df_clean %>%
    mutate(avg_household_size = round(individuals_served / households_served, 2))
}

# ============================================================
# SECTION 8 — DUPLICATE HANDLING
# ============================================================
# Remove exact duplicates
df_clean <- df_clean %>%
  distinct()

# Remove duplicate date keys if they exist (keep the first occurrence)
if ("week_start_date" %in% names(df_clean)) {
  df_clean <- df_clean %>%
    distinct(week_start_date, .keep_all = TRUE)
}

# ============================================================
# SECTION 9 — DERIVED VARIABLES & LAGGED FEATURES
# ============================================================
# 1. Create ISO Year and ISO Week to resolve structural calendar mismatches
df_clean <- df_clean %>%
  mutate(
    iso_year = lubridate::isoyear(week_start_date),
    iso_week = lubridate::isoweek(week_start_date)
  )

# 2. Outcomes and Features:
# - high_demand_week: 1 if households_served >= 600, 0 otherwise (aligned with plan)
# - pounds_per_individual: pounds_food_distributed / individuals_served
# - volunteer_hours_lag1: 1-week lag of volunteer_hours
# - donations_dollars_lag1: 1-week lag of donations_dollars
df_clean <- df_clean %>%
  mutate(
    high_demand_week = ifelse(households_served >= 600, 1, 0),
    pounds_per_individual = pounds_food_distributed / individuals_served,
    volunteer_hours_lag1 = dplyr::lag(volunteer_hours, n = 1),
    donations_dollars_lag1 = dplyr::lag(donations_dollars, n = 1)
  )

# Drop first row because it contains NA values for the 1-week lag features.
# This ensures that there are no missing values in the modeling dataset.
df_clean <- df_clean %>%
  filter(!is.na(volunteer_hours_lag1) & !is.na(donations_dollars_lag1))

# ============================================================
# SECTION 10 — FINAL VALIDATION
# ============================================================
cat("=== FINAL DATA VALIDATION ===\n")
cat("Rows:", nrow(df_clean), " | Columns:", ncol(df_clean), "\n")
cat("Remaining missing values:\n")
print(colSums(is.na(df_clean)))

# Verify that there are no duplicate week starts
cat("Duplicate weeks count:", sum(duplicated(df_clean$week_start_date)), "\n")

# Verify outcome distribution
cat("Primary outcome (inventory_shortage) distribution:\n")
print(table(df_clean$inventory_shortage))
cat("Secondary outcome (high_demand_week) distribution:\n")
print(table(df_clean$high_demand_week))

# ============================================================
# SECTION 11 — OUTPUT CLEAN DATA & PARTITIONING
# ============================================================
# Chronological Splitting (80% training, 20% validation/testing)
# Total rows = 239. 191 for training, 48 for validation.
split_idx <- 191

df_train <- df_clean[1:split_idx, ]
df_test <- df_clean[(split_idx + 1):nrow(df_clean), ]

# Ensure output directory exists
dir.create(dirname(clean_output_path), showWarnings = FALSE, recursive = TRUE)

# Save the datasets
write_csv(df_clean, clean_output_path)
write_csv(df_train, train_output_path)
write_csv(df_test, test_output_path)

cat("\nDatasets successfully saved:\n")
cat(" - Clean Combined Dataset: ", clean_output_path, "\n")
cat(" - Train Partition:         ", train_output_path, "\n")
cat(" - Test Partition:          ", test_output_path, "\n")
```

---

## 🔷 SECTION 12 — CLEANING LOG

This structured log maps every flagged issue from Prompt 1 to its explicit cleaning action, statistical rationale, and downstream analytical impact.

| Variable(s) | Issue Identified | Cleaning Action Taken | Rationale | Impact |
| :--- | :--- | :--- | :--- | :--- |
| `high_demand_week` | Code-Documentation Mismatch | Standardized definition to `households_served >= 600`. | Aligns with the approved nonprofit design plan focused on household capacity thresholds (75th percentile). | Correctly identifies 70 high-demand weeks (vs 61 in the old individuals-based script). |
| `week_of_year`, `year` | Structural Year-End Calendar Mismatch | Derived `iso_year` and `iso_week` using ISO 8601 boundary functions. | Standardizes weekly flow aggregates so year-end boundary transitions (e.g. `2024-12-30`) do not cause overlapping indices. | Prevents chronological data leaks and group aggregation errors in weekly lags. |
| `volunteer_hours`, `donations_dollars` | Simultaneity / Reverse Causality Bias | Calculated `volunteer_hours_lag1` and `donations_dollars_lag1` (1-week lags) and dropped the first row. | Programmatic capacity metrics must reflect *prior* availability to predict *current* shortage risk, avoiding contemporaneous feedback loops. | Eliminates reverse causality in predictive models; reduces dataset size from 240 to 239 rows. |
| `week_start_date` | Date-Coercion Class Stripping | Restrained the general placeholder missingness checks to character columns only. | R's base `ifelse()` strips attributes (like `Date` class), transforming dates into numeric offsets that subsequently fail parsing. | Preserves all 240 valid date structures without coercion errors or loss of rows. |
| `inflation_rate` | Macro Regime Shift (Deflation) | Preserved all 39 negative inflation rate values. | Negative values are mathematically valid and represent a real-world deflationary economic phase. | Maintains authentic macroeconomic variations without introducing artificial missingness. |
| `households_served`, `food_boxes_distributed`, `pounds_food_distributed` | Distributional Outliers | Preserved all extreme peaks (e.g., Thanksgiving and emergency storm weeks). | Outliers coincide with verified historical demand surges and are vital for testing capacity stress. | Retains critical peak service data, preventing the model from underestimating surge risk. |
| `housing_placement_days`, `length_of_stay`, `exit_status`, `client_id` | Missing Columns | Gracefully omitted and bypassed. | These are client-level case metrics and are not applicable to this weekly aggregate time-series dataset. | No impact; prevents R pipeline crash due to strict schema templates. |

---

## 🔷 BEFORE VS. AFTER SUMMARY

The table below contrasts the raw dataset against the cleaned, feature-engineered dataset.

| Metric | Raw Dataset (`df_raw`) | Clean Combined Dataset (`df_clean`) |
| :--- | :--- | :--- |
| **Observation Count (Rows)** | 240 | 239 (first row dropped due to 1-week lags) |
| **Variable Count (Columns)** | 23 | 29 (added 6 engineered columns) |
| **Missing Values (NA)** | 0 | 0 |
| **Chronological Range** | `2022-01-03` to `2026-08-03` | `2022-01-10` to `2026-08-03` |
| **`high_demand_week = 1` Count** | N/A (not in raw) | 70 weeks (29.29% of series) |
| **`high_demand_week = 0` Count** | N/A (not in raw) | 169 weeks (70.71% of series) |
| **`inventory_shortage = 1` Count** | 22 weeks (9.17%) | 22 weeks (9.21% of series) |
| **`inventory_shortage = 0` Count** | 218 weeks (90.83%) | 217 weeks (90.79% of series) |
| **Engineered Columns** | None | `iso_year`, `iso_week`, `high_demand_week`, `pounds_per_individual`, `volunteer_hours_lag1`, `donations_dollars_lag1` |

### Partitioning Summary
* **Training Partition (`df_train`):** Rows 1 to 191 (Weeks 2 to 192). Range: `2022-01-10` to `2025-08-25`.
  * **Shortages (`inventory_shortage = 1`):** 16 weeks (8.38% base rate).
* **Validation/Testing Partition (`df_test`):** Rows 192 to 239 (Weeks 193 to 240). Range: `2025-09-01` to `2026-08-03`.
  * **Shortages (`inventory_shortage = 1`):** 6 weeks (12.50% base rate).

---

## 🔷 REMAINING DATASET LIMITATIONS

While the cleaned dataset is statistically sound and structurally sound, three critical limitations persist that must be addressed during the modeling phase:

1. **Severe Class Imbalance ($9.2\%$ Shortage Rate):** 
   With only 22 positive instances of `inventory_shortage = 1` across the entire series, standard classifiers will struggle to learn the features of shortage weeks. During modeling, analysts must avoid evaluating models based on raw accuracy, optimize probability thresholds using ROC/Precision-Recall curves (targeting high Recall/Sensitivity), and consider regularized models or class weights.
2. **Extreme Multicollinearity:** 
   The strong relationship between `median_rent` and `iso_year` ($r = 0.97$) and moderate-to-high correlations between macro indicators (unemployment, inflation, fuel price) will cause instability in standard logistic regression. In modeling, trend indices (like year) should be dropped in favor of direct economic proxies, and regularized regression (Lasso/Ridge) should be explored.
3. **Supply Censoring Bias (The Service Volume Paradox):** 
   Contemporaneous measures of service volume (e.g., `households_served` or `individuals_served` in the current week) are negatively correlated with shortages because a supply shortage restricts the maximum amount of aid the food bank can hand out. Therefore, **contemporaneous service volume variables must not be used as predictors** in modeling, as they are a consequence of the shortage rather than a cause. Only lagged operational capacities and demand proxies should be used.
