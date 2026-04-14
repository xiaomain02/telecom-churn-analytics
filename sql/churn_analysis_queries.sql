-- Telecom churn analysis queries
-- Dialect: ANSI SQL / SQLite-friendly
-- Source table: telco_churn
-- Included database file: ../data/telecom_churn.sqlite

-- 1. Overall KPI
SELECT
    COUNT(*) AS customers,
    SUM(Churn) AS churners,
    ROUND(100.0 * AVG(Churn), 2) AS churn_rate_pct,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charge
FROM telco_churn;

-- 2. Churn by contract type
SELECT
    Contract,
    COUNT(*) AS customers,
    SUM(Churn) AS churners,
    ROUND(100.0 * AVG(Churn), 2) AS churn_rate_pct
FROM telco_churn
GROUP BY Contract
ORDER BY churn_rate_pct DESC;

-- 3. Churn by tenure bucket
SELECT
    CASE
        WHEN tenure <= 12 THEN '0-12 months'
        WHEN tenure <= 24 THEN '13-24 months'
        WHEN tenure <= 48 THEN '25-48 months'
        ELSE '49-72 months'
    END AS tenure_bucket,
    COUNT(*) AS customers,
    ROUND(100.0 * AVG(Churn), 2) AS churn_rate_pct
FROM telco_churn
GROUP BY 1
ORDER BY 1;

-- 4. Difference in charges between churned and retained customers
SELECT
    CASE WHEN Churn = 1 THEN 'Churned' ELSE 'Retained' END AS churn_status,
    COUNT(*) AS customers,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charge,
    ROUND(AVG(TotalCharges), 2) AS avg_total_charge
FROM telco_churn
GROUP BY churn_status
ORDER BY avg_monthly_charge DESC;

-- 5. Churn by internet service and tech support
SELECT
    InternetService,
    TechSupport,
    COUNT(*) AS customers,
    ROUND(100.0 * AVG(Churn), 2) AS churn_rate_pct
FROM telco_churn
GROUP BY InternetService, TechSupport
HAVING COUNT(*) >= 100
ORDER BY churn_rate_pct DESC, customers DESC;

-- 6. Payment method risk
SELECT
    PaymentMethod,
    COUNT(*) AS customers,
    ROUND(100.0 * AVG(Churn), 2) AS churn_rate_pct
FROM telco_churn
GROUP BY PaymentMethod
ORDER BY churn_rate_pct DESC;

-- 7. Service bundle intensity
WITH service_usage AS (
    SELECT
        customerID,
        Churn,
        (CASE WHEN PhoneService = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN OnlineSecurity = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN OnlineBackup = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN DeviceProtection = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN TechSupport = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN StreamingTV = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN StreamingMovies = 'Yes' THEN 1 ELSE 0 END) AS service_count
    FROM telco_churn
)
SELECT
    service_count,
    COUNT(*) AS customers,
    ROUND(100.0 * AVG(Churn), 2) AS churn_rate_pct
FROM service_usage
GROUP BY service_count
ORDER BY service_count;

-- 8. Risk scoring query for operational segmentation
WITH base AS (
    SELECT
        customerID,
        Contract,
        tenure,
        MonthlyCharges,
        InternetService,
        TechSupport,
        OnlineSecurity,
        PaymentMethod,
        Churn,
        (CASE WHEN Contract = 'Month-to-month' THEN 1 ELSE 0 END) +
        (CASE WHEN tenure <= 12 THEN 1 ELSE 0 END) +
        (CASE WHEN TechSupport = 'No' THEN 1 ELSE 0 END) +
        (CASE WHEN OnlineSecurity = 'No' THEN 1 ELSE 0 END) +
        (CASE WHEN InternetService = 'Fiber optic' AND MonthlyCharges >= (
            SELECT AVG(MonthlyCharges) FROM telco_churn
        ) THEN 1 ELSE 0 END) +
        (CASE WHEN PaymentMethod = 'Electronic check' THEN 1 ELSE 0 END) AS risk_score
    FROM telco_churn
),
segmented AS (
    SELECT
        *,
        CASE
            WHEN risk_score <= 1 THEN 'Low'
            WHEN risk_score = 2 THEN 'Moderate'
            WHEN risk_score = 3 THEN 'High'
            ELSE 'Critical'
        END AS risk_segment
    FROM base
)
SELECT
    risk_segment,
    COUNT(*) AS customers,
    ROUND(100.0 * AVG(Churn), 2) AS churn_rate_pct,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charge
FROM segmented
GROUP BY risk_segment
ORDER BY
    CASE risk_segment
        WHEN 'Low' THEN 1
        WHEN 'Moderate' THEN 2
        WHEN 'High' THEN 3
        WHEN 'Critical' THEN 4
    END;

-- 9. Revenue at risk by risk segment
WITH base AS (
    SELECT
        customerID,
        MonthlyCharges,
        Churn,
        (CASE WHEN Contract = 'Month-to-month' THEN 1 ELSE 0 END) +
        (CASE WHEN tenure <= 12 THEN 1 ELSE 0 END) +
        (CASE WHEN TechSupport = 'No' THEN 1 ELSE 0 END) +
        (CASE WHEN OnlineSecurity = 'No' THEN 1 ELSE 0 END) +
        (CASE WHEN InternetService = 'Fiber optic' AND MonthlyCharges >= (
            SELECT AVG(MonthlyCharges) FROM telco_churn
        ) THEN 1 ELSE 0 END) +
        (CASE WHEN PaymentMethod = 'Electronic check' THEN 1 ELSE 0 END) AS risk_score
    FROM telco_churn
),
segmented AS (
    SELECT
        *,
        CASE
            WHEN risk_score <= 1 THEN 'Low'
            WHEN risk_score = 2 THEN 'Moderate'
            WHEN risk_score = 3 THEN 'High'
            ELSE 'Critical'
        END AS risk_segment
    FROM base
)
SELECT
    risk_segment,
    COUNT(*) AS customers,
    ROUND(100.0 * AVG(Churn), 2) AS churn_rate_pct,
    ROUND(SUM(MonthlyCharges * Churn), 2) AS monthly_revenue_at_risk
FROM segmented
GROUP BY risk_segment
ORDER BY monthly_revenue_at_risk DESC;

-- 10. Candidate retention audience for CRM campaign
SELECT
    customerID,
    Contract,
    tenure,
    MonthlyCharges,
    InternetService,
    TechSupport,
    OnlineSecurity,
    PaymentMethod
FROM telco_churn
WHERE Contract = 'Month-to-month'
  AND tenure <= 12
  AND TechSupport = 'No'
  AND OnlineSecurity = 'No'
ORDER BY MonthlyCharges DESC
LIMIT 100;

-- 11. Experimental split for A/B test
WITH eligible AS (
    SELECT
        customerID,
        ROW_NUMBER() OVER (ORDER BY customerID) AS rn
    FROM telco_churn
    WHERE Contract = 'Month-to-month'
      AND tenure <= 24
      AND (TechSupport = 'No' OR OnlineSecurity = 'No')
)
SELECT
    customerID,
    CASE WHEN rn % 2 = 0 THEN 'control' ELSE 'treatment' END AS experiment_group
FROM eligible;

-- 12. Summary table for dashboard
SELECT
    CASE WHEN Churn = 1 THEN 'Churned' ELSE 'Retained' END AS churn_status,
    Contract,
    InternetService,
    PaymentMethod,
    COUNT(*) AS customers,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charge,
    ROUND(AVG(tenure), 1) AS avg_tenure
FROM telco_churn
GROUP BY churn_status, Contract, InternetService, PaymentMethod
ORDER BY customers DESC;
