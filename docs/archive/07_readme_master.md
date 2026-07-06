# Food Bank Demand Forecasting Analysis

This repository contains a professional data science project focused on predicting weekly emergency food assistance demand and forecasting inventory shortages for a regional food bank. The objective is to transition the organization from a reactive scheduling posture to a proactive operational framework using macroeconomic, calendar, and situational data.

## Project Objective

The analytical goal of this project is to model weekly client demand (`households_served`) and evaluate inventory shortage risk (`inventory_shortage`) using leading economic and environmental indicators. Specifically, the analysis aims to answer the primary business question: *How can food bank leadership leverage regional macroeconomic trends, annual seasonal cycles, and localized emergency shocks to optimize volunteer scheduling, coordinate food procurement, and prevent inventory shortages?*

## Overview

- **Problem Statement**: Food banks operate under strict budgetary and capacity constraints in highly volatile environments. A mismatch between operational capacity (volunteer hours, donations, partner networks) and community demand results in critical failures:
  - **Inventory Shortages**: Weeks where client demand exceeds supply, forcing staff to turn families away or distribute insufficient nutritional aid.
  - **Food Surplus**: Straining storage capacity, increasing administrative overhead, and risking food spoilage.
- **Nonprofit Impact**: The inability to serve a family in need represents a severe operational failure that erodes community trust and harms vulnerable populations. By predicting demand surges and warning of shortage risks in advance, nonprofit managers can transition from reactive crisis response to proactive, data-driven resource allocation.

## Dataset

- **Source**: Simulated weekly administrative and economic records spanning a 4.5-year period (January 2022 to August 2026).
- **Size**: 240 weekly observations (raw) and 239 weekly observations (cleaned).
- **Key Variables**:
  - **Primary Target (OLS)**: `households_served` (Weekly count of households accessing services, representing total demand).
  - **Primary Target (Classification)**: `inventory_shortage` (Binary indicator: `1` = Shortage occurred, `0` = No shortage).
  - **Secondary Outcomes**: `high_demand_week` (Binary: `1` = `households_served` $\ge 600$), `pounds_per_individual` (Continuous ratio of nutritional support depth).
  - **Demographic Predictors**: `new_clients` (sudden demand shifts), `repeat_clients` (stable baseline).
  - **Macroeconomic Indicators**: `unemployment_rate` (local percentage), `inflation_rate` (local percentage), `fuel_price` (average regional price), `median_rent` (long-term poverty proxy).
  - **Environmental & Calendar Factors**: `weather_severity` (1–10 index), `holiday_month` (Nov/Dec indicator), `school_in_session` (school calendar indicator), `emergency_event` (sudden local crises).
  - **Capacity Metrics (Lagged)**: `volunteer_hours_lag1` (prior week prep hours), `donations_dollars_lag1` (prior week funds).

## Project Structure

```text
data/
  processed/                    # Cleaned combined data and train/test splits
  food_bank_forecasting_raw.csv # Raw weekly dataset
scripts/
  02_data_screening.R           # Quality audit of raw data
  03_data_cleaning.R            # Data cleaning, feature engineering, and splitting
  04_eda.R                      # Exploratory visualizations and correlation analysis
  05_modeling.R                 # Regression modeling and model diagnostics
reports/
  food_bank_forecasting_report.qmd   # Quarto report source file
  food_bank_forecasting_report.html  # Compiled interactive HTML report
  data_modeling_report.md            # Detailed modeling evaluation report
README.md                       # Portfolio overview and usage guide
```

## Methodology

1. **Data Screening**: Performed a non-destructive audit checking for column types, structural anomalies, duplicated week indices, and missing values (0% missing). Assessed baseline outcome class imbalance (9.17% shortage weeks) and audited multicollinearity (specifically, the high correlation $r = 0.97$ between `year` and `median_rent`).
2. **Cleaning & Preprocessing**: Standardized column names, verified logical bounds (ensuring `new_clients` + `repeat_clients` matches `households_served`), introduced ISO 8601 year/week fields to resolve boundary transitions, and engineered 1-week lags (`_lag1`) for programmatic inputs to eliminate temporal leakage.
3. **Exploratory Data Analysis (EDA)**: Visualized long-term demand trends, mapped seasonal cycles, checked correlation structures (discovering the capacity inelasticity of volunteer hours and donations relative to demand), and examined interaction effects.
4. **Modeling**:
   - **Demand Forecasting**: Developed two Ordinary Least Squares (OLS) linear regressions comparing a baseline Macroeconomic model with a comprehensive Context-Aware model.
   - **Shortage Warning System**: Trained binary Logistic Regression and Random Forest classifiers on the historical inventory shortages (class-imbalanced at 9.42%) to evaluate warning systems at optimized decision thresholds.

## Model Performance

### 1. Weekly Demand Forecasting (OLS Linear Regression)
- **Primary Model (Macroeconomic + Local Context)**:
  - **R-squared ($R^2$)**: **0.799** (Explains 79.9% of weekly demand variation)
  - **Adjusted $R^2$**: **0.795**
  - **Residual Standard Error ($\sigma$)**: **34.03 households** (average forecast error margin)
- **Secondary Model (Simple Macroeconomic Baseline)**:
  - **R-squared ($R^2$)**: **0.542** (Explains 54.2% of weekly demand variation)
  - **Adjusted $R^2$**: **0.538**
  - **Residual Standard Error ($\sigma$)**: **51.04 households**
- *Insight*: Incorporating local situational variables (emergencies, holiday periods, weather) explains an additional 25.7% of client demand variation. Residual diagnostics show that standard linear assumptions (linearity, normality, homoscedasticity) are fully satisfied.

### 2. Inventory Shortage Warning System (Binary Classification)
Given the severe class imbalance (only 4 shortage weeks in the 48-week test set), raw accuracy is misleading. The models were evaluated at a low warning threshold on the test set:
- **Logistic Regression (Threshold = 9.42%)**: **75.00% Recall** (identified 3/4 shortages), 23 False Positives.
- **Random Forest (Threshold = 9.42%)**: **100.00% Recall** (identified 4/4 shortages), 43 False Positives.
- **Random Forest (Optimized Threshold = 15.0%)**: **75.00% Recall** (identified 3/4 shortages), **23 False Positives** (reduces false alarms by 46% while preserving strong predictive utility).

## Visual Highlights

### 1. Long-Term Demand Trend
![Long-Term Demand Trend](outputs/eda_demand_trend.png)
*Figure 1: Weekly Households Served Over Time (2022-2026). Weekly demand peaked in 2022 and stabilized around 520–550 households in 2025/2026, demonstrating a gradual downward trend.*

### 2. Weekly Seasonality of Demand
![Weekly Seasonality of Demand](outputs/eda_demand_seasonality.png)
*Figure 2: Average Households Served by Week of Year. Demand exhibits a pronounced winter holiday peak (weeks 40-52) and a summer dip, reflecting seasonal utility and food cost pressures.*

### 3. Pearson Correlation Heatmap
![Pearson Correlation Heatmap](outputs/eda_correlation_matrix.png)
*Figure 3: Pearson Correlation Heatmap. Shows that lagged volunteer hours ($r = -0.00$) and lagged donations ($r = 0.01$) are uncorrelated with client demand, highlighting that operational resources do not scale automatically during demand surges.*

## Key Insights

- **Economic Hardship Directly Drives Demand**: Every 1 percentage point increase in local unemployment increases weekly demand by 17.5 households on average ($p < 2\times 10^{-16}$). Every 1 percentage point increase in inflation adds 10.8 households ($p < 2\times 10^{-16}$).
- **Emergency Shocks Cause Massive Surges**: Local emergency events generate an immediate and significant surge of **103.9 additional households served** in a given week, representing the single largest operational shock.
- **Predictable Winter Seasonality**: Independent of macroeconomic conditions, weeks falling in holiday months (November and December) see a baseline demand spike of **66.5 households per week** ($p < 2\times 10^{-16}$).
- **Capacity Inelasticity**: Lagged volunteer hours and donations have zero correlation with client demand spikes. Proactive planning is required to build operational buffers since community resources do not scale automatically.
- **Labor Capacity is the Primary Shortage Buffer**: Random Forest feature importance identifies prior-week volunteer hours (`volunteer_hours_lag1`) as the single most critical predictor of inventory shortage risk (Gini: 5.43), indicating that labor capacity is the primary buffer against stockouts.

## Recommendations

1. **Proactive Volunteer Staffing**: Establish a seasonal volunteer staffing plan that increases volunteer targets by **15-20% during November and December** to handle the predictable seasonal winter holiday surge (+66.5 households/week).
2. **Emergency Stock Buffers**: Maintain a permanent, dedicated reserve of **at least 150 pre-packed food boxes** separate from daily inventory to absorb sudden emergency-driven shocks (+104 households) without causing stockouts.
3. **Economic Warning System**: Monitor local unemployment and inflation rates. Trigger bulk food purchases **3–6 months in advance** if regional unemployment rises by 2% or more, to offset a projected caseload increase of ~35 households per week.
4. **Severe Weather Coordination**: Align distributions with local cooling and warming shelters during weeks with weather severity indices of **7 or higher**, anticipating weather-driven demand increases of 8.0 households per unit.

## Tools Used

- **R (v4.x)**
  - `tidyverse` (data wrangling & visualization)
  - `broom` (statistical model tidying)
  - `performance` (model performance metrics & multicollinearity checks)
  - `skimr` & `janitor` (data auditing & cleaning)
- **Quarto** (dynamic report generation)

## How to Run

### 1. Prerequisites
Ensure you have [R](https://www.r-project.org/) and [Quarto](https://quarto.org/) installed.

### 2. Install Dependencies
Open R or RStudio and run the following command to install the required R packages:
```R
install.packages(c("tidyverse", "broom", "skimr", "knitr", "janitor", "performance", "here", "lubridate"))
```

### 3. Run the Data Pipeline
Execute the R scripts in order from the project root directory:
```bash
# Step 1: Run the raw data screening audit
Rscript scripts/02_data_screening.R

# Step 2: Clean the data, engineer features, and create train/test splits
Rscript scripts/03_data_cleaning.R

# Step 3: Run exploratory data analysis and output visualization files
Rscript scripts/04_eda.R

# Step 4: Fit the regression models and output performance diagnostics
Rscript scripts/05_modeling.R
```

### 4. Compile the Final Report
Generate the dynamic HTML report from the project root:
```bash
quarto render reports/food_bank_forecasting_report.qmd
```
The compiled, interactive report will be saved at `reports/food_bank_forecasting_report.html`.

## Author

**Michael Raney**
*Senior Nonprofit Data Analyst & Applied Statistician*
