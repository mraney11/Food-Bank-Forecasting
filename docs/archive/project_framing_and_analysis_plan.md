# Project Framing & Analytical Design: Food Bank Forecasting

**Author:** Senior Nonprofit Data Analyst & Applied Statistician  
**Date:** June 18, 2026  
**Status:** Approved / Design Phase  
**Dataset:** `food_bank_forecasting_raw.csv` (240 weekly observations)

---

## 1. Problem Definition

Food banks operate in highly dynamic operational environments. To effectively support vulnerable communities, nonprofit leadership must manage a delicate balance between **operational capacity** (volunteer hours, financial donations, partner agency networks) and **client demand** (households and individuals seeking emergency food assistance).

An operational mismatch between supply and demand results in critical failures:
* **Inventory Shortages:** Weeks where client demand exceeds available food supply, forcing the food bank to turn families away or distribute insufficient aid. This directly harms vulnerable populations and erodes community trust.
* **Food Surplus:** While less critical than shortages, excess inventory strains storage capacity, increases administrative overhead, and risks food spoilage.

### Why This Analysis Matters for Decision-Making
Nonprofit managers typically operate under tight budget constraints and rely on reactive scheduling. By modeling the factors associated with weekly inventory shortages, leadership can transition from reactive crisis management to **proactive resource allocation**. Specifically, predicting high-risk weeks allows managers to:
1. Pre-emptively schedule extra volunteer shifts or request emergency volunteer mobilization.
2. Coordinate targeted food drives or execute bulk food purchases before a shortage occurs.
3. Optimize distribution across partner agencies to balance the regional supply chain.

---

## 2. Primary Outcome Definition

To provide an unambiguous signal for operational decisions, we define exactly **one primary outcome variable**:

* **`inventory_shortage` (Binary: `1` = Shortage Occurred, `0` = No Shortage)**  
  This variable is pre-recorded in the dataset. A value of `1` indicates that the food bank was unable to meet client demand during that week due to insufficient stock, resulting in operational service limits.

*Why this is the primary outcome:* While continuous demand metrics (like households served) are useful, the food bank's ultimate operational failure is the inability to serve a family in need. Predicting the binary event of a shortage provides a direct trigger for emergency operational interventions.

---

## 3. Secondary Outcomes

To capture service intensity and demand thresholds, we define three secondary outcome metrics:

1. **`high_demand_week` (Binary: `1` = High Demand, `0` = Standard/Low Demand)**  
   *Operationalization:* A derived binary variable defined as `1` if `households_served` $\ge 600$ (representing the 75th percentile of historical capacity), and `0` otherwise. This identifies weeks of severe operational volume, independent of whether a supply shortage actually occurred.
2. **`pounds_per_individual` (Continuous)**  
   *Operationalization:* A derived continuous ratio calculated as `pounds_food_distributed` / `individuals_served`. This serves as a proxy for service quality and depth, measuring the average volume of nutritional support delivered per person.
3. **`households_served` (Continuous)**  
   *Operationalization:* The raw count of households accessing services in a week. This represents the total demand volume.

---

## 4. Key Variables

### Outcome Variables
* **`inventory_shortage`** [Primary]: Binary indicator (1 = shortage, 0 = no shortage).
* **`high_demand_week`** [Secondary]: Derived binary indicator (1 = households $\ge 600$, 0 = households $< 600$).
* **`pounds_per_individual`** [Secondary]: Derived continuous ratio (pounds distributed / individuals served).

### Predictor Variables
Predictor variables are categorized to separate client demand from operational capacity and environmental conditions:

#### A. Demographic & Client Metrics
* **`new_clients` (Continuous):** The number of households registering for assistance for the first time in a given week. This captures sudden, volatile shifts in community need.
* **`repeat_clients` (Continuous):** The number of returning households accessing services in a given week, representing the stable, baseline demand.
* **`avg_household_size` (Continuous):** The average number of individuals per household served during the week.

#### B. Behavioral / Background (Economic & Environmental) Factors
* **`unemployment_rate` (Continuous):** The local weekly unemployment rate (percentage), capturing immediate economic distress.
* **`inflation_rate` (Continuous):** The local weekly inflation rate (percentage), capturing purchasing power pressure on low-income families.
* **`fuel_price` (Continuous):** The average regional price of fuel per gallon, reflecting transportation cost barriers for clients and volunteers.
* **`median_rent` (Continuous):** The regional median monthly rent (USD), serving as a metric for long-term housing cost burdens.
* **`weather_severity` (Continuous):** A weekly index graded from `1` (mild) to `10` (extreme), capturing climate disruptions that impact client travel and food bank operations.
* **`holiday_month` (Binary):** A seasonal indicator (`1` if the week falls in November or December, `0` otherwise), reflecting holiday-related demand spikes and donation surges.
* **`school_in_session` (Binary):** An indicator (`1` = yes, `0` = no) for whether local public schools are in session, which affects family food needs (e.g., availability of free school meals).
* **`emergency_event` (Binary):** An indicator (`1` = yes, `0` = no) representing sudden localized shocks, such as natural disasters or major plant closures.

#### C. Program-Related & Capacity Metrics
* **`volunteer_hours` (Continuous):** The total hours contributed by volunteers during the week. *Note: In modeling, this will be lagged by 1 week (`volunteer_hours_lag1`) to represent prep time and avoid simultaneity bias.*
* **`donations_dollars` (Continuous):** The dollar value of financial donations received during the week. *Note: In modeling, this will be lagged by 1 week (`donations_dollars_lag1`) to reflect fund availability for purchases.*
* **`partner_agencies` (Continuous):** The number of active partner distribution agencies collaborating in a given week.
* **`individuals_served` (Continuous):** The total count of individuals receiving aid.

---

## 5. Hypotheses

All hypotheses are framed strictly in **non-causal language**, focusing on statistical associations and predictive relationships:

* **Hypothesis 1 (Macroeconomic Strain & Demand):**  
  Higher local unemployment rates and inflation rates are positively associated with the likelihood of a high-demand week (`high_demand_week = 1`), suggesting that immediate economic hardship is linked to an expansion of the client base.
* **Hypothesis 2 (Client Volatility & Supply Risk):**  
  A weekly surge in first-time clients (`new_clients`) is associated with an increased probability of an inventory shortage (`inventory_shortage = 1`), indicating that rapid shifts in demand composition predict supply chain instability.
* **Hypothesis 3 (Operational Capacity Buffers):**  
  Higher volunteer hours in the preceding week (`volunteer_hours_lag1`) are negatively associated with the probability of a current-week inventory shortage, suggesting that proactive labor scheduling predicts greater operational resilience.
* **Hypothesis 4 (Seasonal Protective Effect):**  
  Weeks falling within holiday months (`holiday_month = 1`) are associated with a reduced probability of inventory shortages, even when controlling for high client demand. This reflects the hypothesis that seasonal donation surges and heightened volunteer recruitment are linked to operational buffers.

---

## 6. Analysis Plan

### Exploratory Data Analysis (EDA)
Before fitting predictive models, we will execute a thorough EDA phase to assess data structure and distribution:
1. **Univariate Distributions:** Generate histograms for continuous variables (e.g., `households_served`, `volunteer_hours`, `donations_dollars`) to assess skewness, identify outliers, and check if transformations (e.g., log transformations for highly skewed financial data) are warranted.
2. **Missingness Audit:** Run systematic checks across all columns to confirm the presence of missing values (`NA`), blank spaces, or non-standard null characters (e.g., `null`, `.`, `Unknown`).
3. **Group Comparisons:** Perform bivariate comparisons between shortage and non-shortage weeks. We will generate boxplots and run t-tests (or Wilcoxon rank-sum tests) comparing `new_clients`, `volunteer_hours_lag1`, and `donations_dollars` across the two groups to profile operational risk.
4. **Outcome Balance Check:** Assess the base rate of the primary outcome. Our initial data audit reveals that `inventory_shortage = 1` occurs in **22 out of 240 weeks (9.17%)**. This severe class imbalance requires specialized modeling techniques and threshold optimization to prevent the model from ignoring the minority class.

### Statistical Methods
To predict shortage risk and identify key operational correlates, we will employ a dual-modeling framework:

#### 1. Logistic Regression (Primary Model)
We will fit a binary logistic regression model to estimate the relationship between predictor variables and the log-odds of an inventory shortage:
$$\text{logit}(P(\text{inventory\_shortage} = 1)) = \beta_0 + \beta_1(\text{new\_clients}) + \beta_2(\text{volunteer\_hours\_lag1}) + \dots + \beta_k(X_k)$$

* **Lagged Features:** To prevent temporal leakage and represent operational preparation, volunteer hours and donations will be entered as 1-week lagged terms (`volunteer_hours_lag1`, `donations_dollars_lag1`).
* **Interpretation Approach:** Results will be reported as **Odds Ratios (ORs)** with 95% confidence intervals and p-values. Predictors with $p < 0.05$ will be deemed statistically significant, while predictors with $p < 0.10$ will be highlighted as marginally significant operational indicators.

#### 2. Random Forest (Advanced Model)
To capture non-linear relationships, threshold effects, and complex interactions (e.g., the joint effect of extreme weather and low volunteer staffing), we will fit an ensemble Random Forest classifier.
* **Feature Importance:** Variable importance will be evaluated using the **Mean Decrease in Gini Coefficient** to rank predictors by their contribution to node purity.
* **Model Evaluation & Threshold Optimization:** Because the dataset is highly imbalanced, evaluating models based on raw accuracy is inappropriate. Instead, we will tune the classification decision threshold.
  * Rather than using the standard 50% threshold, we will optimize the threshold on the test set (evaluating a low warning threshold, such as 9.17% to 15.0%) to maximize **Recall (Sensitivity)** while keeping **Precision** and **False Positive Rates** at operationally acceptable levels. This prevents "alarm fatigue" while ensuring major shortages are caught in advance.

---

## 7. Risks & Data Issues

We anticipate several critical data quality and methodological challenges:

* **Class Imbalance:** With only 22 positive instances (shortages) out of 240 weeks, models have very few examples to learn the structural patterns of shortages. This increases the risk of overfitting and necessitates bootstrapping or out-of-bag validation.
* **The "Service Volume Paradox" (Selection Bias):** Bivariate correlations show that `individuals_served` is negatively correlated with `inventory_shortage` (-0.0803). Conceptually, one might expect high demand to correlate with shortages. However, because a shortage *artificially caps* the number of individuals the food bank can serve (due to running out of food), the recorded service volume is low. This is a classic selection bias issue. We must control for pre-week demand signals rather than contemporaneous service counts.
* **Multicollinearity:** Macroeconomic variables (such as `median_rent`, `unemployment_rate`, and `inflation_rate`) are highly correlated with time trends (e.g., the year). Including all of them simultaneously in a logistic regression model risks inflating standard errors. We will assess Variance Inflation Factors (VIF) and may drop trend variables (like `year`) to isolate the effects of economic indicators.
* **Measurement Limitations:** `weather_severity` is an index from 1 to 10 that may lack objective standardization. Furthermore, weekly aggregation hides daily operational spikes (e.g., a severe shortage on Monday that was offset by volunteer hours on Friday).

---

## 8. Expected Insights

The analysis is designed to yield highly actionable, decision-relevant insights for nonprofit leaders:

1. **Operational Staffing Buffer Minimums:** Determine the exact threshold of volunteer hours in a preceding week (e.g., maintaining a baseline of 330 hours) associated with a significant drop in shortage risk.
2. **New Client Influx Alerts:** Quantify the operational impact of new registrations. For example, estimating how much each additional new household increases the odds of a shortage will allow intake managers to establish a "new client growth alert threshold."
3. **Macroeconomic Planning Triggers:** Establish a rent-inflation threshold. When regional median rent increases exceed a certain percentage, the food bank can anticipate a corresponding demand spike and adjust bulk purchasing 3–6 months in advance.
4. **Resilience Strategy Adjustment:** Quantify the protective effect of holiday months. If holiday weeks have a lower risk of shortages despite higher volume, the food bank can study and replicate these seasonal volunteer/donation recruitment mechanisms during historically vulnerable non-holiday periods.

---

## 9. Summary of Actions

* **Files Created/Modified:**
  * Created: [project_framing_and_analysis_plan.md](file:///Users/michaelraney/Antigravity/Food%20Bank%20Forecasting/project_framing_and_analysis_plan.md) (this document) to establish the analytical blueprint.
* **Problems Identified:**
  * Significant class imbalance (only 9.17% of weeks experienced shortages), requiring classification threshold tuning.
  * Potential multicollinearity between macroeconomic variables and year-over-year trends.
  * Operational feedback loop where inventory shortages artificially depress the recorded `individuals_served` variable, creating a selection bias that must be controlled.
* **Key Decisions Made:**
  * Define `inventory_shortage` as the single primary outcome variable.
  * Derive `high_demand_week` (binary) and `pounds_per_individual` (ratio) as secondary outcomes.
  * Use 1-week lags for programmatic inputs (`volunteer_hours` and `donations_dollars`) to model operational preparation time and prevent temporal leakage.
* **What to Run Next:**
  * **Prompt 2: Data Cleaning:** Run the screening script, engineer the derived features and lags, and partition the dataset chronologically (80% train, 20% test) to prevent temporal leakage.
