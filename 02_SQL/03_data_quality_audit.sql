
SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_id,
    COUNT(*) FILTER (
        WHERE order_status IS NULL
    ) AS missing_order_status,
    COUNT(*) FILTER (
        WHERE order_purchase_timestamp IS NULL
    ) AS missing_purchase_date,
    COUNT(*) FILTER (
        WHERE order_approved_at IS NULL
    ) AS missing_approval_date,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
    ) AS missing_delivery_date,
    COUNT(*) FILTER (
        WHERE order_estimated_delivery_date IS NULL
    ) AS missing_estimated_date
FROM olist.orders;




SELECT
    order_status,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
    ) AS missing_delivery_dates
FROM olist.orders
GROUP BY order_status
ORDER BY missing_delivery_dates DESC;




SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM olist.orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;




SELECT
    'customers' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_ids
FROM olist.customers

UNION ALL

SELECT
    'products',
    COUNT(*),
    COUNT(DISTINCT product_id)
FROM olist.products

UNION ALL

SELECT
    'sellers',
    COUNT(*),
    COUNT(DISTINCT seller_id)
FROM olist.sellers

UNION ALL

SELECT
    'orders',
    COUNT(*),
    COUNT(DISTINCT order_id)
FROM olist.orders;



SELECT
    order_id,
    order_item_id,
    COUNT(*) AS duplicate_count
FROM olist.order_items
GROUP BY
    order_id,
    order_item_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;



SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS duplicate_count
FROM olist.order_payments
GROUP BY
    order_id,
    payment_sequential
HAVING COUNT(*) > 1;




SELECT
    review_id,
    COUNT(*) AS occurrence_count
FROM olist.order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC;




SELECT
    review_id,
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS unique_orders
FROM olist.order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY total_records DESC;



SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp,
    COUNT(*) AS duplicate_count
FROM olist.order_reviews
GROUP BY
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;




SELECT
    COUNT(*) AS orphan_orders
FROM olist.orders AS o
LEFT JOIN olist.customers AS c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;




SELECT
    COUNT(*) AS orphan_products
FROM olist.order_items AS oi
LEFT JOIN olist.products AS p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;





SELECT
    COUNT(*) AS orphan_sellers
FROM olist.order_items AS oi
LEFT JOIN olist.sellers AS s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;




SELECT
    COUNT(*) AS invalid_delivery_dates
FROM olist.orders
WHERE order_delivered_customer_date
      < order_purchase_timestamp;




	  
SELECT
    COUNT(*) AS invalid_approval_dates
FROM olist.orders
WHERE order_approved_at < order_purchase_timestamp;





SELECT
    COUNT(*) AS late_deliveries
FROM olist.orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
  AND order_delivered_customer_date::date
      > order_estimated_delivery_date::date;






	  
SELECT
    COUNT(*) AS total_delivered_orders,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date::date
              > order_estimated_delivery_date::date
    ) AS late_deliveries,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_delivered_customer_date::date
                  > order_estimated_delivery_date::date
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS late_delivery_percentage

FROM olist.orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;






SELECT
    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    order_delivered_customer_date
                    - order_purchase_timestamp
                )
            ) / 86400
        )::numeric,
        2
    ) AS avg_delivery_days
FROM olist.orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp IS NOT NULL;





WITH delivery_data AS (
    SELECT
        order_id,
        EXTRACT(
            EPOCH FROM (
                order_delivered_customer_date
                - order_purchase_timestamp
            )
        ) / 86400 AS delivery_days
    FROM olist.orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT
    CASE
        WHEN delivery_days <= 5 THEN '0-5 days'
        WHEN delivery_days <= 10 THEN '6-10 days'
        WHEN delivery_days <= 15 THEN '11-15 days'
        ELSE 'More than 15 days'
    END AS delivery_category,
    COUNT(*) AS total_orders
FROM delivery_data
GROUP BY delivery_category
ORDER BY MIN(delivery_days);





SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        100.0 * COUNT(*) /
        NULLIF(
            (SELECT COUNT(*) FROM olist.orders),
            0
        ),
        2
    ) AS percentage
FROM olist.orders
GROUP BY order_status
ORDER BY total_orders DESC;

