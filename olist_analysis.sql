-- Note: Raw source tables were preserved. Data quality issues identified during validation were considered in the analysis.

-- Check for duplicates and repeats
SELECT order_id, COUNT(*) AS occurrences
FROM olist_orders_dataset
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

-- Relationship Validation
SELECT COUNT(*) AS orders_without_matching_customer
FROM olist_orders_dataset AS o
LEFT JOIN olist_customers_dataset AS c
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Baseline Sales Performance 
SELECT COUNT(DISTINCT o.order_id) AS total_delivered_orders,
       COUNT(oi.order_item_id) AS total_items_sold,
       ROUND(SUM(oi.price), 2) AS total_product_revenue,
       ROUND(SUM(oi.freight_value), 2) AS total_freight_value,
       ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2
            ) AS average_order_value
FROM olist_orders_dataset AS o
INNER JOIN olist_order_items_dataset AS oi
ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

-- Monthly Sales Performance 
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m'
                  ) AS sales_month,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.price), 2) AS monthly_revenue,
	     ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2
            ) AS average_order_value
FROM olist_orders_dataset AS o
INNER JOIN olist_order_items_dataset AS oi
ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;

-- Revenue by Product Category 
SELECT COALESCE(NULLIF(t.product_category_name_english, ''),
                NULLIF(p.product_category_name, ''),
                'Unknown / Missing') AS product_category,
       COUNT(oi.order_item_id) AS items_sold,
       COUNT(DISTINCT oi.order_id) AS total_orders,
       ROUND(SUM(oi.price), 2) AS total_revenue
FROM olist_order_items_dataset AS oi
INNER JOIN olist_orders_dataset AS o
ON oi.order_id = o.order_id
LEFT JOIN olist_products_dataset AS p
ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation AS t
ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY COALESCE(NULLIF(t.product_category_name_english, ''),
                  NULLIF(p.product_category_name, ''),
                  'Unknown / Missing')
ORDER BY total_revenue DESC;

-- One-Time Customers vs. Repeat Customers 
SELECT CASE WHEN customer_order_count = 1 THEN 'One-time Customer'
	     ELSE 'Repeat Customer' END AS customer_type,
       COUNT(*) AS total_customers,
       ROUND(COUNT(*) * 100.0 /SUM(COUNT(*)) OVER (),2
            ) AS customer_percentage
FROM (SELECT c.customer_unique_id,
	           COUNT(DISTINCT o.order_id) AS customer_order_count
	    FROM olist_customers_dataset AS c
      INNER JOIN olist_orders_dataset AS o
	    ON c.customer_id = o.customer_id
      GROUP BY c.customer_unique_id
     ) AS customer_summary
GROUP BY CASE WHEN customer_order_count = 1 THEN 'One-time Customer'
         ELSE 'Repeat Customer' END
ORDER BY total_customers DESC;

-- Average Delivery Time 
SELECT ROUND(AVG(TIMESTAMPDIFF(DAY,
			 order_purchase_timestamp,
			 order_delivered_customer_date)),2
			 ) AS average_delivery_days,
       MIN(TIMESTAMPDIFF(DAY,
		   order_purchase_timestamp,
		   order_delivered_customer_date)
       ) AS minimum_delivery_days,
       MAX(TIMESTAMPDIFF(DAY,
		   order_purchase_timestamp,
		   order_delivered_customer_date)
       ) AS maximum_delivery_days
FROM olist_orders_dataset
WHERE order_status = 'delivered'
AND DATE_FORMAT(order_delivered_customer_date,
   '%Y-%m-%d %H:%i:%s') <> '0000-00-00 00:00:00';

-- On-Time vs. Delayed Deliveries 
SELECT CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date
            THEN 'On Time' ELSE 'Delayed' END AS delivery_status,
       COUNT(*) AS total_orders,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
	          ) AS percentage
FROM olist_orders_dataset
WHERE order_status = 'delivered'
AND DATE_FORMAT(order_delivered_customer_date,
    '%Y-%m-%d %H:%i:%s') <> '0000-00-00 00:00:00'
AND DATE_FORMAT(order_estimated_delivery_date,
    '%Y-%m-%d %H:%i:%s') <> '0000-00-00 00:00:00'
GROUP BY delivery_status;

-- Delivery Performance by Month 
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m'
		   ) AS purchase_month,
       COUNT(*) AS total_delivered_orders,
       SUM(CASE WHEN order_delivered_customer_date
			            <= order_estimated_delivery_date
				   THEN 1 ELSE 0 END) AS on_time_orders,
       SUM(CASE WHEN order_delivered_customer_date
				           > order_estimated_delivery_date
				   THEN 1 ELSE 0 END) AS delayed_orders,
       ROUND(SUM(CASE WHEN order_delivered_customer_date
                        <= order_estimated_delivery_date
                      THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
		        ) AS on_time_delivery_percentage
FROM olist_orders_dataset
WHERE order_status = 'delivered'
AND DATE_FORMAT(order_delivered_customer_date,
    '%Y-%m-%d %H:%i:%s') <> '0000-00-00 00:00:00'
AND DATE_FORMAT(order_estimated_delivery_date,
    '%Y-%m-%d %H:%i:%s') <> '0000-00-00 00:00:00'
GROUP BY DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
ORDER BY purchase_month;

-- Delivery Time by Customer State 
SELECT c.customer_state,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(AVG(TIMESTAMPDIFF(DAY,
			           o.order_purchase_timestamp,
		             o.order_delivered_customer_date)), 2
            ) AS average_delivery_days
FROM olist_orders_dataset AS o
INNER JOIN olist_customers_dataset AS c
ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
AND DATE_FORMAT(o.order_delivered_customer_date,
    '%Y-%m-%d %H:%i:%s') <> '0000-00-00 00:00:00'
GROUP BY c.customer_state
HAVING COUNT(DISTINCT o.order_id) >= 100
ORDER BY average_delivery_days DESC;

-- Overall Review Score Distribution 
SELECT review_score, COUNT(*) AS total_reviews,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
	          ) AS percentage
FROM olist_order_reviews_dataset
GROUP BY review_score
ORDER BY review_score;

-- Average Review Score by Product Category 
SELECT COALESCE(pct.product_category_name_english, 'Unknown / Missing'
               ) AS product_category,
       COUNT(*) AS total_reviews,
       ROUND(AVG(r.review_score), 2) AS average_review_score
FROM olist_order_reviews_dataset AS r
INNER JOIN olist_orders_dataset AS o
ON r.order_id = o.order_id
INNER JOIN olist_order_items_dataset AS oi
ON o.order_id = oi.order_id
INNER JOIN olist_products_dataset AS p
ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation AS pct
ON p.product_category_name = pct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY product_category
HAVING COUNT(*) >= 100
ORDER BY average_review_score ASC;

-- Customer Satisfaction by Delivery Status 
SELECT CASE WHEN o.order_delivered_customer_date
              <= o.order_estimated_delivery_date
			      THEN 'On Time' ELSE 'Delayed'
			      END AS delivery_performance,
       COUNT(*) AS total_reviews,
       ROUND(AVG(r.review_score), 2
            ) AS average_review_score
FROM olist_order_reviews_dataset AS r
INNER JOIN olist_orders_dataset AS o
ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
AND DATE_FORMAT(o.order_delivered_customer_date,
    '%Y-%m-%d %H:%i:%s') <> '0000-00-00 00:00:00'
AND DATE_FORMAT(o.order_estimated_delivery_date,
    '%Y-%m-%d %H:%i:%s') <> '0000-00-00 00:00:00'
GROUP BY delivery_performance
ORDER BY average_review_score DESC;

-- Review Score Distribution by Delivery Performance 
SELECT CASE WHEN o.order_delivered_customer_date
              <= o.order_estimated_delivery_date
            THEN 'On Time' ELSE 'Delayed'
			      END AS delivery_performance,
	     r.review_score,
       COUNT(*) AS total_reviews,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (
		         PARTITION BY CASE WHEN o.order_delivered_customer_date
                                 <= o.order_estimated_delivery_date
                               THEN 'On Time' ELSE 'Delayed' END), 2
						) AS percentage
FROM olist_order_reviews_dataset AS r
INNER JOIN olist_orders_dataset AS o
ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
AND DATE_FORMAT(o.order_delivered_customer_date,
    '%Y-%m-%d %H:%i:%s') <> '0000-00-00 00:00:00'
AND DATE_FORMAT(o.order_estimated_delivery_date,
    '%Y-%m-%d %H:%i:%s') <> '0000-00-00 00:00:00'
GROUP BY delivery_performance, r.review_score
ORDER BY delivery_performance, r.review_score;
