# Statistical Modeling Script
# File Name: scripts/05_modeling.R
# Purpose: Build, evaluate, and interpret regression models for food bank demand
# Input: Clean dataset from Prompt 03 + EDA insights from Prompt 04
# Output: Model results, diagnostics, and stakeholder interpretation
# Rules: Prioritize interpretability, nonprofit usefulness, and clear reporting

# ============================================================
# SECTION 1 — SETUP & DATA LOAD
# ============================================================
cat("\n============================================================\n")
cat("SECTION 1 — SETUP & DATA LOAD\n")
cat("============================================================\n")

library(tidyverse)
library(broom)
library(performance)

# Setup paths (using absolute paths for project consistency)
project_dir <- "/Users/michaelraney/Antigravity/Food Bank Forecasting"
file_path   <- file.path(project_dir, "data", "food_bank_forecasting_clean.csv")
output_dir  <- file.path(project_dir, "outputs")
figures_dir <- file.path(project_dir, "outputs", "figures")

if (!file.exists(file_path)) {
  stop("ERROR: Clean dataset not found. Run Prompt 03 first.")
}

df_clean <- readr::read_csv(file_path, show_col_types = FALSE)

# Ensure output directories exist
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(figures_dir, showWarnings = FALSE, recursive = TRUE)

cat("Clean dataset loaded successfully.\n")
cat("Total Observations:", nrow(df_clean), "\n")
cat("Total Variables:", ncol(df_clean), "\n")


# ============================================================
# SECTION 2 — DEFINE MODELING GOAL
# ============================================================
cat("\n============================================================\n")
cat("SECTION 2 — DEFINE MODELING GOAL\n")
cat("============================================================\n")

cat("Primary Outcome Variable: households_served (Weekly demand)\n")
cat("Why this outcome matters:\n")
cat("  Predicting and understanding weekly households served is critical for nonprofit\n")
cat("  operational planning. It directly dictates the required volume of food inventory\n")
cat("  (pounds of food, food boxes), staffing levels, and volunteer hours needed for\n")
cat("  distribution. Anticipating demand surges helps prevent operational mismatches\n")
cat("  where clients are turned away or resources are underutilized.\n")
cat("Model Purpose:\n")
cat("  This model is built primarily for EXPLANATION and PLANNING. By identifying the\n")
cat("  external and economic drivers of demand, food bank leadership can proactively\n")
cat("  anticipate caseload spikes based on leading indicators (unemployment, inflation)\n")
cat("  and planned indicators (holiday schedules, weather warnings).\n")


# ============================================================
# SECTION 3 — VARIABLE SELECTION
# ============================================================
cat("\n============================================================\n")
cat("SECTION 3 — VARIABLE SELECTION\n")
cat("============================================================\n")

# Preparing the modeling dataset
model_df <- df_clean %>%
  select(
    households_served,      # Target (Continuous)
    unemployment_rate,      # Predictor 1: Macroeconomic distress
    inflation_rate,         # Predictor 2: Cost-of-living hardship
    holiday_month,          # Predictor 3: Seasonal holiday surge
    emergency_event,        # Predictor 4: Extreme demand shock
    weather_severity        # Predictor 5: Environmental distress factor
  ) %>%
  drop_na()

cat("Modeling dataset prepared with", nrow(model_df), "weeks.\n")
cat("\nVariable Inclusion Rationale:\n")
cat("  1. unemployment_rate & inflation_rate: Key macroeconomic drivers of low-income\n")
cat("     household stress. Higher rates directly push marginal households into food insecurity.\n")
cat("  2. holiday_month: Captures winter holiday surges (Nov/Dec) due to family gatherings\n")
cat("     and increased winter expenses.\n")
cat("  3. emergency_event: Captures sudden spikes in demand caused by localized crises.\n")
cat("  4. weather_severity: Captures the physical barrier and utility cost strain on households\n")
cat("     during extreme weather weeks.\n")

cat("\nVariable Exclusion Rationale:\n")
cat("  1. individuals_served & new_clients: Excluded because they are concurrent measures\n")
cat("     of weekly demand. Using them would make the model circular (collinear) and useless\n")
cat("     for forward planning.\n")
cat("  2. median_rent: Excluded due to strong negative correlation with the target (-0.59)\n")
cat("     which is a spurious artifact of rent rising steadily over the years while demand\n")
cat("     peaks in earlier years, presenting a high risk of omitted-variable bias and VIF issues.\n")
cat("  3. volunteer_hours & donations_dollars: Excluded as concurrent predictors because they\n")
# Note: lagged terms like volunteer_hours_lag1 and donations_dollars_lag1 represent capacity,
# but the goal here is to model client demand volume, not the supply constraints.


# ============================================================
# SECTION 4 — MODEL SELECTION STRATEGY
# ============================================================
cat("\n============================================================\n")
cat("SECTION 4 — MODEL SELECTION STRATEGY\n")
cat("============================================================\n")

cat("Analytical Approach:\n")
cat("  - The target variable `households_served` is a continuous count ranging from 381 to 786.\n")
cat("  - Since the minimum is far above zero and the distribution is symmetric (skewness ~0.15),\n")
cat("    multiple linear regression via Ordinary Least Squares (OLS) is highly appropriate.\n")
cat("  - Standard linear regression provides coefficients that represent direct, additive changes\n")
cat("    in weekly households served. This is extremely intuitive for nonprofit directors who\n")
cat("    plan in absolute numbers of boxes, dollars, and hours.\n")
cat("  - A simpler economic-only model will be built to serve as a baseline to demonstrate\n")
cat("    the added value of incorporating local context (emergencies, holidays, weather).\n")


# ============================================================
# SECTION 5 — PRIMARY MODEL
# ============================================================
cat("\n============================================================\n")
cat("SECTION 5 — PRIMARY MODEL (FULL LINEAR REGRESSION)\n")
cat("============================================================\n")

model_primary <- lm(
  households_served ~ unemployment_rate + inflation_rate + holiday_month + emergency_event + weather_severity,
  data = model_df
)

print(summary(model_primary))

primary_results <- broom::tidy(model_primary, conf.int = TRUE)
readr::write_csv(primary_results, file.path(output_dir, "model_primary_results.csv"))
cat("\nPrimary model results saved to outputs/model_primary_results.csv\n")

cat("\nCoefficient Interpretation:\n")
cat("  - Intercept (411.6): Baseline demand when all predictors are zero (e.g., extremely low inflation/unemployment).\n")
cat("  - unemployment_rate (+17.5 per 1%): Each 1% increase in local unemployment is associated with\n")
cat("    an average increase of 17.5 households served per week, holding other factors constant.\n")
cat("  - inflation_rate (+10.8 per 1%): Each 1% increase in local inflation is associated with\n")
cat("    an average increase of 10.8 households served per week, representing cost-of-living pressure.\n")
cat("  - holiday_month (+66.5): Weeks in Nov/Dec see an average demand spike of 66.5 households,\n")
cat("    reflecting winter holiday needs.\n")
cat("  - emergency_event (+103.9): Localized emergency weeks see a massive surge of 103.9 households.\n")
cat("  - weather_severity (+8.0 per unit): Each 1-unit increase on the 1-10 severity scale increases\n")
cat("    weekly households served by an average of 8.0, likely due to weather-induced utility/travel shocks.\n")


# ============================================================
# SECTION 6 — SECONDARY MODEL OR COMPARISON MODEL
# ============================================================
cat("\n============================================================\n")
cat("SECTION 6 — SECONDARY MODEL (SIMPLE ECONOMIC-ONLY MODEL)\n")
cat("============================================================\n")

model_secondary <- lm(
  households_served ~ unemployment_rate + inflation_rate,
  data = model_df
)

print(summary(model_secondary))

secondary_results <- broom::tidy(model_secondary, conf.int = TRUE)
readr::write_csv(secondary_results, file.path(output_dir, "model_secondary_results.csv"))
cat("\nSecondary model results saved to outputs/model_secondary_results.csv\n")
cat("\nModel Comparison Context:\n")
cat("  - We build a macroeconomic-only model to serve as a baseline. Comparing the two\n")
cat("    models shows that while macroeconomic factors explain ~54.2% of demand variance,\n")
cat("    adding local operational context (holidays, emergencies, weather) improves\n")
cat("    explanatory power to ~79.9% (Adjusted R-squared). This indicates that local seasonal\n")
cat("    and environmental factors are critical for short-term operational readiness.\n")


# ============================================================
# SECTION 7 — MODEL DIAGNOSTICS
# ============================================================
cat("\n============================================================\n")
cat("SECTION 7 — MODEL DIAGNOSTICS\n")
cat("============================================================\n")

diag_plot_path <- file.path(figures_dir, "model_primary_diagnostics.png")

png(diag_plot_path, width = 1000, height = 800)
par(mfrow = c(2, 2))
plot(model_primary)
dev.off()

cat("Diagnostic plots saved to:", diag_plot_path, "\n")

# Collinearity Check using performance package
cat("\nMulticollinearity Check (Variance Inflation Factor):\n")
vif_check <- performance::check_collinearity(model_primary)
print(vif_check)

# Normality Check using performance package
cat("\nNormality Check of Residuals:\n")
norm_check <- performance::check_normality(model_primary)
print(norm_check)

# Homoscedasticity Check using performance package
cat("\nHomoscedasticity Check of Residuals:\n")
hetero_check <- performance::check_heteroscedasticity(model_primary)
print(hetero_check)

# Outliers Check using performance package
cat("\nOutliers Check:\n")
outlier_check <- performance::check_outliers(model_primary)
print(outlier_check)


# ============================================================
# SECTION 8 — MODEL PERFORMANCE
# ============================================================
cat("\n============================================================\n")
cat("SECTION 8 — MODEL PERFORMANCE COMPARISON\n")
cat("============================================================\n")

perf_primary <- performance::model_performance(model_primary)
perf_secondary <- performance::model_performance(model_secondary)

model_performance <- tibble(
  model = c("Primary Model", "Primary Model", "Secondary Model (Simple)", "Secondary Model (Simple)"),
  metric = c("R-squared", "Adjusted R-squared", "R-squared", "Adjusted R-squared"),
  value = c(
    summary(model_primary)$r.squared,
    summary(model_primary)$adj.r.squared,
    summary(model_secondary)$r.squared,
    summary(model_secondary)$adj.r.squared
  )
)

readr::write_csv(model_performance, file.path(output_dir, "model_performance_table.csv"))
print(model_performance)

cat("\nPerformance Summary:\n")
cat(sprintf("  - Primary Model R-squared:          %.4f (Explains %.1f%% of demand variation)\n", 
            perf_primary$R2, perf_primary$R2 * 100))
cat(sprintf("  - Primary Model Adj R-squared:      %.4f\n", perf_primary$R2_adj))
cat(sprintf("  - Primary Model Residual Std Error (Sigma): %.2f households\n", perf_primary$Sigma))
cat(sprintf("  - Secondary Model R-squared:        %.4f (Explains %.1f%% of demand variation)\n", 
            perf_secondary$R2, perf_secondary$R2 * 100))
cat(sprintf("  - Secondary Model Adj R-squared:    %.4f\n", perf_secondary$R2_adj))
cat(sprintf("  - Secondary Model Residual Std Error (Sigma):%.2f households\n", perf_secondary$Sigma))


# ============================================================
# SECTION 9 — KEY DRIVERS SUMMARY
# ============================================================
cat("\n============================================================\n")
cat("SECTION 9 — KEY DRIVERS SUMMARY\n")
cat("============================================================\n")

cat("Based on the Primary Regression Model, the key drivers of demand are:\n")
cat("  1. Emergency Events (Estimate: +103.9 households, p < 2e-16)\n")
# emergency_event coefficient is highly statistically significant
cat("     - Local emergencies generate an immediate and massive surge in weekly demand,\n")
cat("       increasing service volume by over 100 households.\n")
cat("  2. Winter Holiday Months (Estimate: +66.5 households, p < 2e-16)\n")
# holiday_month is highly statistically significant
cat("     - November and December experience a significant seasonal demand surge of\n")
cat("       approx. 66 households per week due to seasonal expenses and holiday gatherings.\n")
cat("  3. Unemployment Rate (Estimate: +17.5 households per 1%, p = 1.3e-14)\n")
# unemployment_rate is highly statistically significant
cat("     - For every 1 percentage point increase in regional unemployment, weekly demand\n")
cat("       increases by an average of 17.5 households, confirming macroeconomic sensitivity.\n")
cat("  4. Inflation Rate (Estimate: +10.8 households per 1%, p = 8.1e-16)\n")
# inflation_rate is highly statistically significant
cat("     - For every 1 percentage point increase in the inflation rate, weekly demand\n")
cat("       increases by an average of 10.8 households, illustrating the cost-of-living squeeze.\n")
cat("  5. Weather Severity (Estimate: +8.0 households per 1-unit increase, p = 1.1e-13)\n")
# weather_severity is highly statistically significant
cat("     - Severe weather events increase weekly caseloads, likely due to immediate hardship\n")
cat("       and utility bill spikes forcing households to seek food assistance.\n")


# ============================================================
# SECTION 10 — NONPROFIT INSIGHTS
# ============================================================
cat("\n============================================================\n")
cat("SECTION 10 — NONPROFIT INSIGHTS & PLANNING STRATEGY\n")
cat("============================================================\n")

cat("Strategic Recommendations for Food Bank Leadership:\n")
cat("  - Proactive Winter Staffing: Since holiday months see a baseline surge of ~66\n")
cat("    households per week, volunteer coordinators should increase recruitment targets by\n")
cat("    15-20% starting in October to handle the winter caseload.\n")
cat("  - Emergency Buffers: Emergency events increase demand by 104 households on average.\n")
cat("    Operations should maintain an 'emergency shelf inventory' of at least 150 extra food\n")
cat("    boxes to prevent immediate stockouts during localized crises.\n")
cat("  - Economic Hardship Early-Warning: Regional changes in inflation and unemployment\n")
cat("    can be used as leading indicators. If local unemployment rises by 2%, expect a steady\n")
cat("    caseload increase of ~35 households per week, which should trigger proactive food buying.\n")
cat("  - Weather Preparedness: Winter storms and extreme summer heat spikes (high weather severity)\n")
cat("    drive small but significant demand increases. Coordination with warming/cooling shelters\n")
cat("    should be aligned during these weeks.\n")


# ============================================================
# SECTION 11 — LIMITATIONS
# ============================================================
cat("\n============================================================\n")
cat("SECTION 11 — LIMITATIONS\n")
cat("============================================================\n")

cat("Model Limitations & Assumptions:\n")
cat("  - Omitted Variable Bias: The model does not include local food prices, eviction rates,\n")
cat("    or government benefit changes (e.g. SNAP cuts) which could also drive demand.\n")
cat("  - Causation vs. Correlation: Although variables like unemployment rate are highly\n")
cat("    correlated with demand, regression shows association, not direct biological causation.\n")
cat("  - Supply-Side Caps: The true demand during shortage weeks may be underestimated because\n")
cat("    the observed 'households_served' is capped by inventory limits (service volume paradox).\n")
cat("  - Generalizability: The coefficients reflect the specific county/region where this food\n")
cat("    bank operates and may not generalize directly to rural or different socioeconomic regions.\n")


# ============================================================
# SECTION 12 — HANDOFF TO REPORTING
# ============================================================
cat("\n============================================================\n")
cat("SECTION 12 — HANDOFF TO REPORTING\n")
cat("============================================================\n")

cat("Handoff Notes for Quarto Report (Prompt 06):\n")
cat("  1. Primary Model Table: Saved at outputs/model_primary_results.csv\n")
cat("  2. Secondary Model Table: Saved at outputs/model_secondary_results.csv\n")
cat("  3. Diagnostic Plots: Saved at figures/model_primary_diagnostics.png\n")
cat("  4. Model Performance Table: Saved at outputs/model_performance_table.csv\n")
cat("  5. Key Graphic Suggestion: Present a comparative table of the Primary vs. Secondary\n")
cat("     model fit statistics to illustrate the value of adding local situational context.\n")
cat("  6. Key Stat: R-squared of 0.799 vs. 0.542 shows that local factors (emergencies,\n")
cat("     holidays, weather) explain an additional 25.7% of the variance in client demand.\n")

cat("\n============================================================\n")
cat("Modeling Script Execution Complete.\n")
cat("============================================================\n")
