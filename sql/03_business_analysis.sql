-- Customer retention project - business analysis (SQLite)
-- Source view: customers_enriched
-- Notes:
--   Exited is a static status here (no time window).
--   ChurnedCustomerBalance is total balance of exited customers, not actual revenue loss.
--   The 100-customer cutoff is just a rough sample-size flag.


-- 03.1 Overall KPIs
SELECT
    COUNT(*) AS TotalCustomers,
    SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END) AS ChurnedCustomers,
    SUM(CASE WHEN Exited = 0 THEN 1 ELSE 0 END) AS RetainedCustomers,
    ROUND(
        100.0 * SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS ObservedChurnSharePct,
    ROUND(
        SUM(CASE WHEN Exited = 1 THEN Balance ELSE 0 END),
        2
    ) AS BalanceHeldByChurnedCustomers,
    ROUND(AVG(NumOfProducts), 2) AS AverageProductsPerCustomer
FROM customers_enriched;


-- 03.2 Churn by age group (plus share of total churn)
WITH age_churn AS (
    SELECT
        AgeGroup,
        COUNT(*) AS TotalCustomers,
        SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END) AS ChurnedCustomers,
        SUM(CASE WHEN Exited = 0 THEN 1 ELSE 0 END) AS RetainedCustomers,
        ROUND(
            100.0 * SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
            / COUNT(*),
            2
        ) AS ChurnRatePct
    FROM customers_enriched
    GROUP BY AgeGroup
)
SELECT
    AgeGroup,
    TotalCustomers,
    ChurnedCustomers,
    RetainedCustomers,
    ChurnRatePct,
    ROUND(
        100.0 * ChurnedCustomers
        / SUM(ChurnedCustomers) OVER (),
        2
    ) AS ShareOfTotalChurnPct
FROM age_churn
ORDER BY
    CASE AgeGroup
        WHEN 'Under 30' THEN 1
        WHEN '30-44' THEN 2
        WHEN '45-59' THEN 3
        WHEN '60+' THEN 4
        ELSE 5
    END;


-- 03.3 Churn by balance segment
WITH balance_analysis AS (
    SELECT
        BalanceSegment,
        COUNT(*) AS TotalCustomers,
        SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END) AS ChurnedCustomers,
        SUM(CASE WHEN Exited = 0 THEN 1 ELSE 0 END) AS RetainedCustomers,
        ROUND(
            100.0 * SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
            / COUNT(*),
            2
        ) AS ChurnRatePct,
        SUM(CASE WHEN Exited = 1 THEN Balance ELSE 0 END)
            AS ChurnedCustomerBalance
    FROM customers_enriched
    GROUP BY BalanceSegment
)
SELECT
    BalanceSegment,
    TotalCustomers,
    ChurnedCustomers,
    RetainedCustomers,
    ChurnRatePct,
    ROUND(
        100.0 * ChurnedCustomers
        / SUM(ChurnedCustomers) OVER (),
        2
    ) AS ShareOfTotalChurnPct,
    ROUND(ChurnedCustomerBalance, 2) AS ChurnedCustomerBalance
FROM balance_analysis
ORDER BY
    CASE BalanceSegment
        WHEN 'Zero Balance' THEN 1
        WHEN 'Low' THEN 2
        WHEN 'Medium' THEN 3
        WHEN 'VIP' THEN 4
        ELSE 5
    END;


-- 03.4 Churn by activity status
WITH activity_analysis AS (
    SELECT
        ActivityStatus,
        COUNT(*) AS TotalCustomers,
        SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END) AS ChurnedCustomers,
        SUM(CASE WHEN Exited = 0 THEN 1 ELSE 0 END) AS RetainedCustomers,
        ROUND(
            100.0 * SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
            / COUNT(*),
            2
        ) AS ChurnRatePct,
        SUM(CASE WHEN Exited = 1 THEN Balance ELSE 0 END)
            AS ChurnedCustomerBalance
    FROM customers_enriched
    GROUP BY ActivityStatus
)
SELECT
    ActivityStatus,
    TotalCustomers,
    ChurnedCustomers,
    RetainedCustomers,
    ChurnRatePct,
    ROUND(
        100.0 * ChurnedCustomers
        / SUM(ChurnedCustomers) OVER (),
        2
    ) AS ShareOfTotalChurnPct,
    ROUND(ChurnedCustomerBalance, 2) AS ChurnedCustomerBalance
FROM activity_analysis
ORDER BY ActivityStatus;


-- 03.5 Churn by number of products
WITH product_analysis AS (
    SELECT
        NumOfProducts,
        COUNT(*) AS TotalCustomers,
        SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END) AS ChurnedCustomers,
        SUM(CASE WHEN Exited = 0 THEN 1