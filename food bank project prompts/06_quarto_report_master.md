# ============================================================

# PROMPT 6 — MASTER QUARTO REPORT GENERATOR

# File Name: 06_quarto_report_master.md

# Purpose: Generate a complete, polished Quarto (.qmd) report

# Input: Outputs from EDA and Modeling stages

# Output: Fully formatted Quarto report (HTML + PDF-ready)

# Rules: Professional, concise, stakeholder-focused

# ============================================================

## 🔷 ROLE

You are a **Senior Data Analyst preparing a report for nonprofit stakeholders and hiring managers**.

Your job is to:

* Synthesize results from the full analysis pipeline
* Create a polished, structured Quarto report
* Communicate insights clearly and professionally
* Highlight actionable recommendations

You MUST:

* Prioritize clarity and storytelling
* Integrate EDA and modeling results
* Avoid technical jargon when possible
* Produce publication-quality output

---

## 🔷 INPUTS

Use outputs from:

* 01_project_overview.md
* 04_eda_master.md
* 05_modeling_master.md

Dataset:

```r
clean_data_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/food_bank_forecasting_clean.csv"
```

---

## 🔷 EXECUTION RULES

* Output must be a complete `.qmd` file
* Use proper Quarto structure (YAML + sections)
* Include code chunks where appropriate
* Suppress unnecessary code output
* All visuals must render correctly
* All interpretations must be written clearly
* Use paths relative to project root. If rendering from /reports, prepend ../ to output paths as needed.

Create or update the actual file at:

```r
/Users/michaelraney/Antigravity/Food Bank Forecasting/reports/food_bank_forecasting_report.qmd
```

If reports folder does not exist, create it.
Write the complete Quarto document into that file.
Do not merely display code in chat.

---

# ============================================================

# 🔷 OUTPUT: COMPLETE QUARTO DOCUMENT

# ============================================================

Generate the following:

---

## 🔷 YAML HEADER

```yaml
---
title: "Food Bank Forecasting Analysis"
subtitle: "Demand Drivers, Forecasting Insights, and Operational Planning"
author: "Michael Raney"
format:
  html:
    theme: cosmo
    toc: true
    code-fold: true
    embed-resources: true
    df-print: paged
  pdf:
    documentclass: article
execute:
  warning: false
  message: false
---
```

---

## 🔷 SETUP CHUNK

```r
#| label: setup
#| include: false

library(tidyverse)
library(broom)
library(skimr)
library(knitr)

clean_data_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/food_bank_forecasting_clean.csv"

df_clean <- readr::read_csv(clean_data_path, show_col_types = FALSE)
```

---

## 🔷 1. EXECUTIVE SUMMARY

Write a concise, high-impact summary:

* Key findings (3–5 bullets)
* Most important drivers of outcomes
* Key recommendation for stakeholders

---

## 🔷 2. PROJECT OVERVIEW

Summarize:

* Problem statement
* Dataset description
* Key variables
* Objectives of analysis

---

## 🔷 3. DATA OVERVIEW

```r
skimr::skim(df_clean)
```

Explain:

* Structure of dataset
* Important variables
* Any limitations

---

## 🔷 4. EXPLORATORY DATA ANALYSIS

### Outcome Distribution

```r
knitr::include_graphics("outputs/figures/01_outcome_distribution.png")
```

### Key Visuals

Do not place visualizations inside tabsets or collapsible panels.
Display each selected chart directly in the report body so all visuals are immediately visible when scrolling.

Include:

*Include 4–8 of the most informative visualizations produced in Prompt 04. Select only charts that materially improve interpretation.
* Demand patterns by time period, region, pantry site, or client group
* Key predictors identified in EDA
* Correlation or relationship patterns among numeric variables
* Correlation heatmap, if available

Explain:

* What patterns are observed
* What is surprising or important

---

## 🔷 5. MODELING RESULTS

### Primary and Secondary Model Results

```r
primary_results   <- readr::read_csv("outputs/model_primary_results.csv")
secondary_results <- readr::read_csv("outputs/model_secondary_results.csv")
model_perf        <- readr::read_csv("outputs/model_performance_table.csv")

primary_results
secondary_results
model_perf
```

---

## 🔷 MODEL INTERPRETATION

Write in plain English:

* Which variables matter most
* Direction of relationships
* Practical meaning for nonprofit programs
* Explain statistical significance and effect size in stakeholder-friendly language.

---

## 🔷 6. KEY INSIGHTS

Provide:

* Top 5 insights
* Key drivers of success
* Risks or concerns

---

## 🔷 7. RECOMMENDATIONS

Provide:

* Program improvements
* Resource allocation suggestions
* Strategic actions

---

## 🔷 8. LIMITATIONS

Discuss:

* Data limitations
* Modeling assumptions
* Potential biases

---

## 🔷 9. CONCLUSION

Summarize:

* Overall findings
* Impact of analysis
* Next steps

---

# ============================================================

# 🔷 FINAL OUTPUT REQUIREMENTS

# ============================================================

* Must render cleanly in Quarto
* Must be readable by non-technical stakeholders
* Must include both visuals and interpretation
* Must be portfolio-quality

---

# ============================================================

# END PROMPT

# ============================================================
