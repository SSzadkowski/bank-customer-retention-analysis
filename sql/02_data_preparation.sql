-- Customer retention project - data preparation (SQLite)
-- Source: customers | Output view: customers_enriched
-- Balance cutoffs from positive balance quartiles (not official bank tiers):
--   Low <= 100169.51 | Medium < 139529.93 | VIP >= 139529.93

-- 1. Age group preview
WITH customer_age_groups AS (
    SELECT
        CustomerId,
        CASE
            WHEN Age < 30 THEN 'Under 30'
            WHEN Age BETWEEN 30 AND 44 THEN '30-44'
            WHEN Age BETWEEN 45 AND 59 THEN '45-59'
            ELSE '60+'
        END AS AgeGroup
    FROM customers
)
SELECT
    AgeGroup,
    COUNT(*) AS CustomerCount,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customers), 2)
        AS CustomerSharePct
FROM customer_age_groups
GROUP BY AgeGroup
ORDER BY
    CASE AgeGroup
        WHEN 'Under 30' THEN 1
        WHEN '30-44' THEN 2
        WHEN '45-59' THEN 3
        WHEN '60+' THEN 4
    END;

-- 2. Balance quartiles (positive balances only)
WITH balance_quartiles AS (
    SELECT
        CustomerId,
        Balance,
        NTILE(4) OVER (ORDER BY Balance) AS BalanceQuartile
    FROM customers
    WHERE Balance > 0
)
SELECT
    BalanceQuartile,
    COUNT(*) AS CustomerCount,
    MIN(Balance) AS MinBalance,
    MAX(Balance) AS MaxBalance,
    ROUND(AVG(Balance), 2) AS AverageBalance
FROM balance_quartiles
GROUP BY BalanceQuartile
ORDER BY BalanceQuartile;

-- 3. Activity status preview
SELECT
    CASE
        WHEN IsActiveMember = 1 THEN 'Active'
        WHEN IsActiveMember = 0 THEN 'Inactive'
        ELSE 'Unknown'
    END AS ActivityStatus,
    COUNT(*) AS CustomerCount,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customers), 2)
        AS CustomerSharePct
FROM customers
GROUP BY
    CASE
        WHEN IsActiveMember = 1 THEN 'Active'
        WHEN IsActiveMember = 0 THEN 'Inactive'
        ELSE 'Unknown'
    END
ORDER BY ActivityStatus;

-- 4. Create customers_enriched view (recreates it cleanly on rerun)
DROP VIEW IF EXISTS customers_enriched;

CREATE VIEW customers_enriched AS
SELECT
    RowNumber,
    CustomerId,
    Surname,
    CreditScore,
    Geography,
    Gender,
    Age,
    CASE
        WHEN Age < 30 THEN 'Under 30'
        WHEN Age BETWEEN 30 AND 44 THEN '30-44'
        WHEN Age BETWEEN 45 AND 59 THEN '45-59'
        ELSE '60+'
    END AS AgeGroup,
    Tenure,
    CAST(Balance AS REAL) AS Balance,
    CASE
        WHEN Balance = 0 THEN 'Zero Balance'
        WHEN Balance <= 100169.51 THEN 'Low'
        WHEN Balance < 139529.93 THEN 'Medium'
        ELSE 'VIP'
    END AS BalanceSegment,
    NumOfProducts,
    HasCrCard,
    IsActiveMember,
    CASE
        WHEN IsActiveMember = 1 THEN 'Active'
        WHEN IsActiveMember = 0 THEN 'Inactive'
        ELSE 'Unknown'
    END AS ActivityStatus,
    EstimatedSalary,
    Exited
FROM customers;

-- 5. Check row count of the new view
SELECT COUNT(*) AS EnrichedCustomerCount
FROM customers_enriched;

-- Sample rows:
-- SELECT * FROM customers_enriched LIMIT 10;

-- 6. Age groups check
SELECT
    'AgeGroup' AS SegmentType,
    AgeGroup AS Segment,
    COUNT(*) AS CustomerCount
FROM customers_enriched
GROUP BY AgeGroup

UNION ALL

-- 7. Balance segments check
SELECT
    'BalanceSegment' AS SegmentType,
    BalanceSegment AS Segment,
    COUNT(*) AS CustomerCount
FROM customers_enriched
GROUP BY BalanceSegment

UNION ALL

-- 8. Activity statuses check
SELECT
    'ActivityStatus' AS SegmentType,
    ActivityStatus AS Segment,
    COUNT(*) AS CustomerCount
FROM customers_enriched
GROUP BY ActivityStatus
ORDER BY SegmentType, Segment;