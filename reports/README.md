# Food Bank Demand Forecasting Analysis


This repository contains a data analytics project focused on predicting weekly emergency food assistance demand. The goal is to help food bank leadership move from reactive scheduling to proactive planning using economic, seasonal, and situational data.


## Project Objective


This project models weekly client demand (`households_served`) using economic, seasonal, and environmental indicators. The primary business question is: How can food bank leadership anticipate demand surges early enough to optimize volunteer staffing and food procurement?


## Overview

- **Problem Statement**: Food banks operate under strict budgetary and capacity constraints in highly volatile environments. A mismatch between operational capacity (volunteer hours, donations, partner networks) and community demand results in critical failures:
  - **Inventory Shortages**: Weeks where client demand exceeds supply, forcing staff to turn families away or distribute insufficient nutritional aid.
  - **Food Surplus**: Straining storage capacity, increasing administrative overhead, and risking food spoilage.
- **Nonprofit Impact**: The inability to serve a family in need represents a severe operational failure that erodes community trust and harms vulnerable populations. By forecasting demand surges in advance, nonprofit managers can shift from reactive crisis response to proactive, data-driven resource allocation.


## Dataset

- **Source**: Simulated weekly administrative and economic records spanning a 4.5-year period (January 2022 to August 2026).
- **Size**: 240 weekly observations (raw) and 239 weekly observations (cleaned).

* **Key Variables**:

  * **Target Variable**: `households_served` (weekly number of households served)
  * **Economic Indicators**: unemployment, inflation, fuel prices, and median rent
  * **Context Variables**: weather severity, holiday periods, emergency events, volunteer hours, and donations

## Project Structure

```text
data/
  food_bank_forecasting_raw.csv   # Raw weekly dataset (240 weeks)
  food_bank_forecasting_clean.csv # Cleaned combined dataset (239 weeks)
scripts/
  02_data_screening.R             # Quality audit of raw data
  03_data_cleaning.R              # Data cleaning, feature engineering, and splitting
  04_eda.R                        # Exploratory visualizations and correlation analysis
  05_modeling.R                   # Regression modeling and model diagnostics
outputs/
  figures/                        # EDA and model diagnostic plots
  model_primary_results.csv       # Full regression model coefficients
  model_secondary_results.csv     # Baseline model coefficients
  model_performance_table.csv     # Model fit metrics comparison
reports/
  food_bank_forecasting_report.qmd   # Quarto report source file
  food_bank_forecasting_report.html  # Compiled interactive HTML report
  data_modeling_report.md            # Detailed modeling evaluation report
README.md                         # Portfolio overview and usage guide
```

## Methodology

1. **Data Screening**: Performed a non-destructive audit for column types, structural anomalies, duplicate week indices, missing values, and multicollinearity (including the high correlation between `year` and `median_rent`).
2. **Cleaning & Preprocessing**: Standardized column names, verified logical bounds (ensuring `new_clients` + `repeat_clients` matches `households_served`), introduced ISO 8601 year/week fields to resolve boundary transitions, and engineered 1-week lags (`_lag1`) for programmatic inputs to eliminate temporal leakage.
3. **Exploratory Data Analysis (EDA)**: Visualized long-term demand trends, mapped seasonal cycles, checked correlation structures (showing that volunteer hours and donations do not automatically rise with demand), and examined interaction effects.
4. **Modeling**: Developed two Ordinary Least Squares (OLS) regression models comparing a baseline Macroeconomic model with a comprehensive Context-Aware model incorporating seasonal and situational predictors.

## Model Performance
### OLS Regression Results

- **Primary Model (Macroeconomic + Local Context)**:
  - **R-squared ($R^2$)**: **0.799** (Explains 79.9% of weekly demand variation)
  - **Adjusted $R^2$**: **0.795**
  - **Residual Standard Error ($\sigma$)**: **34.03 households** (average forecast error margin)
- **Secondary Model (Simple Macroeconomic Baseline)**:
  - **R-squared ($R^2$)**: **0.542** (Explains 54.2% of weekly demand variation)
  - **Adjusted $R^2$**: **0.538**
  - **Residual Standard Error ($\sigma$)**: **51.04 households**
- *Insight*: Incorporating local situational variables (emergencies, holiday periods, weather) explains an additional 25.7% of client demand variation. Residual diagnostics indicate that the model reasonably satisfies standard linear regression assumptions, including linearity, normality, and homoscedasticity.



## Visual Highlights

### 1. Long-Term Demand Trend
![Long-Term Demand Trend](outputs/figures/eda_demand_trend.png)
*Figure 1: Weekly Households Served Over Time (2022-2026). Weekly demand peaked in 2022 and stabilized around 520–550 households in 2025/2026, demonstrating a gradual downward trend.*

### 2. Weekly Seasonality of Demand
![Weekly Seasonality of Demand](outputs/figures/eda_demand_seasonality.png)
*Figure 2: Average Households Served by Week of Year. Demand exhibits a pronounced winter holiday peak (weeks 40-52) and a summer dip, reflecting seasonal utility and food cost pressures.*

### 3. Pearson Correlation Heatmap
![Pearson Correlation Heatmap](outputs/figures/eda_correlation_matrix.png)
*Figure 3: Pearson Correlation Heatmap. Shows that lagged volunteer hours ($r = -0.00$) and lagged donations ($r = 0.01$) are uncorrelated with client demand, highlighting that operational resources do not scale automatically during demand surges.*

## Key Insights

- **Economic Hardship Directly Drives Demand**: Every 1 percentage point increase in local unemployment increases weekly demand by 17.5 households on average. Every 1 percentage point increase in inflation adds 10.8 households.
- **Emergency Shocks Cause Massive Surges**: Local emergency events generate an immediate and significant surge of **103.9 additional households served** in a given week, representing the single largest operational shock.
- **Predictable Winter Seasonality**: Independent of macroeconomic conditions, weeks falling in holiday months (November and December) see a baseline demand spike of **66.5 households per week**.
- **Capacity Inelasticity**: Lagged volunteer hours and donations have zero correlation with client demand spikes. Proactive planning is required to build operational buffers since community resources do not scale automatically.

## Recommendations

1. **Proactive Volunteer Staffing**: Establish a seasonal volunteer staffing plan that increases volunteer targets by **15-20% during November and December** to handle the predictable seasonal winter holiday surge (+66.5 households/week).
2. **Emergency Stock Buffers**: Maintain a reserve of at least 150 pre-packed food boxes separate from daily inventory to handle sudden emergency-driven demand spikes (+104 households).

3. **Economic Warning System**: Monitor local unemployment and inflation rates. Trigger bulk food purchases **3–6 months in advance** if regional unemployment rises by 2% or more, to offset a projected caseload increase of ~35 households per week.
4. **Severe Weather Coordination**: Align distributions with local cooling and warming shelters during weeks with weather severity indices of **7 or higher**, anticipating weather-driven demand increases of 8.0 households per unit.

## Tools Used

- **R (v4.x)**
  - `tidyverse` (data wrangling & visualization)
  - `broom` (statistical model tidying)
  - `performance` (model performance metrics & multicollinearity checks)
  - `skimr` & `janitor` (data auditing & cleaning)
- **Quarto** (dynamic report generation)
- **RStudio**


## Reproducibility

Detailed execution instructions, scripts, and report-generation steps are available in the project documentation.


## Author

**Michael Raney**
*Data Analyst | Applied Statistician | Nonprofit Analytics*
