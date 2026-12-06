-- ============================================================
-- OLIST BRAZILIAN E-COMMERCE DATA ANALYSIS
-- Database: olist_2016_to_2018
-- SQL Environment: MySQL 8.0
--
-- Project focus:
-- Sales, products, customers, sellers, delivery performance,
-- and customer satisfaction.
--
-- Note: Raw source tables were preserved. Data quality issues
-- identified during validation were considered in the analysis.
-- ============================================================


-- ============================================================
-- 1. DATA VALIDATION
-- ============================================================

-- 1.1 Total number of records in the main tables

SELECT
    (SELECT COUNT(*) FROM olist_orders_dataset) AS total_orders,
    (SELECT COUNT(*) FROM olist_customers_dataset) AS total_customers,
    (SELECT COUNT(*) FROM olist_order_items_dataset) AS total_order_items,
    (SELECT COUNT(*) FROM olist_products_dataset) AS total_products,
    (SELECT COUNT(*) FROM olist_sellers_dataset) AS total_sellers;


-- 1.2 Check for duplicate order IDs

SELECT
    order_id,
    COUNT(*) AS record_count
FROM olist_orders_dataset
GROUP BY order_id
HAVING COUNT(*) > 1;


-- 1.3 Check orders without matching customer records

SELECT COUNT(*) AS unmatched_orders
FROM olist_orders_dataset o
LEFT JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- ============================================================
-- 2. SALES PERFORMANCE
-- ============================================================

-- 2.1 Overall sales KPIs for delivered orders
-- Revenue represents product prices; freight is reported separately.

SELECT
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    COUNT(oi.order_item_id) AS items_sold,
    ROUND(SUM(oi.price), 2) AS total_product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


-- 2.2 Monthly product revenue trend

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;


-- ============================================================
-- 3. PRODUCT PERFORMANCE
-- ============================================================

-- 3.1 Top 10 product categories by delivered revenue

SELECT
    COALESCE(
        t.product_category_name_english,
        'Unknown / Missing'
    ) AS product_category,
    COUNT(oi.order_item_id) AS items_sold,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY product_category
ORDER BY total_revenue DESC
LIMIT 10;


-- 3.2 Average product price and sales volume by category

SELECT
    COALESCE(
        t.product_category_name_english,
        'Unknown / Missing'
    ) AS product_category,
    COUNT(oi.order_item_id) AS items_sold,
    ROUND(AVG(oi.price), 2) AS average_item_price,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY product_category
ORDER BY total_revenue DESC;


-- ============================================================
-- 4. CUSTOMER BEHAVIOR
-- ============================================================

-- 4.1 One-time versus repeat customers
-- Based on observed orders in the available dataset.

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM olist_customers_dataset c
    JOIN olist_orders_dataset o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN order_count = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS customer_percentage
FROM customer_orders
GROUP BY customer_type;


-- 4.2 Monthly new and returning delivered customers
-- "New" means first observed delivered purchase in this dataset.

WITH delivered_customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp, o.order_id
        ) AS purchase_number
    FROM olist_orders_dataset o
    JOIN olist_customers_dataset c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT CASE
        WHEN purchase_number = 1 THEN customer_unique_id
    END) AS new_customers,
    COUNT(DISTINCT CASE
        WHEN purchase_number > 1 THEN customer_unique_id
    END) AS returning_customers
FROM delivered_customer_orders
GROUP BY sales_month
ORDER BY sales_month;


-- ============================================================
-- 5. SELLER PERFORMANCE
-- ============================================================

-- 5.1 Top 10 sellers by delivered product revenue

SELECT
    oi.seller_id,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    COUNT(oi.order_item_id) AS items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id
ORDER BY total_revenue DESC
LIMIT 10;


-- ============================================================
-- 6. DELIVERY AND LOGISTICS PERFORMANCE
-- ============================================================

-- 6.1 Average delivery time for delivered orders
-- Excludes missing and zero delivery timestamps.
-- TIMESTAMPDIFF measures completed 24-hour periods.

SELECT
    COUNT(*) AS eligible_delivered_orders,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                DAY,
                order_purchase_timestamp,
                order_delivered_customer_date
            )
        ), 2
    ) AS average_delivery_days,
    MIN(
        TIMESTAMPDIFF(
            DAY,
            order_purchase_timestamp,
            order_delivered_customer_date
        )
    ) AS minimum_delivery_days,
    MAX(
        TIMESTAMPDIFF(
            DAY,
            order_purchase_timestamp,
            order_delivered_customer_date
        )
    ) AS maximum_delivery_days
FROM olist_orders_dataset
WHERE order_status = 'delivered'
  AND DATE_FORMAT(
        order_delivered_customer_date,
        '%Y-%m-%d %H:%i:%s'
      ) <> '0000-00-00 00:00:00'
  AND order_delivered_customer_date >= order_purchase_timestamp;


-- 6.2 On-time versus delayed deliveries

SELECT
    CASE
        WHEN order_delivered_customer_date
             <= order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Delayed'
    END AS delivery_status,
    COUNT(*) AS order_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS percentage
FROM olist_orders_dataset
WHERE order_status = 'delivered'
  AND DATE_FORMAT(
        order_delivered_customer_date,
        '%Y-%m-%d %H:%i:%s'
      ) <> '0000-00-00 00:00:00'
  AND order_delivered_customer_date >= order_purchase_timestamp
GROUP BY delivery_status;


-- 6.3 Average delivery time by customer state

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                DAY,
                o.order_purchase_timestamp,
                o.order_delivered_customer_date
            )
        ), 2
    ) AS average_delivery_days
FROM olist_orders_dataset o
JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND DATE_FORMAT(
        o.order_delivered_customer_date,
        '%Y-%m-%d %H:%i:%s'
      ) <> '0000-00-00 00:00:00'
  AND o.order_delivered_customer_date >= o.order_purchase_timestamp
GROUP BY c.customer_state
HAVING COUNT(DISTINCT o.order_id) >= 100
ORDER BY average_delivery_days DESC;


-- ============================================================
-- 7. CUSTOMER SATISFACTION
-- ============================================================

-- 7.1 Overall review score distribution

SELECT
    review_score,
    COUNT(*) AS review_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS review_percentage
FROM olist_order_reviews_dataset
GROUP BY review_score
ORDER BY review_score;


-- 7.2 Review scores by delivery performance
-- Association does not establish causation.

SELECT
    CASE
        WHEN o.order_delivered_customer_date
             <= o.order_estimated_delivery_date
        THEN 'On Time'
        ELSE 'Delayed'
    END AS delivery_status,
    COUNT(*) AS review_count,
    ROUND(AVG(r.review_score), 2) AS average_review_score,
    ROUND(
        SUM(CASE WHEN r.review_score >= 4 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS positive_review_percentage
FROM olist_order_reviews_dataset r
JOIN olist_orders_dataset o
    ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND DATE_FORMAT(
        o.order_delivered_customer_date,
        '%Y-%m-%d %H:%i:%s'
      ) <> '0000-00-00 00:00:00'
  AND o.order_delivered_customer_date >= o.order_purchase_timestamp
GROUP BY delivery_status
ORDER BY delivery_status;


-- ============================================================
-- END OF ANALYSIS
-- ============================================================
