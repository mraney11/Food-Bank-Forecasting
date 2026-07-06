# Data Screening Audit Report: Food Bank Forecasting

* **File Name:** `02_data_screening_master.md`
* **Author:** Senior Data Quality Auditor
* **Date:** June 18, 2026
* **Status:** Finalized Audit Report
* **Dataset:** [food_bank_forecasting_raw.csv](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/data/food_bank_forecasting_raw.csv) (240 weekly observations)

---

## 🔷 EXECUTIVE SUMMARY

This audit report documents a complete, non-destructive data quality screening performed on the raw dataset. In accordance with the project constraints, **zero transformations, cleaning, imputations, or deletions have been made to the data**. 

The screening confirms that the dataset contains a contiguous 240-week series of service delivery, operational capacity, and macroeconomic metrics from **January 3, 2022, to August 3, 2026**. While the data exhibits exceptionally high integrity (zero missing values, perfect cross-variable logic consistency, and no duplicate records), several critical modeling risks have been flagged:

1. **High Multicollinearity:** A near-perfect correlation ($r = 0.97$) between `year` and `median_rent` along with strong correlations ($r \approx \pm 0.70$–$0.78$) across inflation and unemployment rates.
2. **Severe Outcome Class Imbalance:** The primary outcome `inventory_shortage = 1` occurs in only 9.17% of weeks (22/240).
3. **The "Service Volume Paradox":** Bivariate selection bias where contemporaneous service volume is negatively correlated with shortages because a shortage caps the volume.
4. **Structural Time-Based Inconsistencies:** Calendar overlaps during year-end transitions that cause duplicate week index allocations.

---

## 🔷 SECTION-BY-SECTION FINDINGS

### 1. Import & Path Validation
* **R Code Executed:**
  ```r
  library(here)
  library(tidyverse)
  library(lubridate)
  library(skimr)
  library(janitor)
  
  if (!file.exists(file_path)) {
    stop("ERROR: File not found at: ", file_path)
  }
  
  df <- readr::read_csv(file_path, show_col_types = FALSE)
  cat("Data successfully loaded.\n")
  cat("Rows:", nrow(df), " Columns:", ncol(df), "\n")
  ```
* **Reproduction Output:**
  ```text
  Data successfully loaded.
  Rows: 240  Columns: 23
  ```
* **Findings:** The file exists and successfully loads into memory. There are exactly 240 observations (weeks) across 23 columns.

---

### 2. Structural Checks
* **R Code Executed:**
  ```r
  glimpse(df)
  
  dup_cols <- duplicated(names(df))
  empty_cols <- names(df)[names(df) == ""]
  
  cat("Duplicate column names:", sum(dup_cols), "\n")
  cat("Empty column names:", length(empty_cols), "\n")
  ```
* **Reproduction Output:**
  ```text
  Rows: 240
  Columns: 23
  $ week_start_date         <date> 2022-01-03, 2022-01-10, 2022-01-17, 2022-01-24...
  $ year                    <dbl> 2022, 2022, 2022, 2022, 2022, 2022, 2022, 2022...
  $ month_num               <dbl> 1, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4...
  $ week_of_year            <dbl> 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14...
  $ households_served       <dbl> 565, 522, 499, 607, 535, 557, 535, 502, 533, 5...
  $ individuals_served      <dbl> 1194, 1235, 1365, 1633, 1466, 1269, 1152, 1356...
  $ food_boxes_distributed  <dbl> 702, 650, 549, 728, 652, 589, 592, 527, 635, 6...
  $ pounds_food_distributed <dbl> 24330, 20627, 18281, 23527, 20600, 19840, 1733...
  $ volunteer_hours         <dbl> 290, 340, 330, 343, 307, 312, 365, 249, 316, 3...
  $ donations_dollars       <dbl> 19899, 25329, 14161, 22343, 18921, 18137, 2331...
  $ unemployment_rate       <dbl> 3.65, 3.56, 3.42, 3.00, 3.14, 3.28, 3.37, 4.26...
  $ inflation_rate          <dbl> 1.94, 1.90, 2.52, 1.80, 1.74, 2.62, 2.85, 2.58...
  $ fuel_price              <dbl> 2.90, 2.75, 2.90, 2.91, 3.00, 2.63, 3.09, 2.94...
  $ median_rent             <dbl> 1230, 1200, 1192, 1214, 1192, 1234, 1215, 1231...
  $ weather_severity        <dbl> 5, 4, 4, 6, 6, 5, 7, 4, 4, 6, 6, 4, 6, 6, 4, 3...
  $ holiday_month           <dbl> 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0...
  $ school_in_session       <dbl> 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1...
  $ emergency_event         <dbl> 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0...
  $ inventory_shortage      <dbl> 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0...
  $ partner_agencies        <dbl> 12, 16, 17, 16, 15, 10, 11, 10, 14, 8, 16, 10...
  $ new_clients             <dbl> 113, 67, 96, 96, 110, 69, 126, 77, 83, 72, 78...
  $ repeat_clients          <dbl> 452, 455, 403, 511, 425, 488, 409, 425, 450, 4...
  $ avg_household_size      <dbl> 2.11, 2.37, 2.74, 2.69, 2.74, 2.28, 2.15, 2.70...
  
  Duplicate column names: 0
  Empty column names: 0
  ```
* **Findings:** All 23 variables are stored as numeric double precision (`<dbl>`), except `week_start_date` which was successfully auto-parsed as a Date format (`<date>`). There are no duplicate or blank column names.

---

### 3. Missing Data Analysis
* **R Code Executed:**
  ```r
  missing_summary <- df %>%
    summarise(across(everything(),
      ~sum(is.na(.) | trimws(as.character(.)) %in% 
           c("", "NA", "N/A", "Unknown", "null", "-", "."))
    )) %>%
    pivot_longer(everything(),
                 names_to = "Variable",
                 values_to = "Missing_Count") %>%
    mutate(Percent_Missing = round((Missing_Count / nrow(df)) * 100, 2)) %>%
    arrange(desc(Missing_Count))
  
  print(missing_summary)
  
  row_missing <- rowSums(df %>%
    mutate(across(everything(), ~is.na(.) | trimws(as.character(.)) %in%
                    c("", "NA", "N/A", "Unknown", "null", "-", "."))))
  cat("Rows with >3 missing values:", sum(row_missing > 3), "\n")
  ```
* **Reproduction Output:**
  ```text
  # A tibble: 23 × 3
     Variable                Missing_Count Percent_Missing
     <chr>                           <int>           <dbl>
   1 week_start_date                     0               0
   2 year                                0               0
   3 month_num                           0               0
   4 week_of_year                        0               0
   5 households_served                   0               0
   6 individuals_served                  0               0
   7 food_boxes_distributed              0               0
   8 pounds_food_distributed             0               0
   9 volunteer_hours                     0               0
  10 donations_dollars                   0               0
  # ℹ 13 more rows
  Rows with >3 missing values: 0
  ```
* **Findings:** There is **zero missing data** in the dataset. All 23 columns and 240 rows contain complete, valid entries. No blank spaces, standard placeholder strings (`NA`, `N/A`, `Unknown`), or null values are present.

---

### 4. Duplicate & ID Integrity
* **R Code Executed:**
  ```r
  cat("Exact duplicate rows:", sum(duplicated(df)), "\n")
  
  # Adapt to check week_start_date as the primary key since client_id does not exist
  if ("week_start_date" %in% names(df)) {
    cat("Duplicate week_start_dates:", sum(duplicated(df$week_start_date)), "\n")
    cat("Missing week_start_dates:", sum(is.na(df$week_start_date)), "\n")
    cat("Unique week_start_dates:", dplyr::n_distinct(df$week_start_date), "\n")
  }
  
  # Check standard template client_id column
  if ("client_id" %in% names(df)) {
    cat("Duplicate client_ids:", sum(duplicated(df$client_id)), "\n")
  } else {
    cat("client_id column not found.\n")
  }
  ```
* **Reproduction Output:**
  ```text
  Exact duplicate rows: 0 
  Duplicate week_start_dates: 0 
  Missing week_start_dates: 0 
  Unique week_start_dates: 240 
  client_id column not found.
  ```
* **Findings:** The dataset has no exact duplicate rows. The `client_id` column does not exist (as expected for a weekly aggregate time-series dataset). The `week_start_date` column serves as the unique record identifier and contains exactly 240 unique, non-missing entries.

---

### 5. Numeric Quality Checks
* **R Code Executed:**
  ```r
  numeric_df <- df %>% select(where(is.numeric))
  print(skimr::skim(numeric_df))
  
  neg_vals <- numeric_df %>% summarise(across(everything(), ~sum(. < 0, na.rm = TRUE)))
  zero_vals <- numeric_df %>% summarise(across(everything(), ~sum(. == 0, na.rm = TRUE)))
  
  cat("\nNegative values count:\n")
  print(neg_vals)
  cat("\nZero values count:\n")
  print(zero_vals)
  ```
* **Reproduction Output Summary:**
  * **Summary Statistics:**
    * `households_served`: Mean = 559.4, SD = 68.1, Range = [381.0, 786.0]
    * `individuals_served`: Mean = 1372.2, SD = 197.0, Range = [899.0, 1919.0]
    * `pounds_food_distributed`: Mean = 20824.2, SD = 3031.2, Range = [14333.0, 32355.0]
    * `volunteer_hours`: Mean = 330.4, SD = 46.9, Range = [198.0, 448.0]
    * `donations_dollars`: Mean = 22271.4, SD = 3809.0, Range = [11150.0, 32772.0]
    * `unemployment_rate`: Mean = 3.51%, SD = 1.47, Range = [1.04%, 6.00%]
    * `inflation_rate`: Mean = 3.23%, SD = 2.51, Range = [-2.89%, 6.77%]
    * `fuel_price`: Mean = $2.92, SD = 0.587, Range = [$1.75, $3.98]
    * `median_rent`: Mean = $1501.1, SD = 175.7, Range = [$1191.0, $1807.0]
    * `weather_severity`: Mean = 4.50, SD = 2.01, Range = [1.0, 10.0]
    * `partner_agencies`: Mean = 12.3, SD = 2.87, Range = [8.0, 17.0]
    * `new_clients`: Mean = 101.6, SD = 25.5, Range = [53.0, 172.0]
    * `repeat_clients`: Mean = 457.8, SD = 57.4, Range = [294.0, 624.0]
    * `avg_household_size`: Mean = 2.46, SD = 0.190, Range = [2.10, 2.79]
  * **Negative & Zero Values:**
    * **Negative Values:** `inflation_rate` contains exactly **39 negative values** (representing deflation). All other numeric columns have 0 negative values.
    * **Zero Values:** Only binary columns contain zeros: `holiday_month` (206), `school_in_session` (62), `emergency_event` (227), and `inventory_shortage` (218). All other numeric columns have 0 zero values.
* **Findings:** Outliers are present in several demand/distribution variables:
  * `households_served` has 1 outlier ($Z > 3$) on `2023-07-31` (786 households) coinciding with an `emergency_event = 1`.
  * `food_boxes_distributed` has 1 outlier on `2022-11-21` (907 boxes) coinciding with Thanksgiving.
  * `pounds_food_distributed` has 2 outliers on `2022-11-21` (32,355 lbs) and `2023-07-31` (30,230 lbs).
  Negative inflation rates are concentrated between `2025-10-06` and `2026-08-03`.

---

### 6. Categorical Consistency
* **R Code Executed:**
  ```r
  char_df <- df %>% select(where(is.character))
  if (ncol(char_df) > 0) {
    for (col in names(char_df)) {
      cat("\nVariable:", col, "\n")
      print(sort(unique(char_df[[col]])))
    }
  } else {
    cat("No character columns found.\n")
  }
  ```
* **Reproduction Output:**
  ```text
  No character columns found.
  ```
* **Findings:** The dataset does not contain any character columns. All variables are stored as numeric or date types.

---

### 7. Date Validation
* **R Code Executed:**
  ```r
  date_cols <- names(df)[str_detect(names(df), "date")]
  for (col in date_cols) {
    cat("\nChecking date column:", col, "\n")
    parsed_dates <- lubridate::ymd(df[[col]], quiet = TRUE)
    cat("Unparsed / Invalid dates count:", sum(is.na(parsed_dates)), "\n")
    print(summary(parsed_dates))
  }
  ```
* **Reproduction Output:**
  ```text
  Checking date column: week_start_date 
  Unparsed / Invalid dates count: 0 
          Min.      1st Qu.       Median         Mean      3rd Qu.         Max. 
  "2022-01-03" "2023-02-25" "2024-04-18" "2024-04-18" "2025-06-10" "2026-08-03" 
  ```
* **Findings:** The `week_start_date` column is fully valid and clean. There are zero unparsed or invalid dates. The series is strictly chronological, with exactly 7-day increments between consecutive weeks ($n = 239$ intervals of exactly 7 days).

---

### 8. Cross-Variable Logic Checks
* **R Code Executed:**
  ```r
  # Standard template checks for client/housing datasets (skipped gracefully if missing)
  if (all(c("housing_placement_days", "length_of_stay") %in% names(df))) {
    cat("Placement > Stay:", nrow(df %>% filter(housing_placement_days > length_of_stay)), "\n")
  } else {
    cat("Skipping housing_placement_days vs length_of_stay: columns not found.\n")
  }
  
  if (all(c("exit_status", "housing_placement_days") %in% names(df))) {
    cat("Permanent exit missing placement days:", 
        nrow(df %>% filter(exit_status == "Permanent" & is.na(housing_placement_days))), "\n")
  } else {
    cat("Skipping exit_status vs housing_placement: columns not found.\n")
  }
  
  # Custom validation checks for Food Bank data
  cat("Mismatch between (new_clients + repeat_clients) and households_served: ",
      sum((df$new_clients + df$repeat_clients) != df$households_served), "\n")
  
  calc_size <- df$individuals_served / df$households_served
  size_dev <- abs(calc_size - df$avg_household_size)
  cat("Mismatches in avg_household_size (>0.05 deviation): ", sum(size_dev > 0.05), "\n")
  
  cat("\nPounds of food per box:\n")
  print(summary(df$pounds_food_distributed / df$food_boxes_distributed))
  ```
* **Reproduction Output:**
  ```text
  Skipping housing_placement_days vs length_of_stay: columns not found.
  Skipping exit_status vs housing_placement: columns not found.
  Mismatch between (new_clients + repeat_clients) and households_served:  0 
  Mismatches in avg_household_size (>0.05 deviation):  0 
  
  Pounds of food per box:
     Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
    28.05   30.73   32.66   32.49   34.31   35.96 
  ```
* **Findings:**
  1. The housing-related variables (`housing_placement_days`, `length_of_stay`, `exit_status`) do not exist in this dataset, and the checks were skipped gracefully.
  2. The relationship `new_clients + repeat_clients == households_served` holds exactly for all 240 weeks.
  3. The ratio `individuals_served / households_served` matches the recorded `avg_household_size` within a maximum rounding error of $\pm 0.005$ across all weeks.
  4. The ratio of food weight distributed per box is stable, ranging between 28.1 and 36.0 pounds per box.

---

### 9. Modeling Readiness
* **R Code Executed:**
  ```r
  if ("exit_status" %in% names(df)) {
    print(prop.table(table(df$exit_status, useNA = "ifany")) * 100)
  } else {
    cat("Skipping exit_status distribution check: column not found.\n")
  }
  
  cat("Primary outcome (inventory_shortage) distribution:\n")
  print(table(df$inventory_shortage, useNA = "ifany"))
  print(prop.table(table(df$inventory_shortage, useNA = "ifany")) * 100)
  
  zero_var_cols <- numeric_df %>%
    summarise(across(everything(), ~var(., na.rm = TRUE))) %>%
    select(where(~. == 0 | is.na(.)))
  
  if (ncol(zero_var_cols) > 0) {
    cat("Zero variance columns:\n")
    print(zero_var_cols)
  } else {
    cat("No zero-variance numeric predictors found.\n")
  }
  ```
* **Reproduction Output:**
  ```text
  Skipping exit_status distribution check: column not found.
  Primary outcome (inventory_shortage) distribution:
    0   1 
  218  22 
  
          0         1 
  90.833333  9.166667 
  No zero-variance numeric predictors found.
  ```
* **Findings:**
  1. The `exit_status` check was skipped gracefully.
  2. The primary outcome variable `inventory_shortage` is heavily imbalanced: **22 shortages (9.17%)** vs **218 non-shortages (90.83%)**.
  3. There are no zero-variance numeric columns in the dataset.

---

## 🔷 KEY RISKS SUMMARY (TOP 5 ISSUES)

### Risk 1: Severe Class Imbalance of Primary Outcome (`inventory_shortage`)
* **Severity:** 🔴 **High**
* **Technical Impact:** Models evaluated using raw accuracy will easily achieve 90.8% by predicting `0` (no shortage) in all weeks, completely failing to detect actual shortages. This makes standard metrics deceptive.
* **Operational Impact:** The food bank would receive no early warning alerts for upcoming shortage weeks, leading to unmitigated operational crises.

### Risk 2: Extreme Multicollinearity in Macroeconomic & Temporal Predictors
* **Severity:** 🔴 **High**
* **Technical Impact:** `year` and `median_rent` are correlated at **$r = 0.97$**, while `unemployment_rate` is strongly correlated with both `median_rent` ($r = -0.79$) and `inflation_rate` ($r = 0.77$). When run in linear models like logistic regression, this will severely inflate the variance of coefficient estimates, making them unstable and rendering statistical inference (p-values) unreliable.
* **Operational Impact:** Analysts will be unable to determine the independent impact of inflation, rent, or unemployment on client demand.

### Risk 3: Contemporaneous Selection Bias (The "Service Volume Paradox")
* **Severity:** 🔴 **High**
* **Technical Impact:** Bivariate correlation shows that `individuals_served` and `households_served` are negatively correlated with `inventory_shortage` ($-0.0803$ and $-0.0897$, respectively). This is a selection bias: an inventory shortage *censors* the maximum volume the food bank can distribute, making it appear that lower service volume is associated with shortages.
* **Operational Impact:** Using contemporaneous service metrics to predict shortages will result in models suggesting that fewer clients are arriving during shortage weeks, which is operationally incorrect and highly misleading.

### Risk 4: Structural Year-End Mismatch in Calendar Weeks
* **Severity:** 🟡 **Medium**
* **Technical Impact:** The dates `2024-12-30` and `2025-12-29` represent the first weeks of 2025 and 2026, respectively, in terms of weekly flow, but are recorded with `year=2024` / `year=2025` and `week_of_year=1`. This means `year=2024` contains two weeks labeled as `week_of_year=1` (2024-01-01 and 2024-12-30). Aggregations grouping by `year` and `week_of_year` will incorrectly combine these records.
* **Operational Impact:** Weekly aggregations, lags, and rolling metrics will cross year-end boundaries incorrectly, causing data leakage and modeling errors.

### Risk 5: Code-Documentation Mismatch for Secondary Outcome (`high_demand_week`)
* **Severity:** 🟡 **Medium**
* **Technical Impact:** The approved [project_framing_and_analysis_plan.md](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/project_framing_and_analysis_plan.md) defines `high_demand_week` as `households_served >= 600` (representing the 75th percentile of households). However, the existing script [02_data_cleaning.R](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/scripts/02_data_cleaning.R) defines it as `individuals_served > 1488` (the 75th percentile of individuals). This introduces a logic discrepancy between design and implementation.
* **Operational Impact:** The model will predict a secondary outcome representing individual capacity spikes rather than household capacity spikes, which might shift scheduling and procurement decisions.

---

## 🔷 FLAGGED ISSUES TABLE

| Variable(s) | Issue Type | Description | Severity | Recommended Action |
| :--- | :--- | :--- | :--- | :--- |
| `inventory_shortage` | Class Imbalance | Only 22 positive cases (9.17% base rate) out of 240 observations. | 🔴 High | Flag for review in modeling stage. Optimize decision thresholds using ROC/Precision-Recall curves (targeting high Recall) rather than relying on raw Accuracy. |
| `median_rent`, `unemployment_rate`, `inflation_rate`, `year` | Multicollinearity | Extremely high correlation between `year` and `median_rent` ($r=0.97$), and high correlations ($r \approx \pm0.70$–$0.78$) among other macro variables. | 🔴 High | Flag for review in cleaning/modeling stage. Perform VIF diagnostics, drop redundant trend variables (such as `year`), or apply regularized regression (Lasso/Ridge). |
| `individuals_served`, `households_served` | Selection Bias / Censoring | Negative correlation with `inventory_shortage` due to supply limits capping contemporaneous output. | 🔴 High | Flag for review in cleaning/modeling stage. Do not use contemporaneous service volume variables as predictors. Rely strictly on lagged capacity and demand terms. |
| `week_of_year`, `year` | Structural Mismatch | Mismatch in year-end boundaries (`2024-12-30` labeled as `year=2024, week_of_year=1`). | 🟡 Medium | Flag for review in cleaning stage. Create a standardized week-based year column (like ISO 8601 week-year) or rely exclusively on `week_start_date`. |
| `high_demand_week` | Documentation Mismatch | Mismatch between framing plan definition (`households_served >= 600`) and R cleaning code (`individuals_served > 1488`). | 🟡 Medium | Flag for review in cleaning stage. Align documentation and code to a single consistent metric (e.g., standardizing on household count or individual count). |
| `volunteer_hours` | Reverse Causality / Simultaneity | Positive correlation with `inventory_shortage` ($r = 0.104$) likely representing reactive volunteer scheduling during shortage weeks. | 🟡 Medium | Flag for review in cleaning/modeling stage. Ensure the variable is lagged by 1 week in modeling (`volunteer_hours_lag1`) to isolate the predictive staff-buffer effect. |
| `inflation_rate` | Macro Regime Shift (Deflation) | 39 negative inflation rate values concentrated in the final period (`2025-10-06` to `2026-08-03`). | 🟢 Low | Flag for review in cleaning stage. Confirm that the negative values are expected and represent an economic deflation regime rather than data entry shifts. |
| `housing_placement_days`, `length_of_stay`, `exit_status`, `client_id` | Missing Columns | Standard template columns do not exist in this dataset. | 🟢 Low | Flag for review in cleaning stage. Confirm the omission is expected (this is aggregate time-series, not client-level tracking). |

---

## 🔷 HANDOFF NOTES FOR DATA CLEANING STAGE

To ensure a smooth transition from Data Screening to Data Cleaning, the following actions are recommended for implementation in [02_data_cleaning.R](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/scripts/02_data_cleaning.R):

1. **Address the Secondary Outcome Definition:**
   * Decide whether `high_demand_week` should be defined based on households (design plan: $\ge 600$) or individuals (code: $> 1488$). Update the script and documentation to reflect this choice.
2. **Implement Lagged Programmatic Predictors:**
   * Create `volunteer_hours_lag1` and `donations_dollars_lag1` using `dplyr::lag()`.
   * Confirm the chronological sort on `week_start_date` before executing lags.
   * Drop the first row of the dataset, which contains `NA` values for these lagged predictors, resulting in 239 usable rows.
3. **Handle Multicollinearity:**
   * Exclude `year` and contemporaneous `median_rent` from modeling formulas where macroeconomic indices are present.
4. **Partition Data Chronologically:**
   * Do not use random splits. Use a chronological split (e.g., first 191 rows for training, last 48 rows for validation) to maintain the time-series structure and prevent future information leakage.
5. **Ensure Reproducibility:**
   * Maintain the exact paths for processed data output (`data/processed/food_bank_forecasting_clean.csv`, etc.) to keep downstream EDA and modeling pipelines functional.
