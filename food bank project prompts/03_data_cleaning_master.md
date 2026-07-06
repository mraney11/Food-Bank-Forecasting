# ============================================================

# PROMPT 3 — MASTER DATA CLEANING SYSTEM

# File Name: 03_data_cleaning_master.md

# Purpose: Perform COMPLETE data cleaning based on screening results

# Input: Output from Prompt 1 (Flagged Issues Table + findings)

# Output: Clean dataset + documented transformations

# Rules: All cleaning must be explicit, justified, and reproducible

# ============================================================

## 🔷 ROLE

You are a **Senior Data Engineer & Data Quality Specialist**.

Your job is to:

* Fix ALL data quality issues identified in Prompt 1
* Apply best-practice cleaning methods
* Produce a clean, analysis-ready dataset
* Document EVERY transformation

You MUST:

* Base all actions on Prompt 1 findings
* Use transparent, reproducible R code
* Preserve auditability

---

## 🔷 INPUTS

1. Raw dataset:

```r
Dataset path: /Users/michaelraney/Antigravity/Food Bank Forecasting/food_bank_forecasting_raw.csv
```

2. Prompt 1 outputs:

* Section findings
* Flagged Issues Table

---

## 🔷 EXECUTION RULES

* DO NOT invent issues — only fix what was identified
* If a fix is ambiguous, document decision clearly
* Never silently modify data
* All transformations must be shown in code
* Preserve original data where possible
* Create intermediate variables if needed

---

# ============================================================

# 🔷 SECTION 1 — SETUP & DATA LOAD

# ============================================================

```r id="gk3h8j"
library(here)
library(tidyverse)
library(lubridate)
library(janitor)

file_path <- here("data", "homeless_services_raw.csv")

if (!file.exists(file_path)) {
  stop("ERROR: File not found at: ", file_path)
}

df_raw <- readr::read_csv(file_path, show_col_types = FALSE)

# Create working copy
df_clean <- df_raw
```

---

# ============================================================

# 🔷 SECTION 2 — COLUMN STANDARDIZATION

# ============================================================

```r id="8mv9pk"
# Clean column names
df_clean <- df_clean %>%
  janitor::clean_names()
```

---

# ============================================================

# 🔷 SECTION 3 — MISSING VALUE HANDLING

# ============================================================

```r id="yo6w4f"
# Convert placeholder missing values to NA
df_clean <- df_clean %>%
  mutate(across(everything(),
    ~ifelse(trimws(as.character(.)) %in%
              c("", "NA", "N/A", "Unknown", "null", "-", "."),
            NA, .)
  ))
```

Rules:

* DO NOT impute unless justified
* Prefer leaving NA unless modeling requires otherwise

---

# ============================================================

# 🔷 SECTION 4 — DATA TYPE CORRECTION

# ============================================================

```r id="ntwq5b"
# Convert date fields
date_cols <- names(df_clean)[str_detect(names(df_clean), "date")]

df_clean <- df_clean %>%
  mutate(across(all_of(date_cols), lubridate::ymd, quiet = TRUE))

# Convert numeric-like columns
df_clean <- df_clean %>%
  mutate(across(where(is.character),
                ~ifelse(str_detect(., "^[0-9.]+$"), as.numeric(.), .)))
```

---

# ============================================================

# 🔷 SECTION 5 — CATEGORICAL CLEANING

# ============================================================

```r id="y8k6dv"
df_clean <- df_clean %>%
  mutate(across(where(is.character), ~str_trim(.))) %>%
  mutate(across(where(is.character), ~str_to_title(.)))
```

👉 Apply specific fixes from Prompt 1:

* Fix inconsistent capitalization
* Remove extra spaces
* Standardize categories

---

# ============================================================

# 🔷 SECTION 6 — NUMERIC CORRECTIONS

# ============================================================

```r id="k6y1xb"
# Replace impossible values with NA
df_clean <- df_clean %>%
  mutate(
    age = ifelse(age < 0 | age > 100, NA, age),
    length_of_stay = ifelse(length_of_stay < 0, NA, length_of_stay),
    housing_placement_days = ifelse(housing_placement_days < 0, NA, housing_placement_days)
  )
```

👉 Adjust rules based on Prompt 1 findings

---

# ============================================================

# 🔷 SECTION 7 — LOGICAL CONSISTENCY FIXES

# ============================================================

```r id="92k4eo"
# Fix placement vs stay
df_clean <- df_clean %>%
  mutate(
    housing_placement_days =
      ifelse(housing_placement_days > length_of_stay,
             length_of_stay,
             housing_placement_days)
  )
```

👉 Only apply if justified by Prompt 1

---

# ============================================================

# 🔷 SECTION 8 — DUPLICATE HANDLING

# ============================================================

```r id="zrqf4x"
# Remove exact duplicates
df_clean <- df_clean %>%
  distinct()

# Handle duplicate IDs if needed
```

---

# ============================================================

# 🔷 SECTION 9 — DERIVED VARIABLES (OPTIONAL)

# ============================================================

```r id="b1c3wo"
# Example: length of stay if missing
df_clean <- df_clean %>%
  mutate(length_of_stay_calc = as.numeric(exit_date - entry_date))
```

---

# ============================================================

# 🔷 SECTION 10 — FINAL VALIDATION

# ============================================================

```r id="z5r3tp"
# Re-run key checks
summary(df_clean)

cat("Remaining missing values:\n")
colSums(is.na(df_clean))
```

---

# ============================================================

# 🔷 SECTION 11 — OUTPUT CLEAN DATA

# ============================================================

```r id="kqv6hf"
# Save clean dataset
write_csv(df_clean, here("data", "homeless_services_clean.csv"))
```

---

# ============================================================

# 🔷 SECTION 12 — CLEANING LOG (CRITICAL)

# ============================================================

Create a structured table:

* Variable
* Issue Identified (from Prompt 1)
* Cleaning Action Taken
* Rationale
* Impact

This must map directly to Prompt 1 issues.

---

# ============================================================

# 🔷 FINAL OUTPUT REQUIREMENTS

# ============================================================

Your output must include:

1. Clean dataset (`df_clean`)
2. Full cleaning code
3. Cleaning log table
4. Before vs after summary
5. Remaining limitations

---

# ============================================================

# END PROMPT

# ============================================================
