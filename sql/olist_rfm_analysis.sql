
-- ============================================
-- Brazilian E-Commerce Customer Segmentation Project
-- OLIST RFM SEGMENTATION ANALYSIS
-- ============================================
-- 
-- Purpose: RFM analysis on 99,441 Olist customers from 2016-2018.
-- Database Name: olist_rfm
-- Author: Nishita Jangra
-- 
-- Contents:
-- 1. PHASE 1: DATA SETUP (database/table creation, data loading)
-- 2. PHASE 2A: RFM CALCULATION (raw RFM metrics, scoring, segmentation)
-- 3. PHASE 2B: BUSINESS QUESTIONS (5 analytical questions)
-- 4. PHASE 3: VERIFICATION QUERIES (data quality checks)
-- 
-- ============================================
-- PHASE 1: DATA SETUP 
-- ============================================

CREATE DATABASE olist_rfm;
USE olist_rfm;

CREATE TABLE customers (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state VARCHAR(5)
);

CREATE TABLE orders (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);

CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);

CREATE TABLE order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title VARCHAR(255),
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
);

CREATE TABLE products (
    product_id VARCHAR(50),
    product_category_name VARCHAR(100),
    product_name_lenght INT NULL,
    product_description_lenght INT NULL,
    product_photos_qty INT NULL,
    product_weight_g INT NULL,
    product_length_cm INT NULL,
    product_height_cm INT NULL,
    product_width_cm INT NULL
);

CREATE TABLE sellers (
    seller_id VARCHAR(50),
    seller_zip_code_prefix VARCHAR(10),
    seller_city VARCHAR(100),
    seller_state VARCHAR(5)
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix VARCHAR(10),
    geolocation_lat DECIMAL(18,15),
    geolocation_lng DECIMAL(18,15),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(5)
);

CREATE TABLE category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

-- -------------------------------------------
-- DATA LOADING NOTE
-- -------------------------------------------
-- All 8 tables were loaded from the Olist Brazilian E-Commerce dataset (Kaggle) using LOAD DATA INFILE.
-- -------------------------------------------
--
-- Tables loaded:
-- customers       → 99,441 rows
-- orders          → 99,441 rows
-- order_items     → 112,650 rows
-- order_payments  → 103,886 rows
-- products        → 32,951 rows
-- sellers         → 3,095 rows
-- geolocation     → 1,000,163 rows
-- category_translation → 71 rows
-- order_reviews   → skipped (Reviews measure customer satisfaction, not purchase behaviour which is core RFM analysis.
-- 							   Also, datetime import error Code 1292.
 -- 					 	   order_reviews would be useful for a future satisfaction-vs-segment analysis)
--
-- See README.md for full setup instructions.
-- -----------------------------------------------

-- ============================================
-- PHASE 2A: RFM CALCULATION
-- ============================================

-- Step 1: Find the Reference Date (most recent order date in the dataset).
SELECT 
	MAX(DATE(order_purchase_timestamp)) AS reference_date 
FROM orders;
-- result: 2018-10-17     --This becomes our "today" for calculating Recency.

-- Step 2: Check Order Status Values(to identify which to exclude from RFM)
SELECT order_status, COUNT(*) AS total_order_count
FROM orders
GROUP BY order_status
ORDER BY total_order_count DESC;
-- exclude 'canceled' and 'unavailable' orders only.

-- step 3: Calculate raw RFM metrics
CREATE TABLE customer_rfm_raw AS
SELECT 
    c.customer_unique_id,
    DATEDIFF(
        (SELECT MAX(order_purchase_timestamp) FROM orders),
        MAX(o.order_purchase_timestamp)
    ) AS recency_days,
    COUNT(DISTINCT o.order_id) AS frequency,
    ROUND(SUM(op.payment_value), 2) AS monetary
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_payments op ON o.order_id = op.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_unique_id;

-- Verification:
SELECT COUNT(*) AS unique_customers 
FROM customer_rfm_raw;
-- unique_customers : 94989

-- NULL check on customer_rfm_raw
SELECT 
    SUM(CASE WHEN customer_unique_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN recency_days IS NULL THEN 1 ELSE 0 END) AS null_recency,
    SUM(CASE WHEN frequency IS NULL THEN 1 ELSE 0 END) AS null_frequency,
    SUM(CASE WHEN monetary IS NULL THEN 1 ELSE 0 END) AS null_monetary
FROM customer_rfm_raw;

SELECT * FROM customer_rfm_raw 
ORDER BY monetary DESC LIMIT 10;
-- Results Summary
-- 94,989 unique customers (less than 99,441 because repeat customers were merged)
-- 0 null values, 0 duplicates, 0 warnings (clean execution)
-- Top 10 monetary customers visible

-- Step 4: Add RFM Scores(helps businesses to identify consumer behaviour and predict future)
CREATE TABLE customer_rfm AS
SELECT 
    customer_unique_id,
    recency_days,
    frequency,
    monetary,
    NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
    CASE 
        WHEN frequency = 1 THEN 1
        WHEN frequency = 2 THEN 3
        WHEN frequency = 3 THEN 4
        WHEN frequency >= 4 THEN 5
    END AS f_score,
    NTILE(5) OVER (ORDER BY monetary) AS m_score
FROM customer_rfm_raw;

-- verification: f-score distribution
SELECT 
    f_score, 
    MIN(frequency) AS min_freq, 
    MAX(frequency) AS max_freq, 
    COUNT(*) AS customer_count
FROM customer_rfm
GROUP BY f_score
ORDER BY f_score;
-- result:
-- f_score | min_freq | max_freq | customer_count
--   1	   |    1     | 	1	 |   92101
--   3	   |    2     |	    2    |  2652
--   4	   |    3     |  	3    | 	188
--   5     | 	4	  |    16    |	48

-- verification:
SELECT COUNT(*) 
FROM customer_rfm;
-- result: 94989 customers


-- Step 5: Create customer segments (8 segments based on RFM patterns)
--            a. Disable safe update mode for this session
SET SQL_SAFE_UPDATES = 0;
--            b. Add the segment column
ALTER TABLE customer_rfm ADD COLUMN segment VARCHAR(50);
--            c. Assigning segment to each customer
UPDATE customer_rfm
SET segment = CASE
    -- REPEAT BUYERS (3% of customers)
    WHEN f_score >= 4 AND r_score >= 4 AND m_score >= 4 THEN 'Champions'
    WHEN f_score >= 3 AND r_score >= 3 THEN 'Loyal Customers'
    WHEN f_score >= 3 AND r_score <= 2 THEN 'At Risk Loyal'
    
    -- ONE-TIME BUYERS (97%)
    WHEN f_score = 1 AND r_score >= 4 AND m_score >= 4 THEN 'Promising New Customers'
    WHEN f_score = 1 AND r_score >= 4 THEN 'New Customers'
    WHEN f_score = 1 AND r_score <= 2 AND m_score >= 4 THEN 'Lost High-Value'
    WHEN f_score = 1 AND r_score <= 2 THEN 'Lost'
    
    -- Middle ground
    ELSE 'Need Attention'
END;

--             d. Re-enable safe update mode
SET SQL_SAFE_UPDATES = 1;

-- Verification: Segment distribution
SELECT 
    segment, 
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_total,
    ROUND(AVG(recency_days), 0) AS avg_recency,
    ROUND(AVG(frequency), 2) AS avg_frequency,
    ROUND(AVG(monetary), 2) AS avg_monetary
FROM customer_rfm
GROUP BY segment
ORDER BY customer_count DESC;

-- NULL check on customer_rfm
SELECT 
    SUM(CASE WHEN customer_unique_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN recency_days IS NULL THEN 1 ELSE 0 END) AS null_recency,
    SUM(CASE WHEN frequency IS NULL THEN 1 ELSE 0 END) AS null_frequency,
    SUM(CASE WHEN monetary IS NULL THEN 1 ELSE 0 END) AS null_monetary,
    SUM(CASE WHEN r_score IS NULL THEN 1 ELSE 0 END) AS null_r_score,
    SUM(CASE WHEN f_score IS NULL THEN 1 ELSE 0 END) AS null_f_score,
    SUM(CASE WHEN m_score IS NULL THEN 1 ELSE 0 END) AS null_m_score,
    SUM(CASE WHEN segment IS NULL THEN 1 ELSE 0 END) AS null_segment
FROM customer_rfm;
-- result: 0 NULL values


-- ============================================
-- PHASE 2B: BUSINESS QUESTIONS (1-5)
-- ============================================

-- Question 1: Which customer segments generate the majority of revenue?
SELECT 
    segment,
    COUNT(*) AS customer_count,
    ROUND(SUM(monetary), 2) AS total_revenue,
    ROUND(AVG(monetary), 2) AS avg_revenue_per_customer,
    ROUND(SUM(monetary) * 100.0 / (SELECT SUM(monetary) FROM customer_rfm), 2) AS pct_of_total_revenue
FROM customer_rfm
GROUP BY segment
ORDER BY total_revenue DESC;
/* Aggregates revenue and customer count per segment, with each segment's share of total revenue.
   Ordered by revenue to identify the highest-contributing segments. */
 -- answer: 'Promising New Customers' segment generates maximum revenue with total_revenue around 4438062

/* 
 Question 2: Which segments are at risk of churning?
 Categorizes segments by churn risk based on recency and historical value, 
 and shows total revenue exposure for each risk level. 
 */
SELECT 
    segment,
    COUNT(*) AS customer_count,
    ROUND(AVG(recency_days), 0) AS avg_days_since_purchase,
    ROUND(SUM(monetary), 2) AS revenue_at_risk,
    ROUND(SUM(monetary) * 100.0 / (SELECT SUM(monetary) FROM customer_rfm), 2) AS pct_of_total_revenue,
    CASE 
        WHEN segment IN ('At Risk Loyal', 'Lost High-Value') THEN 'HIGH RISK'
        WHEN segment = 'Need Attention' THEN 'MEDIUM RISK'
        WHEN segment IN ('Promising New Customers', 'New Customers') THEN 'NOT YET (recent buyers)'
        WHEN segment = 'Lost' THEN 'ALREADY CHURNED'
        WHEN segment IN ('Champions', 'Loyal Customers') THEN 'PROTECTED'
    END AS churn_risk_status
FROM customer_rfm
GROUP BY segment
ORDER BY revenue_at_risk DESC;

/*
For each segment:

Calculates customer count, average recency, total revenue, and % of total revenue
Classifies each segment into a churn risk category using CASE WHEN

Why CASE WHEN here: Different segments have different relationships with churn. By labeling them, you turn raw numbers into a decision-ready 
framework — marketing can immediately see which segments to focus on.
*/

-- Question 3: Where should the marketing team focus their efforts to receive the highest possible return on investment?
SELECT 
    CASE
        WHEN segment = 'Promising New Customers' THEN 1
        WHEN segment = 'Lost High-Value' THEN 2
        WHEN segment = 'At Risk Loyal' THEN 3
        WHEN segment = 'Champions' THEN 4
        WHEN segment = 'Loyal Customers' THEN 5
        WHEN segment = 'Need Attention' THEN 6
        WHEN segment = 'New Customers' THEN 7
        WHEN segment = 'Lost' THEN 8
    END AS priority_rank,
    segment,
    COUNT(*) AS customer_count,
    ROUND(AVG(monetary), 2) AS avg_customer_value,
    ROUND(SUM(monetary), 2) AS total_revenue,
    CASE
        WHEN segment = 'Promising New Customers' THEN 'Repeat Purchase Campaign'
        WHEN segment = 'Lost High-Value' THEN 'Win-Back Campaign'
        WHEN segment = 'At Risk Loyal' THEN 'Urgent Retention'
        WHEN segment = 'Champions' THEN 'VIP Retention'
        WHEN segment = 'Loyal Customers' THEN 'Loyalty Building'
        WHEN segment = 'Need Attention' THEN 'Re-Engagement Test'
        WHEN segment = 'New Customers' THEN 'Onboarding Sequence'
        WHEN segment = 'Lost' THEN 'Do Not Invest'
    END AS recommended_strategy,
    ROUND(
        CASE
            WHEN segment = 'Promising New Customers' THEN SUM(monetary) * 0.20
            WHEN segment = 'Lost High-Value' THEN SUM(monetary) * 0.08
            WHEN segment = 'At Risk Loyal' THEN SUM(monetary) * 0.20
            WHEN segment = 'Champions' THEN SUM(monetary) * 0.80
            WHEN segment = 'Loyal Customers' THEN SUM(monetary) * 0.50
            WHEN segment = 'Need Attention' THEN SUM(monetary) * 0.10
            WHEN segment = 'New Customers' THEN SUM(monetary) * 0.10
            WHEN segment = 'Lost' THEN SUM(monetary) * 0.02
        END, 2
    ) AS estimated_revenue_impact
FROM customer_rfm
GROUP BY segment
ORDER BY priority_rank ASC;
-- Ranks segments by marketing priority based on revenue at stake and conversion potential.


-- Question 4: Which Brazilian states have the highest concentration of at-risk customers, and do they warrant campaign creation in these regions?
WITH customer_state_lookup AS (
    SELECT customer_unique_id, MAX(customer_state) AS customer_state
    FROM customers
    GROUP BY customer_unique_id
),
state_summary AS (
    SELECT 
        csl.customer_state,
        COUNT(*) AS total_customers,
        SUM(CASE WHEN crfm.segment IN ('At Risk Loyal', 'Lost High-Value', 'Need Attention') 
                 THEN 1 ELSE 0 END) AS at_risk_customers,
        SUM(CASE WHEN crfm.segment IN ('At Risk Loyal', 'Lost High-Value', 'Need Attention') 
                 THEN crfm.monetary ELSE 0 END) AS at_risk_revenue,
        SUM(crfm.monetary) AS total_state_revenue
    FROM customer_rfm crfm
    JOIN customer_state_lookup csl ON crfm.customer_unique_id = csl.customer_unique_id
    GROUP BY csl.customer_state
)
SELECT 
    customer_state,
    total_customers,
    at_risk_customers,
    ROUND(at_risk_customers * 100.0 / total_customers, 2) AS pct_at_risk,
    ROUND(at_risk_revenue, 2) AS at_risk_revenue,
    ROUND(at_risk_revenue * 100.0 / total_state_revenue, 2) AS pct_revenue_at_risk
FROM state_summary
WHERE total_customers >= 50
ORDER BY at_risk_revenue DESC
LIMIT 15;
-- Maps at-risk segments (HIGH and MEDIUM risk) to customer states and ranks 
-- states by both absolute revenue exposure and concentration percentage.


-- Question 5: Which product categories have high correlation with high-value customers, and which categories only attract single customers?
WITH customer_category_pairs AS (
    -- One row per (customer, category) with their spending in that category
    SELECT 
        c.customer_unique_id,
        ct.product_category_name_english AS category,
        SUM(oi.price) AS category_revenue
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    JOIN category_translation ct ON p.product_category_name = ct.product_category_name
    GROUP BY c.customer_unique_id, ct.product_category_name_english
),
category_summary AS (
    SELECT 
        ccp.category,
        COUNT(DISTINCT ccp.customer_unique_id) AS unique_customers,
        ROUND(SUM(ccp.category_revenue), 2) AS total_category_revenue,
        ROUND(AVG(ccp.category_revenue), 2) AS avg_spend_per_customer,
        SUM(CASE WHEN crfm.segment IN ('Champions', 'Loyal Customers', 'At Risk Loyal', 'Lost High-Value') 
                 THEN 1 ELSE 0 END) AS high_value_customers,
        SUM(CASE WHEN crfm.f_score >= 3 THEN 1 ELSE 0 END) AS repeat_buyers
    FROM customer_category_pairs ccp
    JOIN customer_rfm crfm ON ccp.customer_unique_id = crfm.customer_unique_id
    GROUP BY ccp.category
)
SELECT 
    category,
    unique_customers,
    total_category_revenue,
    avg_spend_per_customer,
    ROUND(high_value_customers * 100.0 / unique_customers, 2) AS pct_high_value,
    ROUND(repeat_buyers * 100.0 / unique_customers, 2) AS pct_repeat_buyers
FROM category_summary
WHERE unique_customers >= 200
ORDER BY total_category_revenue DESC
LIMIT 15;


-- ============================================
-- PHASE 3: DATA QUALITY & VERIFICATION
-- ============================================

-- Verification 1: Row counts across all tables
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'customer_rfm', COUNT(*) FROM customer_rfm;

-- Verification 2: RFM score distributions
SELECT 'R Score' AS metric, r_score AS score, COUNT(*) AS count FROM customer_rfm GROUP BY r_score
UNION ALL
SELECT 'F Score', f_score, COUNT(*) FROM customer_rfm GROUP BY f_score
UNION ALL
SELECT 'M Score', m_score, COUNT(*) FROM customer_rfm GROUP BY m_score
ORDER BY metric, score;

-- Verification 3: Total revenue cross-check
SELECT 
    'Total RFM Revenue' AS check_type,
    ROUND(SUM(monetary), 2) AS amount
FROM customer_rfm
UNION ALL
SELECT 'Sum of Segment Revenues', ROUND(SUM(total_revenue), 2)
FROM (
    SELECT SUM(monetary) AS total_revenue FROM customer_rfm GROUP BY segment
) AS seg;

-- ============================================
-- END OF FILE
-- ============================================