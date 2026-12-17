-- Customer retention project - data quality checks (SQLite)
-- Table: customers (read-only)

-- 1. Total row count
SELECT
    COUNT(*) AS TotalRows
FROM customers;


-- 2. Check CustomerId for nulls and duplicates
SELECT
    COUNT(*) AS TotalRows,
    COUNT(CustomerId) AS NonNullCustomerIds,
    COUNT(DISTINCT CustomerId) AS UniqueCustomerIds,
    COUNT(CustomerId) - COUNT(DISTINCT CustomerId)
        AS DuplicateCustomerIdRows
FROM customers;

-- Show duplicate IDs, if any
SELECT
    CustomerId,
    COUNT(*) AS Occurrences
FROM customers
GROUP BY CustomerId
HAVING COUNT(*) > 1
ORDER BY Occurrences DESC, CustomerId;


-- 3. Count NULLs in each column
SELECT
    SUM(CASE WHEN RowNumber IS NULL THEN 1 ELSE 0 END) AS RowNumber_NULLs,
    SUM(CASE WHEN CustomerId IS NULL THEN 1 ELSE 0 END) AS CustomerId_NULLs,
    SUM(CASE WHEN Surname IS NULL THEN 1 ELSE 0 END) AS Surname_NULLs,
    SUM(CASE WHEN CreditScore IS NULL THEN 1 ELSE 0 END) AS CreditScore_NULLs,
    SUM(CASE WHEN Geography IS NULL THEN 1 ELSE 0 END) AS Geography_NULLs,
    SUM(CASE WHEN Gender IS NULL THEN 1 ELSE 0 END) AS Gender_NULLs,
    SUM(CASE WHEN Age IS NULL THEN 1 ELSE 0 END) AS Age_NULLs,
    SUM(CASE WHEN Tenure IS NULL THEN 1 ELSE 0 END) AS Tenure_NULLs,
    SUM(CASE WHEN Balance IS NULL THEN 1 ELSE 0 END) AS Balance_NULLs,
    SUM(CASE WHEN NumOfProducts IS NULL THEN 1 ELSE 0 END) AS NumOfProducts_NULLs,
    SUM(CASE WHEN HasCrCard IS NULL THEN 1 ELSE 0 END) AS HasCrCard_NULLs,
    SUM(CASE WHEN IsActiveMember IS NULL THEN 1 ELSE 0 END) AS IsActiveMember_NULLs,
    SUM(CASE WHEN EstimatedSalary IS NULL THEN 1 ELSE 0 END) AS EstimatedSalary_NULLs,
    SUM(CASE WHEN Exited IS NULL THEN 1 ELSE 0 END) AS Exited_NULLs
FROM customers;


-- 4. Check for empty or whitespace-only strings
SELECT
    SUM(CASE WHEN TRIM(Surname) = '' THEN 1 ELSE 0 END) AS BlankSurnames,
    SUM(CASE WHEN TRIM(Geography) = '' THEN 1 ELSE 0 END) AS BlankGeographies,
    SUM(CASE WHEN TRIM(Gender) = '' THEN 1 ELSE 0 END) AS BlankGenders
FROM customers;


-- 5. Value counts for 0/1 columns
SELECT
    'Exited' AS ColumnName,
    Exited AS Value,
    COUNT(*) AS Records
FROM customers
GROUP BY Exited

UNION ALL

SELECT
    'HasCrCard',
    HasCrCard,
    COUNT(*)
FROM customers
GROUP BY HasCrCard

UNION ALL

SELECT
    'IsActiveMember',
    IsActiveMember,
    COUNT(*)
FROM customers
GROUP BY IsActiveMember

ORDER BY ColumnName, Value;

-- Check for invalid non-NULL values (should return 0 rows)
SELECT
    'Exited' AS ColumnName,
    CAST(Exited AS TEXT) AS InvalidValue,
    COUNT(*) AS Records
FROM customers
WHERE Exited NOT IN (0, 1)
GROUP BY Exited

UNION ALL

SELECT
    'HasCrCard',
    CAST(HasCrCard AS TEXT),
    COUNT(*)
FROM customers
WHERE HasCrCard NOT IN (0, 1)
GROUP BY HasCrCard

UNION ALL

SELECT
    'IsActiveMember',
    CAST(IsActiveMember AS TEXT),
    COUNT(*)
FROM customers
WHERE IsActiveMember NOT IN (0, 1)
GROUP BY IsActiveMember;


-- 6. Category counts (Geography, Gender)
SELECT
    'Geography' AS ColumnName,
    Geography AS Category,
    COUNT(*) AS Records
FROM customers
GROUP BY Geography

UNION ALL

SELECT
    'Gender',
    Gender,
    COUNT(*)
FROM customers
GROUP BY Gender

ORDER BY ColumnName, Category;


-- 7. Min/max ranges for numeric columns
SELECT 'Age' AS ColumnName, MIN(Age) AS MinValue, MAX(Age) AS MaxValue
FROM customers

UNION ALL

SELECT 'CreditScore', MIN(CreditScore), MAX(CreditScore)
FROM customers

UNION ALL

SELECT 'Tenure', MIN(Tenure), MAX(Tenure)
FROM customers

UNION ALL

SELECT 'Balance', MIN(Balance), MAX(Balance)
FROM customers

UNION ALL

SELECT 'NumOfProducts', MIN(NumOfProducts), MAX(NumOfProducts)
FROM customers

UNION ALL

SELECT 'EstimatedSalary', MIN(EstimatedSalary), MAX(EstimatedSalary)
FROM customers;


-- 8. Check actual SQLite storage types in Balance
SELECT
    typeof(Balance) AS StoredDataType,
    COUNT(*) AS NumberOfRecords,
    MIN(Balance) AS MinimumBalance,
    MAX(Balance) AS MaximumBalance
FROM customers
GROUP BY typeof(Balance)
ORDER BY StoredDataType;


-- 9. Inspect customers aged 75+ (just to check, not dropping them)
SELECT
    Age,
    COUNT(*) AS NumberOfCustomers
FROM customers
WHERE Age >= 75
GROUP BY Age
ORDER BY Age;


-- 10. Check RowNumber completeness and range (expecting 1-10000)
SELECT
    COUNT(*) AS TotalRows,
    COUNT(RowNumber) AS NonNullRowNumbers,
    COUNT(DISTINCT RowNumber) AS UniqueRowNumbers,
    MIN(RowNumber) AS MinRowNumber,
    MAX(RowNumber) AS MaxRowNumber
FROM customers;

-- Show duplicate RowNumbers, if any
SELECT
    RowNumber,
    COUNT(*) AS Occurrences
FROM customers
GROUP BY RowNumber
HAVING COUNT(*) > 1
ORDER BY Occurrences DESC, RowNumber;