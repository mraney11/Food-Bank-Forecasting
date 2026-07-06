# Food Bank Forecasting Data Dictionary

## Overview

This project uses a simulated dataset developed for portfolio and educational purposes. The variables were designed to reflect realistic operational, economic, seasonal, and environmental factors that influence weekly demand at a community food bank.

**Observation Unit:** One record represents one calendar week.

**Number of Records:** Approximately 200 weekly observations.

---

# Variable Definitions

| Variable                  | Data Type            | Description                                                                                                  | Example    |
| ------------------------- | -------------------- | ------------------------------------------------------------------------------------------------------------ | ---------- |
| `week`                    | Date                 | Beginning date of the reporting week.                                                                        | 2023-01-02 |
| `households_served`       | Integer              | Number of households receiving food assistance during the week. This is the primary outcome variable.        | 487        |
| `individuals_served`      | Integer              | Total number of individuals served during the week.                                                          | 1,254      |
| `food_pounds_distributed` | Numeric              | Total pounds of food distributed during the week.                                                            | 18,540     |
| `volunteer_hours`         | Numeric              | Total volunteer hours contributed during the week.                                                           | 325.5      |
| `staff_hours`             | Numeric              | Total paid staff hours worked during the week.                                                               | 410        |
| `food_inventory_lbs`      | Numeric              | Pounds of food available in inventory at the beginning of the week.                                          | 27,800     |
| `donations_received_lbs`  | Numeric              | Pounds of donated food received during the week.                                                             | 12,300     |
| `unemployment_rate`       | Numeric              | Local unemployment rate (percent).                                                                           | 5.8        |
| `median_income`           | Numeric              | Estimated median household income for the service area (USD).                                                | 58,400     |
| `gas_price`               | Numeric              | Average local gasoline price per gallon (USD).                                                               | 3.49       |
| `average_temperature`     | Numeric              | Average weekly temperature (°F).                                                                             | 76.2       |
| `precipitation_inches`    | Numeric              | Total weekly precipitation (inches).                                                                         | 1.85       |
| `holiday_week`            | Categorical (Yes/No) | Indicates whether the week includes a major holiday that may affect demand or operations.                    | Yes        |
| `school_in_session`       | Categorical (Yes/No) | Indicates whether local schools were in session during the reporting week.                                   | No         |
| `month`                   | Categorical          | Calendar month corresponding to the observation.                                                             | July       |
| `season`                  | Categorical          | Meteorological season for the reporting week.                                                                | Summer     |
| `economic_index`          | Numeric              | Composite index representing local economic conditions. Higher values indicate stronger economic conditions. | 98.4       |
| `demand_level`            | Categorical          | Weekly demand classification based on households served (Low, Medium, High).                                 | High       |

---

# Target Variable

The primary analytical objective is to predict:

**`households_served`**

Accurate forecasting of weekly household demand enables nonprofit leadership to:

* Improve volunteer scheduling
* Optimize food procurement
* Reduce inventory shortages
* Improve distribution planning
* Better allocate limited operational resources

---

# Data Notes

* This dataset is **simulated** for educational and portfolio purposes.
* Variable relationships were designed to resemble realistic nonprofit food bank operations.
* No personally identifiable information (PII) or confidential client data are included.
* Values may exhibit seasonal patterns and economic relationships appropriate for demonstrating forecasting and statistical modeling techniques.

---

# Intended Use

This dataset supports:

* Data cleaning
* Exploratory data analysis (EDA)
* Statistical modeling
* Demand forecasting
* Data visualization
* Quarto reporting
* GitHub portfolio presentation

---

**Version:** 1.0
**Project:** Food Bank Forecasting Analysis
