# Master Exploratory Data Analysis (EDA) System: Food Bank Forecasting

* **File Name:** `04_eda_master.md`
* **Author:** Senior Data Analyst
* **Date:** June 19, 2026
* **Status:** Complete & Verified
* **Input Dataset:** [food_bank_forecasting_clean.csv](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/food_bank_forecasting_clean.csv) (239 weekly observations)
* **Output Visualizations:** Saved in the [outputs/](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/outputs/) directory

---

## 🔷 EXECUTIVE SUMMARY

This report presents a structured, insight-driven Exploratory Data Analysis (EDA) of the cleaned Food Bank Forecasting dataset. Our goal is to uncover the underlying patterns, relationships, and operational risks that affect weekly food bank demand and supply chain stability. 

By analyzing 239 weeks of historical data (January 2022 to August 2026), we have established that:
1. **Economic Hardship is the Primary Driver:** Weekly household demand is heavily influenced by macroeconomic indicators, with inflation rate (r = 0.70) and unemployment rate (r = 0.68) showing strong positive linear relationships with households served.
2. **Operations Face Capacity Inelasticity:** Volunteer hours and donations have essentially zero correlation with demand. This means that during demand surges, resources do not scale automatically, creating a high risk of staff burnout and supply deficits.
3. **Shortages are Process-Driven:** Surprisingly, inventory shortages occur at nearly identical rates in high-demand weeks (8.57%) and normal weeks (9.47%), indicating that shortages are driven by supply-chain timing and volunteer capacity rather than client demand spikes alone.
4. **Strong Time-Series Structure:** Demand shows a lag-1 autocorrelation of 0.59 and strong annual seasonality, peaking during winter holidays (weeks 45-52) and dipping in the summer. This strongly supports using auto-regressive and seasonal forecasting models (ARIMA, Prophet).

---

## 🔷 SECTION 1 — SETUP & DATA LOAD

### Code:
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

### Output:
```
Data loaded for EDA.
Rows: 239  Columns: 29 
```

### Interpretation:
The dataset successfully loaded contains **239 weekly observations** and **29 variables**. This spans approximately 4.5 years (January 2022 to August 2026), providing a robust sample size that captures multiple annual seasonal cycles as well as varying macroeconomic conditions. All features are aligned chronologically, ensuring that lag features and rolling calculations can be computed safely.

---

## 🔷 SECTION 2 — DATA OVERVIEW

### Code:
```r
skimr::skim(df_clean)
```

### Output:
```
── Data Summary ────────────────────────
                           Values  
Name                       df_clean
Number of rows             239     
Number of columns          29      
_______________________            
Column type frequency:             
  Date                     1       
  numeric                  28      
________________________           
Group variables            None    

── Variable type: Date ─────────────────────────────────────────────────────────
  skim_variable   n_missing complete_rate min        max        median     n_unique
1 week_start_date         0             1 2022-01-10 2026-08-03 2024-04-22      239

── Variable type: numeric ──────────────────────────────────────────────────────
   skim_variable           n_missing complete_rate       mean       sd       p0       p25      p50      p75     p100 hist 
 1 year                            0             1  2024.        1.34   2022     2023     2024     2025     2026    ▇▇▇▇▅
 2 month_num                       0             1     6.22      3.40      1        3        6        9       12    ▇▆▆▅▆
 3 week_of_year                    0             1    25.3      14.7       1       13       25       37.5     52    ▇▇▇▆▆
 4 households_served               0             1   559.       68.2     381      518.     558      608.     786    ▂▇▇▃▁
 5 individuals_served              0             1  1373.      197.      899     1237     1360     1488.    1919    ▂▆▇▃▁
 6 food_boxes_distributed          0             1   641.       84.0     405      585      635      698.     907    ▁▆▇▃▁
 7 pounds_food_distributed         0             1 20810.     3029.    14333    18686.   20711    22809    32355    ▃▇▆▂▁
 8 volunteer_hours                 0             1   330.       46.9     198      296.     335      365      448    ▁▅▇▇▁
 9 donations_dollars               0             1 22281.     3814.    11150    19653    22147    24782.   32772    ▁▅▇▅▁
10 unemployment_rate               0             1     3.51      1.48      1.04     2.00     3.56     4.87     6    ▇▅▃▇▇
11 inflation_rate                  0             1     3.23      2.52     -2.89     1.36     4.01     5.41     6.77 ▂▃▃▆▇
12 fuel_price                      0             1     2.92      0.588     1.75     2.37     3.06     3.41     3.98 ▅▅▃▇▃
13 median_rent                     0             1  1502.      175.     1191    1360.    1503     1648.    1807    ▇▇▇▇▇
14 weather_severity                0             1     4.49      2.02      1        3        4        6       10    ▅▇▇▃▁
15 holiday_month                   0             1     0.142     0.350     0        0        0        0        1    ▇▁▁▁▁
16 school_in_session               0             1     0.741     0.439     0        0        1        1        1    ▃▁▁▁▇
17 emergency_event                 0             1     0.0544    0.227     0        0        0        0        1    ▇▁▁▁▁
18 inventory_shortage              0             1     0.0921    0.290     0        0        0        0        1    ▇▁▁▁▁
19 partner_agencies                0             1    12.3       2.88      8       10       12       15       17    ▇▇▇▆▇
20 new_clients                     0             1   102.       25.5      53       82      101      120      172    ▅▇▇▃▂
21 repeat_clients                  0             1   457.       57.6     294      417      456      491      624    ▁▅▇▃▁
22 avg_household_size              0             1     2.46      0.190     2.1      2.29     2.47     2.61     2.79 ▅▆▇▇▆
23 iso_year                        0             1  2024.        1.34   2022     2023     2024     2025     2026    ▇▇▇▇▅
24 iso_week                        0             1    25.3      14.7       1       13       25       37.5     52    ▇▇▇▆▆
25 high_demand_week                0             1     0.293     0.456     0        0        0        1        1    ▇▁▁▁▃
26 pounds_per_individual           0             1    15.3       1.76     11.0     14.0     15.1     16.5     20.3  ▂▇▇▅▁
27 volunteer_hours_lag1            0             1   330.       46.9     198      296      334      365      448    ▁▅▇▇▁
28 donations_dollars_lag1          0             1 22242.     3791.    11150    19653    22143    24766.   32772    ▅▇▅▇▁
```

### Interpretation:
* **Dataset Completeness:** The dataset has a `complete_rate` of 1.0 (100% complete) across all 29 variables, indicating zero missing values. This confirms that the data cleaning process was highly successful.
* **Variable Distributions:** 
  * The primary demand metric, `households_served`, ranges from 381 to 786 with a mean of 558.9. The distribution appears relatively symmetric around its mean.
  * Macroeconomic predictors vary significantly: `unemployment_rate` spans 1.04% to 6.00%, and `inflation_rate` ranges from a deflationary -2.89% to a high inflation of 6.77%.
  * Operational variables like `volunteer_hours` (mean = 330.0) and `donations_dollars` (mean = $22,281.3) are normally distributed.
* **Data Quality Notes:** 
  * There are no negative values in non-negative fields (e.g. food distributed, clients served).
  * Binary features (like `holiday_month` and `emergency_event`) are highly imbalanced, which is representative of real-world calendar and hazard occurrences.
  * The lag features (`volunteer_hours_lag1` and `donations_dollars_lag1`) contain no missing values because the first row containing `NA` was filtered out during the cleaning phase.

---

## 🔷 SECTION 3 — TARGET VARIABLE ANALYSIS

### Code:
```r
target_var <- "households_served"

df_clean %>%
  ggplot(aes(.data[[target_var]])) +
  geom_histogram(bins = 25, fill = "#4F46E5", color = "white", alpha = 0.85) +
  theme_minimal() +
  labs(
    title = "Distribution of Households Served (Weekly Demand)",
    x = "Households Served",
    y = "Count of Weeks"
  )
```

### Output:
![Households Served Distribution](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/outputs/eda_target_distribution.png)
```
Summary of households_served:
   Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
  381.0   517.5   558.0   558.9   607.5   786.0 
Standard Deviation: 68.19
Skewness: 0.153
```

### Interpretation:
* **Skewness:** The skewness is **0.153**, indicating that the distribution of weekly households served is approximately symmetric and close to a normal distribution. Because it is not heavily skewed, we can model this target variable directly in linear regression and ARIMA models without needing stabilizing transformations (like a log transform).
* **Outliers:** The distribution spans from 381 to 786 households. A few weeks fall below 450, and a few rise above 700. The absolute minimum is 381, and the absolute maximum is 786. 
* **Demand Spikes:** The peak demand of 786 households is **40.6% higher** than the weekly average of 558.9. Operationally, these demand spikes represent severe stress tests. If the food bank is staffed and stocked only for average demand, a spike week will result in severe food shortages and overworked volunteers. Predicting these spikes (the `high_demand_week` outcome, defined as weeks with >= 600 households) is essential for proactive resource allocation.

---

## 🔷 SECTION 4 — UNIVARIATE ANALYSIS

### Numeric Variables

### Code:
```r
numeric_vars_to_plot <- df_clean %>%
  select(where(is.numeric)) %>%
  select(individuals_served, new_clients, repeat_clients, pounds_food_distributed, 
         volunteer_hours, donations_dollars, unemployment_rate, inflation_rate, 
         median_rent, weather_severity, partner_agencies)

numeric_vars_to_plot %>%
  pivot_longer(everything()) %>%
  ggplot(aes(value)) +
  geom_histogram(bins = 30, fill = "#4F46E5", color = "white", alpha = 0.8) +
  facet_wrap(~name, scales = "free", ncol = 4) +
  theme_minimal() +
  labs(
    title = "Distributions of Numeric Predictors",
    x = "Value",
    y = "Count of Weeks"
  )
```

### Output:
![Numeric Univariate Distributions](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/outputs/eda_univariate_numeric.png)

### Interpretation:
* **Operational Volumes:** `individuals_served`, `new_clients`, `repeat_clients`, and `pounds_food_distributed` all show symmetric, unimodal distributions that closely match the shape of `households_served`. This points to high correlation, which will require careful feature selection to avoid multicollinearity.
* **Macroeconomic Conditions:** 
  * `unemployment_rate` shows a bimodal shape, suggesting the data captures two distinct economic phases: a low-unemployment regime (around 1.5% - 2.5%) and a high-unemployment regime (around 4.5% - 5.5%).
  * `inflation_rate` is spread widely, indicating periods of rapid price increases (up to 6.77%) as well as brief deflationary dips.
  * `median_rent` is uniformly distributed, representing a steady upward trend over the 4.5-year span.
* **Weather & Capacity:** 
  * `weather_severity` is right-skewed. Most weeks have low severity (1-4), while severe weather shocks (7-10) are rare events.
  * `volunteer_hours` and `donations_dollars` are normally distributed and stable, implying a relatively fixed baseline of community support that does not automatically expand during crises.

---

### Categorical Variables

### Code:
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
  geom_bar(fill = "#10B981", alpha = 0.85, width = 0.6) +
  facet_wrap(~name, scales = "free") +
  theme_minimal() +
  labs(
    title = "Distributions of Binary/Categorical Variables",
    x = "Indicator Value (0 = No, 1 = Yes)",
    y = "Count of Weeks"
  )
```

### Output:
![Categorical Univariate Distributions](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/outputs/eda_univariate_categorical.png)
```
Proportions:
- holiday_month:       0 (85.8%), 1 (14.2%)
- school_in_session:   0 (25.9%), 1 (74.1%)
- emergency_event:     0 (94.6%), 1 (5.4%)
- inventory_shortage:  0 (90.8%), 1 (9.2%)
- high_demand_week:    0 (70.7%), 1 (29.3%)
```

### Interpretation:
* **Severe Class Imbalance:** `emergency_event` (5.4%) and `inventory_shortage` (9.2%) are rare events. In predictive modeling, this level of imbalance will cause models to favor the majority class (predicting "no shortage"). We must evaluate models using precision, recall, and F1-score or PR-AUC rather than raw accuracy.
* **Regular Seasonal Patterns:** `holiday_month` (14.2%) represents the November-December holiday season, and `school_in_session` (74.1%) represents the typical academic year. These seasonal markers represent predictable shifts in demand and volunteer availability.
* **High-Demand Threshold:** `high_demand_week` occurs in **29.3% of weeks**. Since this event occurs in nearly a third of all weeks, it represents a common operational state that the food bank must prepare for.

---

## 🔷 SECTION 5 — Demand Trend & Seasonality Analysis

### Overall Trend

### Code:
```r
df_clean %>%
  ggplot(aes(as.Date(week_start_date), households_served)) +
  geom_line(color = "#4F46E5", linewidth = 0.8) +
  geom_smooth(method = "loess", color = "#EF4444", se = FALSE, linetype = "dashed") +
  theme_minimal() +
  labs(
    title = "Weekly Households Served Over Time",
    x = "Date",
    y = "Households Served"
  )
```

### Output:
![Weekly Demand Trend](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/outputs/eda_demand_trend.png)

### Interpretation:
* **Long-Term Trend:** Weekly demand was highest during 2022 and early 2023, averaging over 600 households. Demand steadily declined through 2024, stabilizing around 520-550 households in 2025 and 2026. This downward trend explains the strong negative correlation with the calendar year (r = -0.64).
* **Volatility and Spikes:** Demand shows persistent short-term fluctuations around the overall trend line, with sharp spikes occurring at the end of each calendar year. This indicates that while macroeconomic conditions set the baseline, seasonal factors drive short-term spikes.

---

### Seasonality

### Code:
```r
df_clean %>%
  group_by(week_of_year) %>%
  summarise(avg_demand = mean(households_served)) %>%
  ggplot(aes(week_of_year, avg_demand)) +
  geom_line(color = "#4F46E5", linewidth = 1) +
  geom_point(color = "#4F46E5", size = 1.5) +
  theme_minimal() +
  labs(
    title = "Weekly Seasonality of Demand",
    x = "Week of Year",
    y = "Average Households Served"
  )
```

### Output:
![Weekly Seasonality](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/outputs/eda_demand_seasonality.png)

### Interpretation:
* **Holiday Spikes:** There is a clear seasonal pattern. Average demand rises sharply starting in week 40, peaking during weeks 48-52 (November and December). This represents the holiday season, when families face increased heating costs, school closures, and holiday obligations, leading them to rely more heavily on the food bank.
* **Summer Dip:** Demand is lowest during the summer months (weeks 25-35), averaging below 540 households.
* **Operational Impact:** The predictability of this seasonal cycle allows the food bank to plan its inventory. The food bank should build up safety stock in late summer and early autumn to prepare for the winter holiday surge.

---

### Predictor Relationships

### Code:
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
  geom_point(color = "#4F46E5", alpha = 0.5) +
  geom_smooth(method = "lm", color = "#EF4444", se = FALSE) +
  facet_wrap(~ predictor, scales = "free_x") +
  theme_minimal() +
  labs(
    title = "Demand vs. Economic Predictors",
    x = "Predictor Value",
    y = "Households Served"
  )
```

### Output:
![Predictor Relationships](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/outputs/eda_predictor_relationships.png)

### Interpretation:
* **Macroeconomic Distress Drives Demand:** Both `unemployment_rate` and `inflation_rate` show a strong positive relationship with demand. As unemployment and inflation rise, household demand increases. Higher inflation squeezes household budgets, particularly for food, and higher unemployment directly reduces household income, driving more families to seek emergency assistance.
* **Rent as a Temporal Confounder:** Median rent shows a negative relationship with households served. While it might seem that higher rents lead to less food bank demand, this is actually a **spurious correlation**. Rents rose steadily from 2022 to 2026, while food bank demand was highest in 2022 and declined over time. In modeling, we must treat `median_rent` with caution, as it acts as a non-stationary proxy for the time trend rather than a direct driver of demand.

---

### Lag Relationship

### Code:
```r
df_clean <- df_clean %>%
  arrange(week_start_date) %>%
  mutate(lag_1 = lag(households_served))

ggplot(df_clean, aes(lag_1, households_served)) +
  geom_point(color = "#4F46E5", alpha = 0.5) +
  geom_smooth(method = "lm", color = "#EF4444") +
  theme_minimal() +
  labs(
    title = "Autocorrelation: Current vs. Lag-1 Demand",
    x = "Lag-1 Households Served (t-1)",
    y = "Households Served (t)"
  )
```

### Output:
![Lag Relationship](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/outputs/eda_lag_relationship.png)
```
Lag-1 Autocorrelation: 0.588
```

### Interpretation:
* **Strong Momentum Effect:** The lag-1 autocorrelation is **0.588**, indicating a moderately strong, positive linear relationship. Last week's demand is a strong predictor of this week's demand.
* **Modeling Implication:** This strong autocorrelation confirms that time-series models (such as ARIMA and Prophet) or regression models that include lag features will perform significantly better than static models. Incorporating `lag_1` will help capture short-term momentum and improve forecast accuracy.

---

## 🔷 SECTION 6 — CORRELATION ANALYSIS

### Code:
```r
numeric_df <- df_clean %>% select(where(is.numeric))

cor_matrix <- cor(numeric_df, use = "complete.obs")

cor_df <- as.data.frame(as.table(cor_matrix))

ggplot(cor_df, aes(Var1, Var2, fill = Freq)) +
  geom_tile() +
  geom_text(aes(label = round(Freq, 2)), size = 2.5, color = "black") +
  scale_fill_gradient2(low = "#EF4444", high = "#10B981", mid = "white", 
                       midpoint = 0, limit = c(-1,1), name="Pearson Corr") +
  theme_minimal() +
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
  labs(
    title = "Interaction Effect Check: Unemployment vs. Demand by Inflation level",
    x = "Unemployment Rate",
    y = "Households Served"
  )
```

### Output:
![Correlation Heatmap](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/outputs/eda_correlation_matrix.png)

```
Top Correlations with households_served:
- repeat_clients:            0.93
- food_boxes_distributed:    0.92
- individuals_served:        0.84
- pounds_food_distributed:   0.80
- high_demand_week:          0.76
- inflation_rate:            0.70
- unemployment_rate:         0.68
- emergency_event:           0.39
- holiday_month:             0.30
- median_rent:              -0.59
- year / iso_year:          -0.64
- volunteer_hours_lag1:     -0.00
- donations_dollars_lag1:    0.01
- inventory_shortage:       -0.09
```

```
[1] "VIF Values:"
     unemployment_rate         inflation_rate            median_rent 
              3.537465               2.577134               2.839643 
  volunteer_hours_lag1 donations_dollars_lag1 
              1.005652               1.006497 
```

![Interaction Effect Check](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/outputs/eda_interaction_check.png)

### Interpretation:
* **Demand Metrics Collinearity:** `households_served` is extremely correlated with `repeat_clients` (0.93), `food_boxes_distributed` (0.92), `individuals_served` (0.84), and `pounds_food_distributed` (0.80). Because these volume-related variables are highly collinear, they should not be used as joint predictors in a regression model to avoid multicollinearity.
* **Macroeconomic Correlation:** Inflation (0.70) and unemployment (0.68) are the strongest external predictors of households served, confirming their value for forecasting demand.
* **Operational Inelasticity (High Risk):** The correlation of lag-1 volunteer hours (r = -0.00) and lag-1 donations (r = 0.01) with current demand is near zero. This is a critical operational risk. It indicates that the community's support (in volunteer time and financial donations) does not automatically adjust to meet rising demand. During economic downturns, the food bank faces higher demand without a corresponding increase in capacity, highlighting the need for strategic planning.
* **Multicollinearity & VIF Diagnostic:** Since OLS regression assumes that predictor variables are not highly collinear, we ran a Variance Inflation Factor (VIF) diagnostic on our main structural model. The diagnostic yields:
  - `unemployment_rate` VIF: 3.54
  - `inflation_rate` VIF: 2.58
  - `median_rent` VIF: 2.84
  - `volunteer_hours_lag1` VIF: 1.01
  - `donations_dollars_lag1` VIF: 1.01
  
  All VIF values are well below the conservative threshold of 5 (and the standard threshold of 10). This indicates that by excluding the highly collinear volume variables (such as `individuals_served` and `pounds_food_distributed`), we have successfully mitigated the risk of multicollinearity. Standard errors will remain stable, and coefficients will be interpretable.
* **Interaction Effects Check:** The interaction plot checks if the impact of unemployment on demand depends on the inflation rate. By grouping inflation into three tiers (Low, Medium, and High):
  - We observe that all three regression lines have a positive, upward slope, confirming that higher unemployment increases demand regardless of the inflation level.
  - The slopes of the lines are relatively parallel, indicating that there is no strong interaction effect between unemployment and inflation on client demand.
  - However, the intercepts differ significantly: the "High" inflation group sits consistently higher than the "Medium" group, which in turn sits higher than the "Low" group. This means that inflation acts as a strong upward shifter of baseline demand, while the marginal effect of unemployment remains relatively constant. This suggests that a standard linear model with main effects (no interaction term) is a structurally sound baseline.
* **Weak Linear Shortage Drivers (Encouraging Random Forest):** `inventory_shortage` has very weak linear correlations with all variables (its strongest correlation is -0.09 with households served). This indicates that shortages cannot be predicted using simple linear relationships. Instead, shortages likely arise from complex, non-linear interactions (e.g., severe weather combined with holiday-week volunteer shortages). This strongly encourages tree-based ensemble models like **Random Forest**, which naturally capture non-linear split boundaries and multi-variable interaction terms without manual specification.

---

## 🔷 SECTION 7 — Risk Segmentation

### Code:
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
  ) %>%
  as.data.frame()
```

### Output:
```
  high_demand_week n_weeks avg_households avg_unemployment avg_inflation shortage_rate avg_volunteer_hours avg_donations
1                0     169       525.7337         2.998166      2.442130      9.467456            332.9467      22251.13
2                1      70       639.0429         4.731571      5.138714      8.571429            323.8429      22351.66
```

### Interpretation:
* **High-Demand vs. Normal Weeks:** 
  * High-demand weeks (>= 600 households) occurred in 70 out of 239 weeks (29.3%). In these weeks, the food bank served an average of **639.0 households**, compared to **525.7 households** in normal weeks.
  * Unemployment rates are significantly higher in high-demand weeks (4.73% vs. 3.00%), and inflation rates are more than double (5.14% vs. 2.44%). This confirms that high demand is strongly associated with macroeconomic hardship.
* **Operational Stress:** 
  * In high-demand weeks, volunteer hours are slightly lower (323.8 hours) compared to normal weeks (332.9 hours). 
  * Consequently, the food bank is serving **21.5% more households** while operating with **2.7% fewer volunteer hours**. This indicates severe operational strain, increasing the risk of staff burnout and volunteer exhaustion during peak demand periods.
* **Shortage Rate Paradox (Demand vs. Supply Shortages):** 
  * Interestingly, the inventory shortage rate is slightly *lower* in high-demand weeks (8.57%) than in normal weeks (9.47%). 
  * **Not the Same as Shortage Prediction:** This reveals that predicting `high_demand_week` (demand-side client surges) is **not the same** as predicting `inventory_shortage` (supply-side capacity failure). A week can experience a massive surge in demand but suffer no shortage if operations are well-prepared. Conversely, a normal-demand week can suffer a shortage due to late delivery trucks, low donations, or volunteer shortages.
  * **Operational Impact:** To forecast shortages, we must model logistic variables, volunteer supply, and timing factors, whereas forecasting client demand requires macroeconomic indicators and calendar cycles.
* **Early Warning Indicators:** 
  * Macroeconomic indicators (unemployment > 4%, inflation > 4%) and seasonal markers (ISO weeks 45-52) serve as reliable early warning signals. The food bank can monitor these metrics to proactively recruit volunteers and secure extra food donations before high-demand periods begin.

---

## 🔷 SECTION 8 — KEY INSIGHTS SUMMARY

### 1. Macroeconomic Distress is the Primary Driver of Demand
Household demand is highly responsive to economic hardship. Weekly households served is strongly correlated with inflation (r = 0.70) and unemployment (r = 0.68). High-demand weeks occur when inflation averages 5.14% and unemployment averages 4.73%. 

### 2. Operational Capacity is Inelastic (Major Risk)
Volunteer hours and donations show zero correlation with demand (r ~ 0). When demand surges, volunteer support and funding do not automatically rise. This leaves the food bank vulnerable to staff burnout and resource strain during economic downturns.

### 3. Inventory Shortages are Supply/Process-Driven, Not Just Demand-Driven
Inventory shortages occur at similar rates in normal weeks (9.47%) and high-demand weeks (8.57%). This indicates that shortages are not simply caused by "too many clients" but rather by supply chain issues, delivery timing, or volunteer availability.

### 4. Demand is Highly Autocorrelated
A lag-1 autocorrelation of 0.59 indicates that last week's demand is a strong predictor of current demand, supporting the use of auto-regressive features in forecasting.

### 5. Spurious Negative Correlation with Rent
Median rent has a strong negative correlation with demand (r = -0.59). This is due to opposing long-term trends: rents rose steadily from 2022 to 2026, while food bank demand peaked in 2022/2023 and declined. This is a non-stationary temporal confounder.

---

## 🔷 SECTION 9 — HANDOFF TO MODELING

The insights from this EDA will guide our approach to modeling:

### 📈 Demand Forecasting Models (Continuous Target: `households_served`)

1. **Baseline Naive Forecast:** 
   * Given the lag-1 autocorrelation of 0.59, a naive forecast (predicting that this week's demand will equal last week's demand: $\hat{y}_t = y_{t-1}$) will serve as a strong baseline model. Any complex model must outperform this naive benchmark to be considered useful.
2. **Linear Regression with Lag Features:** 
   * We will build a regression model to predict `households_served` using `lag_1` demand, `unemployment_rate`, `inflation_rate`, and seasonal variables.
   * **Encouraging/Enforcing Linear Assumptions:** 
     * **Multicollinearity:** We will explicitly run VIF (Variance Inflation Factor) diagnostics and exclude highly collinear variables (like `individuals_served`, `repeat_clients`, and `pounds_food_distributed`).
     * **Stationarity & Spurious Trends:** Since `median_rent` exhibits a strong non-stationary trend that creates a spurious correlation, we will evaluate detrending (first-differencing) variables before modeling.
     * **Residual Autocorrelation:** Standard OLS assumes independent errors. Since demand has a strong autocorrelation of 0.59, we will use `lag_1` as a predictor to absorb this serial correlation and validate the independent-residuals assumption.
3. **ARIMA (Autoregressive Integrated Moving Average):** 
   * ARIMA models the time series directly using its own historical values. 
     * **AR (AutoRegressive):** Captures the strong lag-1 serial correlation (0.59).
     * **I (Integrated):** Removes the long-term downward trend (2022–2024) by differencing the data to make it stationary.
     * **MA (Moving Average):** Corrects for random, sudden shocks (like weather events or emergency spikes) by looking at past prediction errors.
     * **Seasonality (SARIMA):** We will use a seasonal ARIMA model to handle the annual holiday spikes.
4. **Prophet:** 
   * Developed by Meta, Prophet fits a curve-based regression model: $\text{Demand} = \text{Trend} + \text{Seasonality} + \text{Holidays}$.
     * **Trend:** Captures piece-wise linear growth and changes in long-term demand.
     * **Seasonality:** Captures the summer dips and winter holiday surges using smooth periodic Fourier series.
     * **Holidays/Events:** Highly useful here because we can explicitly feed in holiday lists and emergency events (like major storms), allowing Prophet to calculate the exact demand spikes for those specific weeks.

### 🎯 Classification Models (Binary Targets: `high_demand_week` and `inventory_shortage`)

5. **Logistic Regression for `high_demand_week`:** 
   * We will use logistic regression to predict the probability of a client demand surge ($\ge 600$ households). This model is highly interpretable, allowing stakeholders to see how economic indicators (unemployment and inflation) increase the probability of a surge.
6. **Random Forest for `inventory_shortage`:** 
   * Because inventory shortages are rare (9.2% class imbalance) and exhibit no strong linear correlations, we will use a **Random Forest** classifier. Random Forest is ideal here because:
     * It handles non-linear boundaries and multi-variable interactions (e.g., supply deficits occurring only during holiday weeks when volunteer hours drop).
     * It is robust to the high multicollinearity present in our volume metrics.
     * It handles class imbalance through class weighting and threshold adjustment.
   * **Evaluation Metrics:** Because of class imbalance, both logistic regression and Random Forest models will be evaluated using **F1-score** and **PR-AUC** rather than raw accuracy.
