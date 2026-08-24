-- ============================================
-- ANALYSIS — Olist E-Commerce Sales Analysis
-- ============================================
-- Six queries answering the project's core business questions.
-- Each result was exported to CSV and visualized in olist_analysis.ipynb.

-- ============================================
-- 1. What's the monthly revenue trend, and where
--    are the growth/decline periods?
-- ============================================
WITH monthly_revenue AS (
  SELECT 
    DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
    SUM(oi.price)::numeric(12,2) AS revenue
  FROM "Orders" o
  JOIN "Order_items" oi ON o.order_id = oi.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY 1
)
SELECT 
  month,
  revenue,
  LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
  ROUND(
    ((revenue - LAG(revenue) OVER (ORDER BY month)) 
    / LAG(revenue) OVER (ORDER BY month) * 100)::numeric, 1
  ) AS pct_growth
FROM monthly_revenue
ORDER BY month;


-- ============================================
-- 2. Which product categories generate the most
--    revenue vs. the most orders?
-- ============================================
SELECT 
  p.product_category_name, 
  COUNT(DISTINCT oi.order_id) AS order_count,
  SUM(oi.price)::numeric(12,2) AS total_revenue,
  ROUND(AVG(oi.price)::numeric, 2) AS avg_item_price
FROM "Order_items" oi
JOIN "Products" p ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY total_revenue DESC 
LIMIT 10;


-- ============================================
-- 3. Who are the top 10% of customers by total spend?
-- ============================================
WITH customer_spend AS (
  SELECT 
    o.customer_id,
    SUM(oi.price)::numeric(12,2) AS total_spent,
    COUNT(o.order_id) AS num_orders
  FROM "Orders" o
  JOIN "Order_items" oi ON o.order_id = oi.order_id
  GROUP BY o.customer_id 
),
ranked AS (
  SELECT *, NTILE(10) OVER (ORDER BY total_spent DESC) AS spend_decile
  FROM customer_spend
)
SELECT * FROM ranked WHERE spend_decile = 1
ORDER BY total_spent DESC;


-- ============================================
-- 4. What percentage of customers are repeat
--    buyers vs. one-time purchasers?
-- ============================================
-- Note: joins through customer_unique_id, not customer_id —
-- customer_id is a per-order surrogate in Olist, so using it
-- here would undercount repeat customers.
SELECT 
  CASE 
    WHEN number_orders = 1 THEN 'One-time'
    ELSE 'Repeat'
  END AS customer_type,
  COUNT(*) AS customer_count,
  ROUND(
    100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 
    1
  ) AS pct_of_customers
FROM (
  SELECT 
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS number_orders
  FROM "Orders" o
  JOIN "Customers" c ON o.customer_id = c.customer_id
  GROUP BY c.customer_unique_id
) t
GROUP BY customer_type;


-- ============================================
-- 5. Is there a relationship between delivery
--    time and review score?
-- ============================================
SELECT 
  CASE
    WHEN o.order_delivered_customer_date::timestamp <= o.order_estimated_delivery_date THEN 'On time or early'
    ELSE 'Late'
  END AS delivery_status,
  ROUND(AVG(r.review_score)::numeric, 2) AS avg_review_score,
  COUNT(*) AS order_count
FROM "Orders" o 
JOIN "Order_Reviews" r ON o.order_id = r.order_id 
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;


-- ============================================
-- 6. What payment methods are most common, and
--    does payment type correlate with order value?
-- ============================================
SELECT 
  payment_type,
  COUNT(*) AS payment_count,
  ROUND(AVG(payment_value)::numeric, 2) AS avg_payment_value
FROM "Order_Payments"
GROUP BY payment_type
ORDER BY payment_count DESC;