# Telecom Customer Churn Analysis and Retention Strategy

A portfolio project focused on **customer churn analytics**, **risk segmentation**, and **retention experiment design** for a telecom product.

## Project goal

The goal is to identify the main churn drivers, isolate the highest-risk customer segments, and translate analytical findings into **product and CRM actions** that can be validated through A/B testing.

## Business problem

Customer churn directly affects revenue, LTV, and growth efficiency.  
The main questions in this project are:

- what is the overall churn rate;
- which factors are most associated with churn;
- which customer segments are at the highest risk;
- which retention actions are worth testing first.

## Dataset

The dataset contains 7,032 cleaned customer records with information about:

- demographics;
- tenure;
- contract type;
- payment method;
- internet and support services;
- monthly and total charges;
- churn status.

## Repository structure

- `data/` — raw and cleaned datasets
- `notebooks/` — analysis notebooks
- `sql/` — SQL queries and SQL README
- `images/` — exported charts for README / portfolio use

## Notebooks

1. `data_preprocessing.ipynb` — cleaning, type conversion, missing-value handling  
2. `eda_and_churn_analysis.ipynb` — exploratory analysis and churn drivers  
3. `hypothesis_testing.ipynb` — statistical validation of key findings  
4. `segmentation_offers_ab_test.ipynb` — risk segmentation, retention offers, and A/B test design

## Tech stack

- Python
- pandas / numpy
- matplotlib / seaborn
- scipy / statsmodels
- SQL
- SQLite
- Power BI / Tableau-ready outputs

## Key findings

- **Overall churn rate:** 26.58%.
- Customers on **month-to-month contracts** churn much more often than customers on annual contracts:
  - Month-to-month: 42.71%
  - One year: 11.28%
  - Two year: 2.85%
- Churn is especially high among customers **without Tech Support**:
  - No Tech Support: 41.65%
  - Yes: 15.2%
- The highest churn is concentrated among **new customers**:
  - 0–12 months: 47.68%
  - 49–72 months: 9.51%
- **Electronic check** is the riskiest payment method:
  - Electronic check: 45.29%
  - Credit card (automatic): 15.25%

## Segmentation results

An interpretable **risk-score segmentation** was created using the strongest churn signals:
- month-to-month contract;
- short tenure;
- no tech support;
- no online security;
- fiber optic with high monthly charges;
- electronic check payment.

### Segment summary

| Segment | Customers | Churn rate | Share of all churners | Monthly revenue at risk |
|---|---:|---:|---:|---:|
| Critical | 2550 | 54.16% | 73.89% | 106,459 |
| High | 955 | 23.04% | 11.77% | 16,229 |
| Moderate | 1195 | 15.06% | 9.63% | 10,843 |
| Low | 2332 | 3.77% | 4.71% | 4,402 |

The **Critical** segment is the main retention priority: it generates almost **74% of all churners** and the largest amount of revenue at risk.

## Retention strategy

Different segments require different interventions:

- **Critical** — discount + Tech Support onboarding + auto-pay migration
- **High** — bundle-upgrade instead of deep discounting
- **Moderate** — migration to more stable contract/payment behavior
- **Low** — light loyalty mechanics instead of aggressive retention spend

## A/B test design

The suggested first experiment targets **high-risk users** (`risk_score >= 3`).

### Hypothesis
A retention bundle  
**(10% discount for 3 months + free Tech Support + onboarding communication + auto-pay push)**  
will reduce 90-day churn by at least **5 percentage points**.

### Proposed metrics

**Primary**
- 90-day churn rate

**Secondary**
- offer uptake
- retained revenue / ARPU
- share of users switched to auto-pay
- tech support activation

**Guardrails**
- margin impact
- complaint rate / support load
- payment failure rate

### Sample size
For a baseline churn of about **45.7%**, detecting a **5 p.p.** reduction at **80% power** and **alpha = 0.05** requires about:

- **1,540 users per group**
- **3,080 users total**

## SQL part

The project includes a runnable SQLite companion: `sql/churn_analysis_queries.sql`

The SQL part reproduces:
- core churn KPIs;
- churn by segment and tenure;
- payment-method risk;
- service bundle intensity;
- interpretable risk scoring;
- candidate retention audience selection;
- simple A/B split logic.

## Portfolio value

This project demonstrates not only EDA and hypothesis testing, but also the skills expected from a product analyst:

- turning analysis into prioritised business actions;
- segmentation for intervention design;
- experiment planning;
- SQL support for dashboarding and operational targeting.

## Project artifacts

### Exported charts
![Churn by contract](images/churn_by_contract.png)
![Churn by tenure group](images/churn_by_tenure_group.png)
![Churn by risk segment](images/churn_by_risk_segment.png)
![Revenue at risk](images/revenue_at_risk_by_segment.png)

## Next steps

- build the Power BI / Tableau dashboard;
- add a simple churn prediction model for comparison with rule-based segmentation;
- simulate retention economics under different offer costs;
- package the project into a short case-study presentation.
