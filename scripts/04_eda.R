# Exploratory Data Analysis (EDA) Script
# File Name: scripts/04_eda.R
# Purpose: Generate visualizations and print summaries for the Master EDA Report.

library(here)
library(tidyverse)
library(skimr)
library(lubridate)
library(scales)

# Setup paths
file_path <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/data/food_bank_forecasting_clean.csv"
output_dir <- "/Users/michaelraney/Antigravity/Food Bank Forecasting/outputs/figures"
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

# Custom color palette (modern, professional aesthetics)
primary_color <- "#4F46E5"    # Indigo
secondary_color <- "#10B981"  # Emerald
accent_color <- "#F59E0B"     # Amber
danger_color <- "#EF4444"     # Rose
neutral_dark <- "#1F2937"     # Dark Slate
neutral_light <- "#F3F4F6"    # Cool Grey

# Custom ggplot theme
theme_custom <- function() {
  theme_minimal(base_size = 11) +
    theme(
      plot.title = element_text(face = "bold", size = 13, color = neutral_dark, margin = margin(b = 10)),
      plot.subtitle = element_text(size = 10, color = "#6B7280", margin = margin(b = 15)),
      axis.title = element_text(face = "bold", size = 10, color = neutral_dark),
      axis.text = element_text(size = 9, color = "#4B5563"),
      panel.grid.major = element_line(color = "#E5E7EB"),
      panel.grid.minor = element_blank(),
      legend.title = element_text(face = "bold", size = 9, color = neutral_dark),
      legend.text = element_text(size = 9, color = "#4B5563"),
      strip.background = element_rect(fill = neutral_light, color = NA),
      strip.text = element_text(face = "bold", size = 9, color = neutral_dark, margin = margin(t = 5, b = 5)),
      plot.margin = margin(15, 15, 15, 15)
    )
}

# ============================================================
# SECTION 1 — SETUP & DATA LOAD
# ============================================================
cat("\n=== SECTION 1 — SETUP & DATA LOAD ===\n")
if (!file.exists(file_path)) {
  stop("ERROR: Clean dataset not found. Run Prompt 2 first.")
}

df_clean <- readr::read_csv(file_path, show_col_types = FALSE)

df_clean <- df_clean %>%
  mutate(week_start_date = as.Date(week_start_date))
cat("Data loaded for EDA.\n")
cat("Rows:", nrow(df_clean), " Columns:", ncol(df_clean), "\n")

# ============================================================
# SECTION 2 — DATA OVERVIEW
# ============================================================
cat("\n=== SECTION 2 — DATA OVERVIEW ===\n")
print(skimr::skim(df_clean))

# ============================================================
# SECTION 3 — TARGET VARIABLE ANALYSIS
# ============================================================
cat("\n=== SECTION 3 — TARGET VARIABLE ANALYSIS ===\n")
target_var <- "households_served"

# Custom base R skewness helper
skewness <- function(x) {
  n <- length(x)
  m3 <- sum((x - mean(x))^3) / n
  s3 <- sd(x)^3
  m3 / s3
}

cat("Summary of", target_var, ":\n")
print(summary(df_clean[[target_var]]))
cat("Standard Deviation:", sd(df_clean[[target_var]]), "\n")
cat("Skewness:", skewness(df_clean[[target_var]]), "\n")

p3 <- df_clean %>%
  ggplot(aes(.data[[target_var]])) +
  geom_histogram(bins = 25, fill = primary_color, color = "white", alpha = 0.85) +
  theme_custom() +
  labs(
    title = "Distribution of Households Served (Weekly Demand)",
    subtitle = "Analysis of central tendency, spread, and skewness in weekly service volume",
    x = "Households Served",
    y = "Count of Weeks"
  )

ggsave(file.path(output_dir, "eda_target_distribution.png"), plot = p3, width = 7, height = 4.5)
cat("Saved eda_target_distribution.png\n")

# ============================================================
# SECTION 4 — UNIVARIATE ANALYSIS (NUMERIC)
# ============================================================
cat("\n=== SECTION 4 — UNIVARIATE ANALYSIS (NUMERIC) ===\n")
numeric_vars_to_plot <- df_clean %>%
  select(where(is.numeric)) %>%
  select(individuals_served, new_clients, repeat_clients, pounds_food_distributed, 
         volunteer_hours, donations_dollars, unemployment_rate, inflation_rate, 
         median_rent, weather_severity, partner_agencies)

p4_num <- numeric_vars_to_plot %>%
  pivot_longer(everything()) %>%
  ggplot(aes(value)) +
  geom_histogram(bins = 30, fill = primary_color, color = "white", alpha = 0.8) +
  facet_wrap(~name, scales = "free", ncol = 4) +
  theme_custom() +
  labs(
    title = "Distributions of Numeric Predictors",
    subtitle = "Univariate analysis of operational, economic, and environmental predictors",
    x = "Value",
    y = "Count of Weeks"
  )

ggsave(file.path(output_dir, "eda_univariate_numeric.png"), plot = p4_num, width = 12, height = 7.5)
cat("Saved eda_univariate_numeric.png\n")

# ============================================================
# SECTION 4 — UNIVARIATE ANALYSIS (CATEGORICAL)
# ============================================================
cat("\n=== SECTION 4 — UNIVARIATE ANALYSIS (CATEGORICAL) ===\n")
binary_vars <- c(
  "holiday_month",
  "school_in_session",
  "emergency_event",
  "inventory_shortage",
  "high_demand_week"
)
binary_vars <- intersect(binary_vars, names(df_clean))

p4_cat <- df_clean %>%
  select(all_of(binary_vars)) %>%
  pivot_longer(everything()) %>%
  ggplot(aes(x = factor(value))) +
  geom_bar(fill = secondary_color, alpha = 0.85, width = 0.6) +
  facet_wrap(~name, scales = "free", ncol = 3) +
  theme_custom() +
  labs(
    title = "Distributions of Binary/Categorical Variables",
    subtitle = "Proportion of weeks across key seasonal, economic, and operational indicators",
    x = "Indicator Value (0 = No, 1 = Yes)",
    y = "Count of Weeks"
  )

ggsave(file.path(output_dir, "eda_univariate_categorical.png"), plot = p4_cat, width = 9, height = 6)
cat("Saved eda_univariate_categorical.png\n")

for (v in binary_vars) {
  cat("\nProportion for", v, ":\n")
  print(prop.table(table(df_clean[[v]])))
}

# ============================================================
# SECTION 5 — Demand Trend & Seasonality Analysis
# ============================================================
cat("\n=== SECTION 5 — Demand Trend & Seasonality Analysis ===\n")

# Trend
p5_trend <- df_clean %>%
  ggplot(aes(as.Date(week_start_date), households_served)) +
  geom_line(color = primary_color, linewidth = 0.8) +
  geom_smooth(method = "loess", color = danger_color, se = FALSE, linetype = "dashed") +
  theme_custom() +
  labs(
    title = "Weekly Households Served Over Time",
    subtitle = "Chronological trend line (blue) with LOESS smoothed trend (red dashed)",
    x = "Date",
    y = "Households Served"
  )

ggsave(file.path(output_dir, "eda_demand_trend.png"), plot = p5_trend, width = 8, height = 4.5)
cat("Saved eda_demand_trend.png\n")

# Seasonality
p5_season <- df_clean %>%
  group_by(week_of_year) %>%
  summarise(avg_demand = mean(households_served)) %>%
  ggplot(aes(week_of_year, avg_demand)) +
  geom_line(color = primary_color, linewidth = 1) +
  geom_point(color = primary_color, size = 1.5) +
  theme_custom() +
  scale_x_continuous(breaks = seq(1, 53, by = 4)) +
  labs(
    title = "Weekly Seasonality of Demand",
    subtitle = "Average households served by ISO week of year",
    x = "Week of Year",
    y = "Average Households Served"
  )

ggsave(file.path(output_dir, "eda_demand_seasonality.png"), plot = p5_season, width = 8, height = 4.5)
cat("Saved eda_demand_seasonality.png\n")

# Predictors
predictor_vars <- c(
  "unemployment_rate",
  "inflation_rate",
  "median_rent"
)
predictor_vars <- intersect(predictor_vars, names(df_clean))

p5_preds <- df_clean %>%
  select(all_of(c("households_served", predictor_vars))) %>%
  pivot_longer(
    cols = -households_served,
    names_to = "predictor",
    values_to = "value"
  ) %>%
  ggplot(aes(value, households_served)) +
  geom_point(color = primary_color, alpha = 0.5) +
  geom_smooth(method = "lm", color = danger_color, se = FALSE) +
  facet_wrap(~ predictor, scales = "free_x", ncol = 3) +
  theme_custom() +
  labs(
    title = "Demand vs. Economic Predictors",
    subtitle = "Scatter plots of households served against key economic indicators with linear fit",
    x = "Predictor Value",
    y = "Households Served"
  )

ggsave(file.path(output_dir, "eda_predictor_relationships.png"), plot = p5_preds, width = 11, height = 4)
cat("Saved eda_predictor_relationships.png\n")

# Lag Relationship
df_clean_lag <- df_clean %>%
  arrange(week_start_date) %>%
  mutate(lag_1 = lag(households_served))

p5_lag <- ggplot(df_clean_lag, aes(lag_1, households_served)) +
  geom_point(color = primary_color, alpha = 0.5) +
  geom_smooth(method = "lm", color = danger_color) +
  theme_custom() +
  labs(
    title = "Autocorrelation: Current vs. Lag-1 Demand",
    subtitle = "Weekly households served plotted against the previous week's households served",
    x = "Lag-1 Households Served (t-1)",
    y = "Households Served (t)"
  )

ggsave(file.path(output_dir, "eda_lag_relationship.png"), plot = p5_lag, width = 6, height = 4.5)
cat("Saved eda_lag_relationship.png\n")

cor_lag <- cor(df_clean_lag$lag_1, df_clean_lag$households_served, use = "complete.obs")
cat("Lag-1 Autocorrelation:", cor_lag, "\n")

# ============================================================
# SECTION 6 — CORRELATION ANALYSIS
# ============================================================
cat("\n=== SECTION 6 — CORRELATION ANALYSIS ===\n")
numeric_df <- df_clean %>% select(where(is.numeric))

cor_matrix <- cor(numeric_df, use = "complete.obs")
cor_df <- as.data.frame(as.table(cor_matrix))

p6 <- ggplot(cor_df, aes(Var1, Var2, fill = Freq)) +
  geom_tile() +
  geom_text(aes(label = round(Freq, 2)), size = 2.5, color = "black") +
  scale_fill_gradient2(low = danger_color, high = secondary_color, mid = "white", 
                       midpoint = 0, limit = c(-1, 1), space = "Lab", name = "Pearson\nCorr") +
  theme_custom() +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1, vjust = 1),
    axis.title = element_blank()
  )

ggsave(file.path(output_dir, "eda_correlation_matrix.png"), plot = p6, width = 12, height = 10)
cat("Saved eda_correlation_matrix.png\n")

cor_target <- cor_matrix["households_served", ]
cat("\nCorrelations with households_served:\n")
print(sort(cor_target, decreasing = TRUE))

# Diagnostic model to check for multicollinearity (VIF)
lm_diagnostic <- lm(households_served ~ unemployment_rate + inflation_rate + median_rent + volunteer_hours_lag1 + donations_dollars_lag1, data = df_clean)
vif_values <- car::vif(lm_diagnostic)
cat("\nVIF Values:\n")
print(vif_values)

# Visual check for interaction effects (helps determine if interaction terms are needed in Linear Regression)
p6_interaction <- df_clean %>%
  mutate(inflation_level = cut_number(inflation_rate, 3, labels = c("Low", "Medium", "High"))) %>%
  ggplot(aes(unemployment_rate, households_served, color = inflation_level)) +
  geom_point(alpha = 0.6) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_color_manual(values = c(secondary_color, accent_color, primary_color)) +
  theme_custom() +
  labs(
    title = "Interaction Effect Check: Unemployment vs. Demand by Inflation level",
    subtitle = "Checking for interaction between unemployment rate and inflation level on households served",
    x = "Unemployment Rate (%)",
    y = "Households Served",
    color = "Inflation Level"
  )

ggsave(file.path(output_dir, "eda_interaction_check.png"), plot = p6_interaction, width = 8, height = 5)
cat("Saved eda_interaction_check.png\n")

# ============================================================
# SECTION 7 — Risk Segmentation
# ============================================================
cat("\n=== SECTION 7 — Risk Segmentation ===\n")
seg_res <- df_clean %>%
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

print(as.data.frame(seg_res))
cat("\nEDA Process complete.\n")
