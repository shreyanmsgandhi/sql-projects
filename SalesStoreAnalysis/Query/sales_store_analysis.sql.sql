/* =============================================================================
   PROJECT : Sales Store Analysis (SQL Server)
   PURPOSE : Load, clean and analyse sales data to answer 10 business questions
   RUN     : Once, from top to bottom
   NOTE    : Sales, demand and revenue questions use DELIVERED orders only
   ============================================================================= */

USE SalesStoreAnalysis;
GO

/* =============================================================================
   PART 1: CREATE TABLE AND LOAD DATA
   ============================================================================= */

CREATE TABLE sales_store (
    transaction_id    VARCHAR(15),
    customer_id       VARCHAR(15),
    customer_name     VARCHAR(30),
    customer_age      INT,
    gender            VARCHAR(15),
    product_id        VARCHAR(15),
    product_name      VARCHAR(15),
    product_category  VARCHAR(15),
    quantiy           INT,              -- spelling fixed in Step 2
    prce              DECIMAL(10, 2),   -- spelling fixed in Step 2
    payment_mode      VARCHAR(15),
    purchase_date     DATE,
    time_of_purchase  TIME,
    status            VARCHAR(15)
);
GO

SET DATEFORMAT dmy;

BULK INSERT sales_store
FROM 'D:\Learning\shrey-SQL\Check pROJECT\SalesStore\sales.csv'
WITH (
    FIRSTROW        = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR   = '\n'
);
GO

-- Work on a copy so that the raw data stays untouched
SELECT *
INTO sales
FROM sales_store;
GO

/* =============================================================================
   PART 2: DATA CLEANING
   ============================================================================= */

-- Step 1: Find and remove duplicate transactions --------------------------------

SELECT transaction_id, COUNT(*) AS occurrences
FROM sales
GROUP BY transaction_id
HAVING COUNT(*) > 1;

WITH ranked_sales AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY transaction_id
            ORDER BY transaction_id
        ) AS row_num
    FROM sales
)
DELETE FROM ranked_sales
WHERE row_num > 1
  AND transaction_id IS NOT NULL;
GO

-- Step 2: Correct the column names ----------------------------------------------

EXEC sp_rename 'sales.quantiy', 'quantity', 'COLUMN';
EXEC sp_rename 'sales.prce', 'price', 'COLUMN';
GO

-- Step 3: Check data types ------------------------------------------------------

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'sales';

-- Step 4: Count NULL values in every column -------------------------------------

DECLARE @sql NVARCHAR(MAX);

SELECT @sql = STRING_AGG(
    CAST(
        'SELECT ''' + COLUMN_NAME + ''' AS column_name, COUNT(*) AS null_count '
        + 'FROM ' + QUOTENAME(TABLE_SCHEMA) + '.sales '
        + 'WHERE ' + QUOTENAME(COLUMN_NAME) + ' IS NULL'
    AS NVARCHAR(MAX)),
    ' UNION ALL '
) WITHIN GROUP (ORDER BY ORDINAL_POSITION)
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'sales';

EXEC sp_executesql @sql;
GO

-- Step 5: Treat NULL values -----------------------------------------------------

-- Rows without a transaction ID cannot be traced, so remove them
DELETE FROM sales
WHERE transaction_id IS NULL;

-- Fill missing customer details using the customers' other records
UPDATE sales
SET customer_id = 'CUST9494'
WHERE transaction_id = 'TXN977900';

UPDATE sales
SET customer_id = 'CUST1401'
WHERE transaction_id = 'TXN985663';

UPDATE sales
SET customer_name = 'Mahika Saini',
    customer_age  = 35,
    gender        = 'Male'
WHERE transaction_id = 'TXN432798';

-- Step 6: Standardise categories ------------------------------------------------

UPDATE sales
SET gender = CASE gender
                 WHEN 'Male'   THEN 'M'
                 WHEN 'Female' THEN 'F'
                 ELSE gender
             END;

UPDATE sales
SET payment_mode = 'Credit Card'
WHERE payment_mode = 'CC';

SELECT DISTINCT gender       FROM sales;
SELECT DISTINCT payment_mode FROM sales;
SELECT DISTINCT status       FROM sales;
GO

/* =============================================================================
   PART 3: BUSINESS ANALYSIS
   ============================================================================= */

-- Q1. What are the top 5 products by quantity sold? -----------------------------
-- Why it matters : Shows which products have the highest demand.
-- Action         : Keep these in stock and use them in promotions.

SELECT TOP 5
    product_name,
    SUM(quantity) AS total_quantity_sold
FROM sales
WHERE status = 'delivered'
GROUP BY product_name
ORDER BY total_quantity_sold DESC;


-- Q2. Which products are cancelled most often? ----------------------------------
-- Why it matters : Cancellations lose revenue and reduce customer trust.
-- Action         : Check stock accuracy, delivery time and product details.

SELECT TOP 5
    product_name,
    COUNT(*) AS total_cancelled
FROM sales
WHERE status = 'cancelled'
GROUP BY product_name
ORDER BY total_cancelled DESC;


-- Q3. What time of day has the most orders? -------------------------------------
-- Why it matters : Shows when demand is highest (all order statuses).
-- Action         : Plan staffing, offers and server capacity around the peak.

WITH orders_by_time AS (
    SELECT
        CASE
            WHEN DATEPART(HOUR, time_of_purchase) BETWEEN 0  AND 5  THEN 'Night'
            WHEN DATEPART(HOUR, time_of_purchase) BETWEEN 6  AND 11 THEN 'Morning'
            WHEN DATEPART(HOUR, time_of_purchase) BETWEEN 12 AND 17 THEN 'Afternoon'
            WHEN DATEPART(HOUR, time_of_purchase) BETWEEN 18 AND 23 THEN 'Evening'
            ELSE 'Unknown'
        END AS time_of_day
    FROM sales
)
SELECT
    time_of_day,
    COUNT(*) AS total_orders
FROM orders_by_time
GROUP BY time_of_day
ORDER BY total_orders DESC;


-- Q4. Who are the top 5 highest-spending customers? -----------------------------
-- Why it matters : Identifies the most valuable customers.
-- Action         : Offer loyalty rewards and personalised deals.

SELECT TOP 5
    customer_id,
    customer_name,
    FORMAT(SUM(price * quantity), 'C0', 'en-IN') AS total_spend
FROM sales
WHERE status = 'delivered'
GROUP BY customer_id, customer_name
ORDER BY SUM(price * quantity) DESC;


-- Q5. Which product categories earn the most revenue? ---------------------------
-- Why it matters : Shows where the business makes its money.
-- Action         : Prioritise inventory and marketing for the leading categories.

SELECT
    product_category,
    FORMAT(SUM(price * quantity), 'C0', 'en-IN') AS revenue,
    CAST(
        SUM(price * quantity) * 100.0 / SUM(SUM(price * quantity)) OVER ()
        AS DECIMAL(5, 2)
    ) AS revenue_share_percent
FROM sales
WHERE status = 'delivered'
GROUP BY product_category
ORDER BY SUM(price * quantity) DESC;


-- Q6. What are the cancellation and return rates by category? -------------------
-- Why it matters : High rates point to product or delivery problems.
-- Action         : Cancellations -> check stock and delivery.
--                  Returns       -> check quality and product descriptions.

SELECT
    product_category,
    COUNT(*) AS total_orders,
    CAST(
        COUNT(CASE WHEN status = 'cancelled' THEN 1 END) * 100.0 / COUNT(*)
        AS DECIMAL(5, 2)
    ) AS cancelled_percent,
    CAST(
        COUNT(CASE WHEN status = 'returned' THEN 1 END) * 100.0 / COUNT(*)
        AS DECIMAL(5, 2)
    ) AS returned_percent
FROM sales
GROUP BY product_category
ORDER BY cancelled_percent DESC;


-- Q7. Which payment mode is used most? ------------------------------------------
-- Why it matters : Shows how customers prefer to pay.
-- Action         : Make the popular modes fast and reliable.

SELECT
    payment_mode,
    COUNT(*) AS total_orders,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(5, 2)) AS order_share_percent
FROM sales
GROUP BY payment_mode
ORDER BY total_orders DESC;


-- Q8. How does age group affect spending? ---------------------------------------
-- Why it matters : Shows which age group contributes the most revenue.
-- Action         : Target marketing and recommendations by age group.

WITH sales_by_age AS (
    SELECT
        CASE
            WHEN customer_age BETWEEN 18 AND 25 THEN '18-25'
            WHEN customer_age BETWEEN 26 AND 35 THEN '26-35'
            WHEN customer_age BETWEEN 36 AND 50 THEN '36-50'
            WHEN customer_age >= 51             THEN '51+'
            ELSE 'Other / Unknown'
        END AS age_group,
        price * quantity AS order_value
    FROM sales
    WHERE status = 'delivered'
)
SELECT
    age_group,
    COUNT(*)                                    AS total_orders,
    FORMAT(SUM(order_value), 'C0', 'en-IN')     AS total_spend,
    FORMAT(AVG(order_value), 'C0', 'en-IN')     AS average_order_value
FROM sales_by_age
GROUP BY age_group
ORDER BY SUM(order_value) DESC;


-- Q9. What is the monthly sales trend? ------------------------------------------
-- Why it matters : Reveals seasonal highs and lows.
-- Action         : Plan stock and campaigns ahead of busy months.

SELECT
    FORMAT(purchase_date, 'yyyy-MM')             AS sales_month,
    FORMAT(SUM(price * quantity), 'C0', 'en-IN') AS total_sales,
    SUM(quantity)                                AS total_quantity
FROM sales
WHERE status = 'delivered'
GROUP BY FORMAT(purchase_date, 'yyyy-MM')
ORDER BY sales_month;


-- Q10. Do genders prefer different product categories? --------------------------
-- Why it matters : Shows differences in product preference.
-- Action         : Use gender-based campaigns only if the gap is meaningful.

SELECT
    product_category,
    COUNT(CASE WHEN gender = 'M' THEN 1 END) AS male_orders,
    COUNT(CASE WHEN gender = 'F' THEN 1 END) AS female_orders
FROM sales
WHERE status = 'delivered'
GROUP BY product_category
ORDER BY product_category;
