USE [BankCard];
GO

-- ================= DimDate =================
IF OBJECT_ID('Gold.DimDate') IS NOT NULL DROP TABLE Gold.DimDate;
GO
CREATE TABLE Gold.DimDate (
	datekey    INT NOT NULL PRIMARY KEY,
	full_date  DATE NOT NULL,
	[year]     INT NOT NULL,
	[quarter]  INT NOT NULL,
	[month]    INT NOT NULL,
	month_name VARCHAR(20) NOT NULL,
	[day]      INT NOT NULL,
	day_name   VARCHAR(20) NOT NULL,
	is_weekend BIT NOT NULL
);
GO

DECLARE @start_date DATE, @end_date DATE, @current_date DATE;

SELECT
	@start_date = MIN([transaction_date]),
	@end_date   = MAX([transaction_date])
FROM [Silver].[transaction];

SET @current_date = @start_date;

WHILE @current_date <= @end_date
BEGIN
	INSERT INTO Gold.DimDate (
		datekey, full_date, [year], [quarter], [month],
		month_name, [day], day_name, is_weekend)
	VALUES (
		CAST(FORMAT(@current_date, 'yyyyMMdd') AS INT),
		@current_date,
		YEAR(@current_date),
		DATEPART(QUARTER, @current_date),
		MONTH(@current_date),
		DATENAME(MONTH, @current_date),
		DAY(@current_date),
		DATENAME(WEEKDAY, @current_date),
		CASE WHEN DATEPART(WEEKDAY, @current_date) IN (1,7) THEN 1 ELSE 0 END
	);

	SET @current_date = DATEADD(DAY, 1, @current_date);
END;
GO

-- ================= DimCustomer =================
-- built from Silver.[user]; the key is user_id, renamed to customer_id here
IF OBJECT_ID('Gold.DimCustomer') IS NOT NULL DROP TABLE Gold.DimCustomer;
GO
SELECT
	user_id            AS customer_id,
	current_age,
	retirement_age,
	birth_year,
	birth_month,
	gender,
	[address],
	latitude,
	longitude,
	per_capita_income,
	yearly_income,
	total_debt,
	credit_score,
	num_credit_cards
INTO Gold.DimCustomer
FROM [Silver].[user];
GO

ALTER TABLE Gold.DimCustomer ALTER COLUMN customer_id INT NOT NULL;
ALTER TABLE Gold.DimCustomer ADD CONSTRAINT PK_DimCustomer PRIMARY KEY (customer_id);
GO

-- ================= DimMerchant =================
-- requires Silver.merchants, which is not in 02_silver_layer.sql yet
IF OBJECT_ID('Gold.DimMerchant') IS NOT NULL DROP TABLE Gold.DimMerchant;
GO
SELECT
	merchant_id,
	merchant_name,
	dominant_category,
	is_active
INTO Gold.DimMerchant
FROM [Silver].[merchants];
GO

ALTER TABLE Gold.DimMerchant ALTER COLUMN merchant_id INT NOT NULL;
ALTER TABLE Gold.DimMerchant ADD CONSTRAINT PK_DimMerchant PRIMARY KEY (merchant_id);
GO

-- ================= FactTransaction =================
IF OBJECT_ID('Gold.FactTransaction') IS NOT NULL DROP TABLE Gold.FactTransaction;
GO
SELECT
	[transaction_id],
	CAST(FORMAT([transaction_date], 'yyyyMMdd') AS INT) AS date_key,
	[user_id]      AS customer_id,
	[merchant_id],
	[amount],
	[use_chip],
	[mcc],
	[has_error]
INTO Gold.FactTransaction
FROM [Silver].[transaction];
GO

ALTER TABLE Gold.FactTransaction ALTER COLUMN [transaction_id] INT NOT NULL;
ALTER TABLE Gold.FactTransaction ADD CONSTRAINT PK_FactTransaction PRIMARY KEY ([transaction_id]);
GO

ALTER TABLE Gold.FactTransaction
	ADD CONSTRAINT FK_Fact_DimDate FOREIGN KEY (date_key)
	REFERENCES Gold.DimDate (datekey);
GO

ALTER TABLE Gold.FactTransaction
	ADD CONSTRAINT FK_Fact_DimCustomer FOREIGN KEY (customer_id)
	REFERENCES Gold.DimCustomer (customer_id);
GO

ALTER TABLE Gold.FactTransaction
	ADD CONSTRAINT FK_Fact_DimMerchant FOREIGN KEY ([merchant_id])
	REFERENCES Gold.DimMerchant ([merchant_id]);
GO

-- Indexes
CREATE INDEX IX_Fact_DateKey     ON Gold.FactTransaction (date_key);
CREATE INDEX IX_Fact_CustomerId  ON Gold.FactTransaction (customer_id);
CREATE INDEX IX_Fact_MerchantId  ON Gold.FactTransaction ([merchant_id]);
GO
