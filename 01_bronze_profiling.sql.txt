USE [BankCard];
GO

-- Customers

-- ========= 1- Nulls =========

SELECT 
	SUM(CASE WHEN [customer_id] IS NULL OR [customer_id] = '' THEN 1 ELSE 0 END ) AS blank_id,
	SUM(CASE WHEN [first_name] IS NULL OR [first_name] = '' THEN 1 ELSE 0 END) AS blank_first_name,
	SUM(CASE WHEN [gender] IS NULL OR [gender]  = '' THEN 1 ELSE 0 END) AS blank_gender,
	SUM(CASE WHEN [email_domain] IS NULL OR [email_domain] = '' THEN 1 ELSE 0 END) AS blank_email_domain
FROM [Bronze].[Customers];


-- ========= 2- values that fail numeric conversion =========

SELECT * 
FROM [Bronze].[Customers]
WHERE TRY_CAST([customer_id] AS INT) IS NULL;


SELECT * 
FROM [Bronze].[Customers]
WHERE TRY_CAST([zip] AS decimal(10,2)) IS NULL;


SELECT * 
FROM [Bronze].[Customers]
WHERE TRY_CAST([lat] AS decimal(10,2)) IS NULL;








-- ========= 3-Inconsistent categorical values =========

SELECT DISTINCT 
	gender,
	COUNT(*) AS CNT
FROM [Bronze].[Customers]
GROUP BY (gender);

-- ========= 4-Duplicates IDs =========
SELECT 
	[customer_id],
	COUNT(*) AS CNT
FROM [Bronze].[Customers]
GROUP BY ([customer_id])
HAVING COUNT(*) > 1;


-- ========= 5-Total rows count =========
SELECT COUNT(*) AS total_rows
FROM [Bronze].[Customers];


-- Merchants


-- ========= 1- Nulls =========

SELECT 
	SUM(CASE WHEN [merchant_id] IS NULL OR [merchant_id] = '' THEN 1 ELSE 0 END ) AS blank_id,
	SUM(CASE WHEN [merchant_name] IS NULL OR [merchant_name] = '' THEN 1 ELSE 0 END) AS blank_names,
	SUM(CASE WHEN [dominant_category] IS NULL OR [dominant_category]  = '' THEN 1 ELSE 0 END) AS blank_category,
	SUM(CASE WHEN [is_active] IS NULL OR [is_active] = '' THEN 1 ELSE 0 END) AS blank_status
FROM [Bronze].[Merchants];
		
--  ========= 2- Orphan Cards =========

SELECT m.*
FROM [Bronze].[Merchants] AS m
LEFT JOIN [Bronze].[Transactions] AS t
	ON TRY_CAST(m.[merchant_id] AS INT ) = TRY_CAST(t.[merchant_id] AS INT ) 
WHERE t.[merchant_id]  IS NULL;


--  ========= 2- Innconsistent categorical values =========

SELECT DISTINCT
	[merchant_name],
	COUNT (*) AS CNT
FROM [Bronze].[Merchants]
GROUP BY [merchant_name];



SELECT DISTINCT
	[is_active],
	COUNT (*) AS CNT
FROM [Bronze].[Merchants]
GROUP BY [is_active];






-- ========= 3- Duplicates =========

SELECT 
	[merchant_id],
	COUNT(*) AS CNT
FROM [Bronze].[Merchants]
GROUP BY ([merchant_id])
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS Total_Rows FROM [Bronze].[Merchants];

-- transaction

-- ========= 1- Nulls =========


SELECT 
	SUM(CASE WHEN [transaction_id] IS NULL OR [transaction_id] = '' THEN 1 ELSE 0 END ) AS blank_id,
	SUM(CASE WHEN [trans_date_trans_time] IS NULL OR [trans_date_trans_time] = '' THEN 1 ELSE 0 END) AS blank_date,
	SUM(CASE WHEN [amt] IS NULL OR [amt]  = '' THEN 1 ELSE 0 END) AS blank_amount,
	SUM(CASE WHEN [merchant_id] IS NULL OR [merchant_id] = '' THEN 1 ELSE 0 END) AS blank_merchant_id,
	SUM(CASE WHEN [channel] IS NULL OR [channel] = '' THEN 1 ELSE 0 END) AS blank_channel,
	SUM(CASE WHEN [is_fraud] IS NULL OR [is_fraud] = '' THEN 1 ELSE 0 END) AS blank_fraud
FROM [Bronze].[Transactions];




-- ========= 2- Date Conversion =========

SELECT *
FROM [Bronze].[Transactions]
WHERE TRY_CAST([trans_date_trans_time] AS DATE) IS NULL;



-- ========= 3- Numerical Conversion =========

SELECT *
FROM [Bronze].[transactions]
WHERE TRY_CAST(REPLACE([amt], '$', '') AS DECIMAL(12,2)) IS NULL;


-- ========= 4- Orphan transactions =========

SELECT COUNT(*) AS orphan_users
FROM [Bronze].[transactions] AS t
LEFT JOIN [Bronze].[Customers] AS c
	ON TRY_CAST(c.customer_id AS INT) = TRY_CAST(t.customer_id AS INT)
WHERE c.customer_id IS NULL;


SELECT COUNT(*) AS orphan_cards
FROM [Bronze].[transactions] AS t
LEFT JOIN [Bronze].[Merchants] AS m
	ON TRY_CAST(m.merchant_id AS INT) = TRY_CAST(t.merchant_id AS INT)
WHERE m.merchant_id IS NULL;









-- ========= 5- Duplicate transaction IDs =========

SELECT
	[transaction_id],
	COUNT(*) AS CNT
FROM [Bronze].[transactions]
GROUP BY [transaction_id]
HAVING COUNT(*) > 1;
