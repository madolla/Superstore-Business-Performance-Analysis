-- ===========================================
-- SALES PERFORMANCE ANALYSIS
-- Author: Wallace Kiprop
-- Database: PostgreSQL - sales_db
-- Dataset: Sample Superstore
-- ===========================================

-- ===========================================
-- SECTION 0: EXECUTIVE KPIs

-- Why it matters:
-- Gives management a quick reference point before 
-- drilling into regional, product, or customer-level detail.
-- ===========================================
SELECT 
    ROUND(SUM(sales)::numeric, 2) AS total_revenue,
    ROUND(SUM(profit)::numeric, 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct,
    ROUND(SUM(sales) / NULLIF(COUNT(DISTINCT order_id), 0)::numeric, 2) AS avg_order_value,
    ROUND(SUM(profit) / NULLIF(COUNT(DISTINCT order_id), 0)::numeric, 2) AS avg_profit_per_order,
    COUNT(DISTINCT customer_id) AS number_of_customers,
    COUNT(DISTINCT order_id) AS number_of_orders,
    ROUND(AVG(discount)::numeric, 4) AS avg_discount
FROM orders;

-- ===========================================
-- SECTION 1: DATA OVERVIEW & VALIDATION

-- Why it matters:
-- Validating row counts, date range, and totals up front
-- prevents conclusions from incomplete or duplicated data.
-- ===========================================
SELECT 
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(DISTINCT customer_id) AS unique_customers,
    MIN(order_date) AS first_order,
    MAX(order_date) AS last_order,
    ROUND(SUM(sales)::numeric, 2) AS total_revenue,
    ROUND(SUM(profit)::numeric, 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS overall_profit_margin_pct
FROM orders;

-- ===========================================
-- SECTION 2: SALES & REGIONAL PERFORMANCE
-- ===========================================

-- Q1: Which regions generate the most revenue?

-- Why it matters:
-- Identifying top-performing regions helps management
-- understand where demand and sales activity are strongest.
SELECT 
    region,
    ROUND(SUM(sales)::numeric, 2) AS total_sales,
    ROUND(SUM(profit)::numeric, 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY region
ORDER BY total_sales DESC;

-- Q2: Which regions generate the least profit?

-- Why it matters:
-- Regional profitability helps management identify where the
-- business is performing well and where improvements are needed.
SELECT 
    region,
    ROUND(SUM(sales)::numeric, 2) AS total_sales,
    ROUND(SUM(profit)::numeric, 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY region
ORDER BY total_profit ASC;

-- Q3: Which states are losing the most money?
-- Why it matters:
-- Pinpointing the specific states driving losses allows
-- targeted investigation instead of a broad, unfocused review.
SELECT 
    state,
    ROUND(SUM(sales)::numeric, 2) AS total_sales,
    ROUND(SUM(profit)::numeric, 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY state
ORDER BY total_profit ASC
LIMIT 15;

-- ===========================================
-- SECTION 3:  PRODUCT PROFITABILITY ANALYSIS
-- ===========================================

-- Q4: Top 15 products by revenue

-- Why it matters:
-- Knowing which products drive top-line sales highlights

SELECT 
    product_id,
    product_name,
    category,
    sub_category,
    ROUND(SUM(sales)::numeric, 2) AS total_sales,
    ROUND(SUM(profit)::numeric, 2) AS total_profit
FROM orders
GROUP BY product_id, product_name, category, sub_category
ORDER BY total_sales DESC
LIMIT 15;

-- Q5: Top 15 loss-making products

-- Why it matters:
-- Isolating loss-making products supports decisions on repricing.
SELECT 
    product_id,
    product_name,
    category,
    sub_category,
    ROUND(SUM(sales)::numeric, 2) AS total_sales,
    ROUND(SUM(profit)::numeric, 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY product_id, product_name, category, sub_category
HAVING SUM(profit) < 0
ORDER BY total_profit ASC
LIMIT 15;

-- Q6: Profitability by Category

-- Why it matters:
-- Category-level margins reveal whether a category's poor
-- performance is broad-based or concentrated in specific
-- products, guiding where to focus attention.
SELECT 
    category,
    ROUND(SUM(sales)::numeric, 2) AS total_sales,
    ROUND(SUM(profit)::numeric, 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY category
ORDER BY total_profit DESC;

-- ===========================================
-- SECTION 4: CUSTOMER ANALYSIS
-- ===========================================

-- Q7: Top 10 customers by revenue

-- Why it matters:
-- Identifying top-revenue customers highlights key accounts
-- worth retaining and monitoring closely.
SELECT 
    customer_id,
    customer_name,
    segment,
    ROUND(SUM(sales)::numeric, 2) AS total_sales,
    ROUND(SUM(profit)::numeric, 2) AS total_profit
FROM orders
GROUP BY customer_id, customer_name, segment
ORDER BY total_sales DESC
LIMIT 10;

-- Q8: Top 10 loss-making customers

-- Why it matters:
-- Revenue alone can be misleading; identifying loss-making
-- customers ensures pricing and discount decisions are
-- protecting overall profitability, not just sales volume.
SELECT 
    customer_id,
    customer_name,
    segment,
    ROUND(SUM(sales)::numeric, 2) AS total_sales,
    ROUND(SUM(profit)::numeric, 2) AS total_profit
FROM orders
GROUP BY customer_id, customer_name, segment
HAVING SUM(profit) < 0
ORDER BY total_profit ASC
LIMIT 10;

-- ===========================================
-- SECTION 5: DISCOUNT ANALYSIS
-- ===========================================

-- Q9: Discount levels vs Performance (ordered by loss)

-- Why it matters:
-- Understanding how discounting affects margin supports setting sensible discount limits and approval thresholds.
SELECT 
    discount,
    COUNT(*) AS order_count,
    ROUND(SUM(sales)::numeric, 2) AS total_sales,
    ROUND(AVG(profit)::numeric, 2) AS avg_profit,
    ROUND(SUM(profit)::numeric, 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY discount
ORDER BY total_profit ASC;

-- Q10: Correlation between discount and profit
SELECT 
    ROUND(CORR(discount, profit)::numeric, 4) AS correlation_coefficient;

-- Trend view (ordered by discount level)
SELECT 
    discount,
    COUNT(*) AS order_count,
    ROUND(AVG(profit)::numeric, 2) AS avg_profit,
    ROUND(SUM(profit)::numeric, 2) AS total_profit
FROM orders
GROUP BY discount
ORDER BY discount ASC;