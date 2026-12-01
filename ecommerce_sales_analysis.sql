-- CREATE DATABASE ecommerce_profit_analysis;

-- USE ecommerce_profit_analysis;

-- Table ecommerce_sales was created with the Table Data Import Wizard from the Kaggle CSV (34,500 rows).


-- =============
-- Data Checks
-- =============

-- DESCRIBE ecommerce_sales;

-- SELECT COUNT(order_id) AS total_orders 
-- FROM ecommerce_sales;

-- SELECT order_id,COUNT(order_id) AS duplicate_orders
-- FROM ecommerce_sales
-- GROUP BY order_id 
-- HAVING COUNT(order_id) > 1;

-- SELECT COUNT(*) AS null_order_id
-- FROM ecommerce_sales
-- WHERE order_id IS NULL;

-- SELECT COUNT(*) AS null_customer_id
-- FROM ecommerce_sales
-- WHERE customer_id IS NULL;

-- SELECT COUNT(*) AS null_total_amount
-- FROM ecommerce_sales
-- WHERE total_amount IS NULL;

-- SELECT MIN(order_date) AS first_order,MAX(order_date) AS last_order
-- FROM ecommerce_sales;

-- SELECT DISTINCT(region)
-- FROM ecommerce_sales;

-- SELECT DISTINCT(category)
-- FROM ecommerce_sales;

-- SELECT DISTINCT(payment_method)
-- FROM ecommerce_sales;

-- SELECT returned,COUNT(order_id) AS total_orders
-- FROM ecommerce_sales
-- GROUP BY returned;


-- INSIGHT:
-- The dataset has 34,500 orders from 12 Sep 2023 to 11 Sep 2025 (2 years).
-- There are no duplicate order_id values and no NULL values so the data is clean and ready for analysis.
-- 5.52% of orders (1,903) were returned. This is explored further in the Returns analysis.



-- ==============
-- Safe Handling
-- ==============

-- CREATE TABLE ecommerce_sales_backup AS
-- SELECT * FROM ecommerce_sales;

-- SELECT COUNT(*) AS backup_rows
-- FROM ecommerce_sales_backup;

-- ALTER TABLE ecommerce_sales
-- ADD COLUMN remarks VARCHAR(50);

-- SET SQL_SAFE_UPDATES = 0;

-- UPDATE ecommerce_sales
-- SET remarks = 'Returned'
-- WHERE returned = 'Yes';

-- UPDATE ecommerce_sales
-- SET remarks = 'Delivered'
-- WHERE returned = 'No';

-- SELECT remarks,COUNT(order_id) AS total_orders
-- FROM ecommerce_sales
-- GROUP BY remarks;

-- SET AUTOCOMMIT = 0;

-- DELETE FROM ecommerce_sales
-- WHERE order_id = 'O102000';

-- SELECT order_id
-- FROM ecommerce_sales
-- WHERE order_id = 'O102000';

-- ROLLBACK;

-- SET AUTOCOMMIT = 1;

-- SELECT order_id
-- FROM ecommerce_sales
-- WHERE order_id = 'O102000';

-- ALTER TABLE ecommerce_sales 
-- DROP COLUMN remarks;

-- SET SQL_SAFE_UPDATES = 1;



-- INSIGHT:
--  Before changing any data, I created a backup table with 34,500 rows.
-- I added a temporary remarks column and labelled 1,903 orders as Returned and 32,597 as Delivered.
-- I tested a DELETE inside a transaction (AUTOCOMMIT = 0) and used ROLLBACK to restore the order, proving changes can be undone safely.



-- ================
-- Database Design
-- ================

-- SELECT customer_id,COUNT(DISTINCT(customer_age)) AS distinct_ages
-- FROM ecommerce_sales
-- GROUP BY customer_id 
-- HAVING COUNT(DISTINCT(customer_age)) > 1;

-- SELECT customer_id,COUNT(DISTINCT(customer_gender)) AS distinct_genders
-- FROM ecommerce_sales
-- GROUP BY customer_id
-- HAVING COUNT(DISTINCT(customer_gender)) > 1;

-- SELECT product_id,COUNT(DISTINCT(category)) AS distinct_categories
-- FROM ecommerce_sales
-- GROUP BY product_id
-- HAVING COUNT(DISTINCT(category)) > 1;

-- CREATE TABLE payment_methods (
-- payment_method VARCHAR(30) PRIMARY KEY,
-- payment_type VARCHAR(20)
-- );

-- INSERT INTO payment_methods (payment_method,payment_type) VALUES
-- ('Credit Card','Online'),
-- ('Debit Card','Online'),
-- ('COD','Cash on Delivery'),
-- ('PayPal','Online'),
-- ('UPI','Online'),
-- ('Wallet','Online');

-- SELECT * FROM payment_methods;

-- ALTER TABLE ecommerce_sales MODIFY COLUMN order_id VARCHAR(20);

--  ALTER TABLE ecommerce_sales
--  ADD PRIMARY KEY (order_id);

-- ALTER TABLE ecommerce_sales
-- ADD CONSTRAINT fk_payment_methods FOREIGN KEY (payment_method) REFERENCES payment_methods(payment_method)
-- ON UPDATE CASCADE ON DELETE RESTRICT;

-- SELECT ecommerce_sales.order_id,ecommerce_sales.payment_method,payment_methods.payment_type
-- FROM ecommerce_sales
-- INNER JOIN payment_methods ON ecommerce_sales.payment_method = payment_methods.payment_method
-- ORDER BY ecommerce_sales.order_id LIMIT 10;

 
-- INSIGHT:
-- The data is inconsistent: 7,411 customers have more than one age, 6,391 customers have
-- more than one gender, and 6,661 products appear under more than one category.
-- Because of this, I did not create separate customers or products tables, as they would hold unreliable values.
-- Instead I created a payment_methods lookup table (6 rows) and used a PRIMARY KEY, a FOREIGN KEY and an
-- INNER JOIN to compare sales by payment type (Online vs Cash on Delivery).



-- ===============
-- Sales & Profit
-- ===============

-- SELECT SUM(total_amount) AS total_sales,AVG(total_amount) AS avg_order_value
-- FROM ecommerce_sales;

-- SELECT region,SUM(total_amount) AS total_sales
-- FROM ecommerce_sales
-- GROUP BY region
-- ORDER BY SUM(total_amount) DESC;

-- SELECT category,SUM(total_amount) AS total_sales,AVG(profit_margin) AS avg_profit
-- FROM ecommerce_sales
-- GROUP BY category
-- ORDER BY SUM(total_amount) DESC;

-- SELECT payment_methods.payment_type,SUM(ecommerce_sales.total_amount) AS total_sales
-- FROM payment_methods
-- INNER JOIN ecommerce_sales ON ecommerce_sales.payment_method = payment_methods.payment_method
-- GROUP BY payment_methods.payment_type;


-- INSIGHT:
-- Total sales are 5.87M with an average order value of 170.01.
-- South is the top region (1.30M) and Central is the lowest (0.94M).
-- Electronics is the top category (3.32M) and also has the highest average profit per order (55.7),
-- while Grocery has a negative average profit per order (-2.26), so it loses money on average.
-- Online payments generate 5.15M in sales, compared to 0.72M for Cash on Delivery.



-- =================
-- RETURNS ANALYSIS
-- =================

-- SELECT COUNT(returned) AS returned_orders
-- FROM ecommerce_sales
-- WHERE returned = 'Yes';

-- SELECT category,COUNT(returned) AS returned_orders
-- FROM ecommerce_sales
-- WHERE returned = 'Yes'
-- GROUP BY category
-- ORDER BY COUNT(returned) DESC;

-- SELECT region,COUNT(returned) AS returned_orders
-- FROM ecommerce_sales
-- WHERE returned = 'Yes'
-- GROUP BY region
-- ORDER BY COUNT(returned) DESC;

-- SELECT payment_methods.payment_type,COUNT(ecommerce_sales.returned) AS returned_orders
-- FROM payment_methods
-- INNER JOIN ecommerce_sales ON ecommerce_sales.payment_method = payment_methods.payment_method
-- WHERE returned = 'Yes'
-- GROUP BY payment_methods.payment_type
-- ORDER BY COUNT(ecommerce_sales.returned) DESC;


-- INSIGHT: A total of 1,903 orders were returned.
-- Fashion has the most returns (518) and Grocery the fewest (53).
-- South has the most returns (431) and Central the fewest (287).
-- Online orders account for 1,691 returns, compared to 212 for Cash on Delivery.


-- ==================
-- Customer Analysis
-- ==================

-- SELECT customer_gender,COUNT(order_id) AS total_orders,SUM(total_amount) AS total_sales
-- FROM ecommerce_sales
-- GROUP BY customer_gender;

-- SELECT customer_id,SUM(total_amount) AS total_spent
-- FROM ecommerce_sales
-- GROUP BY customer_id
-- ORDER BY SUM(total_amount) DESC
-- LIMIT 10;

-- SELECT customer_id,COUNT(order_id) AS total_orders
-- FROM ecommerce_sales
-- GROUP BY customer_id
-- ORDER BY COUNT(order_id) DESC
-- LIMIT 10;

-- SELECT
--    CASE
-- 	  WHEN customer_age < 30 THEN 'Under 30'
--       WHEN customer_age <= 50 THEN '30 to 50'
--       ELSE 'Above 50'
--       END AS age_group,
--   COUNT(order_id) AS total_orders 
--   FROM ecommerce_sales
--   GROUP BY age_group
--   ORDER BY COUNT(order_id) DESC;


-- INSIGHT: 
-- Female customers generate the most orders (16,818) and sales (2.85M), with Male customers
-- slightly behind (16,310 orders, 2.79M sales). The Other group has 1,372 orders.
-- The highest spending customer is C16655 (13,885.10), and the most orders come from C11573 and C16704 (13 each).
-- The 30 to 50 age group places the most orders (14,000), while Under 30 places the fewest (7,948).


-- ====================
-- Time Trend Analysis
-- ====================

-- SELECT YEAR(order_date) AS order_year,SUM(total_amount) AS total_sales
-- FROM ecommerce_sales
-- GROUP BY order_year
-- ORDER BY SUM(total_amount) DESC;

-- SELECT YEAR(order_date) AS order_year,MONTH(order_date) AS order_month,SUM(total_amount) AS total_sales
-- FROM ecommerce_sales
-- GROUP BY order_year,order_month
-- ORDER BY order_year,order_month;

-- SELECT order_date, SUM(total_amount) AS total_sales
-- FROM ecommerce_sales
-- GROUP BY order_date
-- ORDER BY SUM(total_amount) DESC
-- LIMIT 5;


-- 
-- INSIGHT: 2024 has the highest yearly sales (2.93M). 2023 (0.91M) and 2025 (2.02M) are partial years,
-- as the data runs from 12 Sep 2023 to 11 Sep 2025.
-- December 2024 is the highest sales month (278,154), while August 2024 is the lowest full month (212,613).
-- The single best day is 22 March 2024 (21,314.45).


-- ===============================
-- JOIN, UNION, ROLLUP & Subquery
-- ===============================

-- SELECT payment_methods.payment_method,ecommerce_sales.order_id
-- FROM payment_methods
-- LEFT JOIN ecommerce_sales ON ecommerce_sales.payment_method = payment_methods.payment_method
-- WHERE ecommerce_sales.order_id IS NULL;

-- SELECT ecommerce_sales.order_id,payment_methods.payment_method
-- FROM ecommerce_sales
-- RIGHT JOIN payment_methods ON payment_methods.payment_method = ecommerce_sales.payment_method
-- WHERE ecommerce_sales.order_id IS NULL;

-- SELECT 'Returned' AS status,COUNT(order_id) AS total_orders,SUM(total_amount) AS total_sales
-- FROM ecommerce_sales
-- WHERE returned = 'Yes'
-- UNION ALL
-- SELECT 'Not Returned',COUNT(order_id),SUM(total_amount)
-- FROM ecommerce_sales
-- WHERE returned = 'No';

-- SELECT region,category,SUM(total_amount) AS total_sales
-- FROM ecommerce_sales
-- GROUP BY region,category
-- WITH ROLLUP;

-- SELECT order_id,total_amount
-- FROM ecommerce_sales
-- WHERE total_amount = (SELECT MAX(total_amount) FROM ecommerce_sales);


-- INSIGHT:
-- Every payment method has orders; no payment method is without sales (LEFT and RIGHT JOIN returned no rows).
-- 1,903 orders were returned and 32,597 were not returned.
-- Using ROLLUP, the grand total sales are 5.87M, and the region subtotals show that South generates the most sales (1.30M).
-- The biggest single order is O120765 with a total of 12,931.80.


-- ====================
-- Views for Power BI
-- ====================

-- CREATE VIEW vw_region_performance AS
-- SELECT region,COUNT(order_id) AS total_orders,SUM(total_amount) AS total_sales
-- FROM ecommerce_sales
-- GROUP BY region;

-- CREATE VIEW vw_category_performance AS
-- SELECT category,COUNT(order_id) AS total_orders,SUM(total_amount) AS total_sales,AVG(profit_margin) AS avg_profit_per_order
-- FROM ecommerce_sales
-- GROUP BY category;

-- CREATE VIEW vw_monthly_trend AS
-- SELECT YEAR(order_date) AS order_year,MONTH(order_date) AS order_month,SUM(total_amount) AS total_sales
-- FROM ecommerce_sales
-- GROUP BY order_year,order_month
-- ORDER BY order_year,order_month;


-- SELECT * FROM vw_region_performance;
-- SELECT * FROM vw_category_performance;
-- SELECT * FROM vw_monthly_trend;


-- INSIGHT: 
-- I created three views (region, category and monthly trend) that summarise the data
-- and will be used as the data source for the Power BI dashboard.
