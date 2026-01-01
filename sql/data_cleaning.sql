-- Project: Smart Retail Sales Intelligence

-- 1. View raw data

CREATE TABLE retail_sales_dataset (
    transaction_id VARCHAR(50),
    transaction_date DATE,
    customer_id VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    product_category VARCHAR(100),
    quantity INT,
    price_per_unit NUMERIC(10,2),
    total_amount NUMERIC(12,2)
);

SELECT * FROM retail_sales_dataset;

-- 2. Remove rows with NULL critical values
DELETE FROM retail_sales_dataset
WHERE transaction_id IS NULL
   OR customer_id IS NULL
   OR total_amount IS NULL;

-- 3. Remove duplicate records
DELETE FROM retail_sales_dataset
WHERE ctid NOT IN (
    SELECT MIN(ctid)
    FROM retail_sales_dataset
    GROUP BY transaction_id
);

-- 4. Standardize date column
-- (Skip if already DATE type)
UPDATE retail_sales_dataset
SET transaction_date = DATE(transaction_date);

-- 5. Add derived columns for analysis
ALTER TABLE retail_sales_dataset ADD COLUMN year INT;
ALTER TABLE retail_sales_dataset ADD COLUMN month INT;
ALTER TABLE retail_sales_dataset ADD COLUMN month_name TEXT;

UPDATE retail_sales_dataset
SET year = EXTRACT(YEAR FROM transaction_date),
    month = EXTRACT(MONTH FROM transaction_date),
    month_name = TO_CHAR(transaction_date, 'Month');

-- 6. Simulate cost & profit (Assumption based)
ALTER TABLE retail_sales_dataset ADD COLUMN estimated_cost NUMERIC;
ALTER TABLE retail_sales_dataset ADD COLUMN profit NUMERIC;
ALTER TABLE retail_sales_dataset ADD COLUMN profit_margin NUMERIC;

UPDATE retail_sales_dataset
SET estimated_cost = total_amount * 0.70,
    profit = total_amount - (total_amount * 0.70),
    profit_margin = (total_amount - (total_amount * 0.70)) / total_amount;

-- Cleaned dataset ready


SELECT transaction_id, COUNT(*)
FROM retail_sales_dataset
GROUP BY transaction_id
HAVING COUNT(*) > 1;


DELETE FROM retail_sales_dataset
WHERE transaction_id IS NULL
   OR customer_id IS NULL
   OR total_amount IS NULL;


CREATE TABLE retail_sales_cleaned AS
SELECT *
FROM retail_sales_dataset;