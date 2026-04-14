# SQL part

This folder contains a runnable SQL companion to the churn project.

## Files

- `churn_analysis_queries.sql` — the main analysis queries
- `../data/telecom_churn.sqlite` — SQLite database built from the cleaned dataset

## What is covered

The SQL queries reproduce the key analytical steps from the notebooks:

1. overall churn KPI;
2. churn by contract type;
3. churn by tenure bucket;
4. monthly charges comparison for churned vs retained users;
5. churn by internet service and support usage;
6. payment-method risk;
7. service bundle intensity;
8. interpretable risk scoring and segmentation;
9. monthly revenue at risk;
10. candidate audience for a retention campaign;
11. simple A/B test split;
12. a compact table for BI dashboards.

## How to run

You can open the database in any SQLite-compatible tool and execute the queries from `churn_analysis_queries.sql`.

Example with Python:

```python
import sqlite3
import pandas as pd

conn = sqlite3.connect("../data/telecom_churn.sqlite")
query = open("churn_analysis_queries.sql", "r", encoding="utf-8").read()
```

If you want to adapt the queries to PostgreSQL or BigQuery, only small syntax changes should be needed.
