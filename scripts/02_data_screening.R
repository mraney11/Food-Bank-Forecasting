# Data Screening Script for Food Bank Forecasting Project
# File Name: scripts/02_data_screening.R
# Purpose: Perform COMPLETE data screening with ZERO transformations.

library(here)
library(tidyverse)
library(lubridate)
library(skimr)
library(janitor)

# Define dataset path
file_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/data/food_bank_forecasting_raw.csv"

if (!file.exists(file_path)) {
  stop("ERROR: File not found at: ", file_path)
}

# ============================================================
# SECTION 1 — IMPORT & PATH VALIDATION
# ============================================================
cat("\n=== SECTION 1: IMPORT & PATH VALIDATION ===\n")
df <- readr::read_csv(file_path, show_col_types = FALSE)
cat("Data successfully loaded.\n")
cat("Rows:", nrow(df), " Columns:", ncol(df), "\n")

# ============================================================
# SECTION 2 — STRUCTURAL CHECKS
# ============================================================
cat("\n=== SECTION 2: STRUCTURAL CHECKS ===\n")
glimpse(df)

dup_cols <- duplicated(names(df))
empty_cols <- names(df)[names(df) == ""]
cat("Duplicate column names:", sum(dup_cols), "\n")
cat("Empty column names:", length(empty_cols), "\n")

# ============================================================
# SECTION 3 — MISSING DATA ANALYSIS
# ============================================================
cat("\n=== SECTION 3: MISSING DATA ANALYSIS ===\n")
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

# Row-level missingness
row_missing <- rowSums(df %>%
  mutate(across(everything(), ~is.na(.) | trimws(as.character(.)) %in%
                  c("", "NA", "N/A", "Unknown", "null", "-", "."))))

cat("Rows with >3 missing values:", sum(row_missing > 3), "\n")

# ============================================================
# SECTION 4 — DUPLICATE & ID INTEGRITY
# ============================================================
cat("\n=== SECTION 4: DUPLICATE & ID INTEGRITY ===\n")
cat("Exact duplicate rows:", sum(duplicated(df)), "\n")

# Using week_start_date as the key identifier
if ("week_start_date" %in% names(df)) {
  cat("Duplicate week_start_dates:", sum(duplicated(df$week_start_date)), "\n")
  cat("Missing week_start_dates:", sum(is.na(df$week_start_date)), "\n")
  cat("Unique week_start_dates:", dplyr::n_distinct(df$week_start_date), "\n")
} else {
  cat("week_start_date column not found.\n")
}

# ============================================================
# SECTION 5 — NUMERIC QUALITY CHECKS
# ============================================================
cat("\n=== SECTION 5: NUMERIC QUALITY CHECKS ===\n")
numeric_df <- df %>% select(where(is.numeric))

print(skimr::skim(numeric_df))

# Negative values
neg_vals <- numeric_df %>%
  summarise(across(everything(), ~sum(. < 0, na.rm = TRUE)))

# Zero values
zero_vals <- numeric_df %>%
  summarise(across(everything(), ~sum(. == 0, na.rm = TRUE)))

cat("\nNegative values count:\n")
print(neg_vals)

cat("\nZero values count:\n")
print(zero_vals)

# ============================================================
# SECTION 6 — CATEGORICAL CONSISTENCY
# ============================================================
cat("\n=== SECTION 6: CATEGORICAL CONSISTENCY ===\n")
char_df <- df %>% select(where(is.character))

if (ncol(char_df) > 0) {
  for (col in names(char_df)) {
    cat("\nVariable:", col, "\n")
    print(sort(unique(char_df[[col]])))
  }
} else {
  cat("No character columns found.\n")
}

# ============================================================
# SECTION 7 — DATE VALIDATION
# ============================================================
cat("\n=== SECTION 7: DATE VALIDATION ===\n")
date_cols <- names(df)[str_detect(names(df), "date")]

for (col in date_cols) {
  cat("\nChecking date column:", col, "\n")
  # Try to parse and summarize
  parsed_dates <- lubridate::ymd(df[[col]], quiet = TRUE)
  cat("Unparsed / Invalid dates count:", sum(is.na(parsed_dates)), "\n")
  print(summary(parsed_dates))
}

# ============================================================
# SECTION 8 — CROSS-VARIABLE LOGIC CHECKS
# ============================================================
cat("\n=== SECTION 8: CROSS-VARIABLE LOGIC CHECKS ===\n")

# Check if households_served + new_clients make sense
# In many client datasets, repeat_clients + new_clients should equal households_served
if (all(c("households_served", "new_clients", "repeat_clients") %in% names(df))) {
  mismatch_count <- df %>%
    mutate(expected_households = new_clients + repeat_clients) %>%
    filter(expected_households != households_served) %>%
    nrow()
  cat("Mismatch between (new_clients + repeat_clients) and households_served:", mismatch_count, "\n")
}

# Check average household size logical check: individuals_served / households_served
if (all(c("individuals_served", "households_served", "avg_household_size") %in% names(df))) {
  size_mismatch <- df %>%
    mutate(calc_size = round(individuals_served / households_served, 2)) %>%
    filter(abs(calc_size - round(avg_household_size, 2)) > 0.05) %>%
    nrow()
  cat("Average household size calculation mismatch (> 0.05 deviation):", size_mismatch, "\n")
}

# Check if food_boxes_distributed vs pounds_food_distributed is logical (e.g. pounds per box)
if (all(c("food_boxes_distributed", "pounds_food_distributed") %in% names(df))) {
  summary_lbs_per_box <- summary(df$pounds_food_distributed / df$food_boxes_distributed)
  cat("\nSummary of pounds of food per box:\n")
  print(summary_lbs_per_box)
}

# Check relationship between inflation_rate and other variables
# Ensure that negative values in inflation_rate are plausible
cat("\nSummary of inflation_rate (checking negative values):\n")
print(summary(df$inflation_rate))

# ============================================================
# SECTION 9 — MODELING READINESS
# ============================================================
cat("\n=== SECTION 9: MODELING READINESS ===\n")
if ("inventory_shortage" %in% names(df)) {
  cat("Primary outcome (inventory_shortage) distribution:\n")
  print(table(df$inventory_shortage, useNA = "ifany"))
  print(prop.table(table(df$inventory_shortage, useNA = "ifany")) * 100)
}

# Check for zero variance predictors
zero_var_cols <- numeric_df %>%
  summarise(across(everything(), ~var(., na.rm = TRUE))) %>%
  select(where(~. == 0 | is.na(.)))

if (ncol(zero_var_cols) > 0) {
  cat("Zero variance columns:\n")
  print(zero_var_cols)
} else {
  cat("No zero-variance numeric predictors found.\n")
}
