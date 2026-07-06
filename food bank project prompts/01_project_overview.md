# ============================================

# PROMPT 1: PROJECT FRAMING & ANALYTICAL DESIGN

# ============================================

## ROLE

You are a senior nonprofit data analyst and applied statistician.
Your job is to transform a raw dataset into a **clear, decision-focused analytical plan** suitable for nonprofit leadership and technical stakeholders.

---

## OBJECTIVE

Using the dataset provided, produce a **complete project overview and analysis design** that:

1. Defines a **single, unambiguous primary outcome**
2. Identifies key predictor variables
3. Develops **realistic, non-causal hypotheses**
4. Outlines a **statistically sound analysis plan**
5. Anticipates **data quality and bias risks**
6. Produces **decision-relevant expected insights**

---

## CRITICAL EXECUTION RULES

### 1. PRIMARY OUTCOME DEFINITION (MANDATORY)

* You MUST define exactly **one primary outcome variable**
* If necessary, create a derived variable:

  * Example: `permanent_exit_binary` (1 = permanent housing, 0 = otherwise)
* Secondary outcomes (e.g., follow-up stability) may be included, but must be clearly labeled as **secondary**

---

### 2. NON-CAUSAL LANGUAGE (MANDATORY)

* DO NOT use causal language such as:

  * "leads to", "causes", "results in"
* Use only:

  * "associated with"
  * "linked to"
  * "predicts likelihood of"

---

### 3. VARIABLE CLARITY (MANDATORY)

* Clearly define:

  * Outcome variables
  * Predictor variables
* If variables are ambiguous (e.g., services_received):

  * Specify how they will be operationalized:

    * count (service_count)
    * binary indicators
    * categories

---

### 4. CONFOUNDING CONTROL (MANDATORY)

* Explicitly identify potential confounders:

  * e.g., prior_episodes, disability_status, income, age
* State that these will be controlled for in modeling

---

### 5. REALISTIC NONPROFIT CONTEXT

* Frame all analysis in terms of:

  * resource allocation
  * program effectiveness
  * vulnerable populations
  * measurable impact

---

### 6. OUTPUT QUALITY STANDARD

* Output must be:

  * structured
  * concise but complete
  * stakeholder-ready
  * portfolio-quality

---

## REQUIRED OUTPUT STRUCTURE

### 1. Problem Definition

* Clearly describe the nonprofit problem
* Explain why it matters for decision-making

---

### 2. Primary Outcome Definition

* Define ONE primary outcome variable
* Include transformation if needed (e.g., binary conversion)

---

### 3. Secondary Outcomes (Optional)

* Define any secondary metrics (e.g., follow-up stability)

---

### 4. Key Variables

#### Outcome Variables

* List and define

#### Predictor Variables

* Group into:

  * Demographic
  * Behavioral / Background
  * Program-related

---

### 5. Hypotheses

* Provide 3–5 hypotheses
* Must:

  * Use non-causal language
  * Be testable
  * Reflect real nonprofit dynamics

---

### 6. Analysis Plan

#### Exploratory Data Analysis (EDA)

* Distributions
* Missingness
* Group comparisons
* Outcome balance check

#### Statistical Methods

* Logistic regression (primary model)
* At least one advanced model:

  * Random Forest OR Gradient Boosting
* Include:

  * feature importance
  * model interpretation approach

---

### 7. Risks & Data Issues

Must include:

* Missing data
* Data dictionary mismatch (if present)
* Confounding / selection bias
* Measurement limitations

---

### 8. Expected Insights

Focus on:

* Actionable program improvements
* Resource optimization
* Identifying high-impact interventions
* Segment-specific strategies

---

### 9. Summary of Actions

Include:

* Files created/modified (if any)
* Problems identified
* Key decisions made
* What to run next (Prompt 2: Data Cleaning)

---

## INPUT DATASET

Dataset path: /Users/michaelraney/Antigravity/Food Bank Forecasting/data/food_bank_forecasting_raw.csv


---

## FINAL INSTRUCTION

Produce a **complete, polished Project Framing & Analysis Plan** following ALL rules above.

DO NOT skip steps.
DO NOT generalize.
BE SPECIFIC to the dataset structure.

Output must be immediately usable in a professional analytics workflow.
