
SELECT
    ROUND(
        SUM(oi.price)::numeric,
        2
    ) AS total_product_revenue
FROM olist.order_items AS oi
INNER JOIN olist.orders AS o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';







SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)
        AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2)
        AS product_revenue
FROM olist.orders AS o
INNER JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY sales_month;




WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)
            AS sales_month,
        SUM(oi.price) AS revenue
    FROM olist.orders AS o
    INNER JOIN olist.order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
),
revenue_comparison AS (
    SELECT
        sales_month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    sales_month,
    ROUND(revenue::numeric, 2) AS revenue,
    ROUND(previous_month_revenue::numeric, 2)
        AS previous_month_revenue,
    ROUND(
        100.0 * (revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_growth_percentage
FROM revenue_comparison
ORDER BY sales_month;






SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(oi.price)::numeric, 2
    ) AS total_revenue,

    ROUND(
        SUM(oi.price)::numeric
        / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value

FROM olist.orders AS o

INNER JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered';




SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    ROUND(
        SUM(oi.price)::numeric, 2
    ) AS total_revenue

FROM olist.order_items AS oi

INNER JOIN olist.orders AS o
    ON oi.order_id = o.order_id

INNER JOIN olist.products AS p
    ON oi.product_id = p.product_id

LEFT JOIN olist.category_translation AS ct
    ON p.product_category_name =
       ct.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY 1

ORDER BY total_revenue DESC

LIMIT 10;




SELECT
    oi.product_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.price) AS total_revenue,
    ROUND(AVG(oi.price)::numeric, 2) AS avg_selling_price
FROM olist.order_items AS oi
JOIN olist.orders AS o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.product_id
ORDER BY total_revenue DESC
LIMIT 10;



SELECT
    oi.seller_id,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM olist.order_items AS oi
JOIN olist.orders AS o
    ON oi.order_id = o.order_id
JOIN olist.sellers AS s
    ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id, s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;


SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM olist.orders AS o
JOIN olist.customers AS c
    ON o.customer_id = c.customer_id
JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC;



SELECT
    p.payment_type,
    COUNT(DISTINCT p.order_id) AS total_orders,
    ROUND(SUM(p.payment_value)::numeric, 2)
        AS total_payment_value
FROM olist.order_payments AS p
JOIN olist.orders AS o
    ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_payment_value DESC;





WITH order_totals AS (
    SELECT
        o.order_id,
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        ) AS sales_month,
        SUM(oi.price) AS order_value
    FROM olist.orders AS o
    JOIN olist.order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id, sales_month
)
SELECT
    sales_month,
    COUNT(*) AS total_orders,
    ROUND(AVG(order_value)::numeric, 2)
        AS average_order_value
FROM order_totals
GROUP BY sales_month
ORDER BY sales_month;




WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM olist.customers AS c
    JOIN olist.orders AS o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN order_count = 1
            THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS total_customers
FROM customer_orders
GROUP BY customer_type;





WITH customer_frequency AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS purchases
    FROM olist.customers AS c
    JOIN olist.orders AS o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    purchases,
    COUNT(*) AS number_of_customers
FROM customer_frequency
GROUP BY purchases
ORDER BY purchases;



WITH customer_metrics AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp)::date
            AS last_purchase_date,
        COUNT(DISTINCT o.order_id)
            AS frequency,
        SUM(oi.price) AS monetary
    FROM olist.customers AS c
    JOIN olist.orders AS o
        ON c.customer_id = o.customer_id
    JOIN olist.order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
rfm AS (
    SELECT
        customer_unique_id,
        (
            MAX(last_purchase_date) OVER ()
            - last_purchase_date
        ) AS recency,
        frequency,
        monetary
    FROM customer_metrics
),
rfm_scores AS (
    SELECT
        *,
        NTILE(5) OVER (
            ORDER BY recency DESC
        ) AS r_score,
        NTILE(5) OVER (
            ORDER BY frequency ASC
        ) AS f_score,
        NTILE(5) OVER (
            ORDER BY monetary ASC
        ) AS m_score
    FROM rfm
)
SELECT
    customer_unique_id,
    recency,
    frequency,
    ROUND(monetary::numeric, 2) AS monetary,
    r_score,
    f_score,
    m_score,
    CASE
        WHEN r_score >= 4
         AND f_score >= 4
         AND m_score >= 4
            THEN 'Champions'
        WHEN r_score >= 4
            THEN 'Recent Customers'
        WHEN r_score <= 2
         AND f_score >= 4
            THEN 'At Risk'
        ELSE 'Other Customers'
    END AS customer_segment
FROM rfm_scores;




WITH purchases AS (
    SELECT DISTINCT
        c.customer_unique_id,
        o.order_id,
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::date AS purchase_month
    FROM olist.orders AS o
    JOIN olist.customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),
cohorts AS (
    SELECT
        customer_unique_id,
        MIN(purchase_month) AS cohort_month
    FROM purchases
    GROUP BY customer_unique_id
),
cohort_activity AS (
    SELECT
        c.cohort_month,
        (
            EXTRACT(YEAR FROM p.purchase_month)::int
            - EXTRACT(YEAR FROM c.cohort_month)::int
        ) * 12
        + (
            EXTRACT(MONTH FROM p.purchase_month)::int
            - EXTRACT(MONTH FROM c.cohort_month)::int
        ) AS month_number,
        COUNT(DISTINCT p.customer_unique_id)
            AS active_customers
    FROM purchases AS p
    JOIN cohorts AS c
        ON p.customer_unique_id =
           c.customer_unique_id
    GROUP BY c.cohort_month, month_number
)
SELECT
    cohort_month,
    month_number,
    active_customers,
    ROUND(
        100.0 * active_customers
        / NULLIF(
            MAX(
                CASE WHEN month_number = 0
                    THEN active_customers
                END
            ) OVER (PARTITION BY cohort_month),
            0
        ),
        2
    ) AS retention_percentage
FROM cohort_activity
ORDER BY cohort_month, month_number;




WITH customer_spend AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS total_spend
    FROM olist.customers AS c
    JOIN olist.orders AS o
        ON c.customer_id = o.customer_id
    JOIN olist.order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    ROUND(AVG(total_spend)::numeric, 2)
        AS avg_observed_customer_value,
    ROUND(MAX(total_spend)::numeric, 2)
        AS highest_customer_spend
FROM customer_spend;




WITH seller_orders AS (
    SELECT DISTINCT
        oi.seller_id,
        o.order_id,
        o.order_delivered_customer_date::date
            AS delivered_date,
        o.order_estimated_delivery_date::date
            AS estimated_date
    FROM olist.order_items AS oi
    JOIN olist.orders AS o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)
SELECT
    seller_id,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE delivered_date > estimated_date
    ) AS late_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE delivered_date > estimated_date
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS late_delivery_percentage
FROM seller_orders
GROUP BY seller_id
HAVING COUNT(*) >= 20
ORDER BY late_delivery_percentage DESC;




WITH seller_revenue AS (
    SELECT
        oi.seller_id,
        SUM(oi.price) AS revenue
    FROM olist.order_items AS oi
    JOIN olist.orders AS o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
),
ranked_sellers AS (
    SELECT
        seller_id,
        revenue,
        ROW_NUMBER() OVER (
            ORDER BY revenue DESC, seller_id
        ) AS seller_rank,
        SUM(revenue) OVER () AS overall_revenue
    FROM seller_revenue
)
SELECT
    seller_id,
    seller_rank,
    ROUND(revenue::numeric, 2) AS revenue,
    ROUND(
        100.0 * revenue
        / NULLIF(overall_revenue, 0),
        2
    ) AS revenue_share_percentage
FROM ranked_sellers
ORDER BY seller_rank
LIMIT 20;





WITH order_review_scores AS (
    SELECT
        order_id,
        AVG(review_score) AS order_avg_score
    FROM olist.order_reviews
    GROUP BY order_id
)
SELECT
    COUNT(*) AS reviewed_delivered_orders,
    ROUND(
        AVG(r.order_avg_score)::numeric,
        2
    ) AS average_review_score,
    COUNT(*) FILTER (
        WHERE r.order_avg_score >= 4
    ) AS positive_review_orders
FROM order_review_scores AS r
JOIN olist.orders AS o
    ON r.order_id = o.order_id
WHERE o.order_status = 'delivered';




CREATE OR REPLACE VIEW olist.vw_order_revenue AS
SELECT
    o.order_id,
    o.customer_id,
    o.order_purchase_timestamp,
    o.order_status,
    ROUND(
        SUM(oi.price)::numeric, 2
    ) AS product_revenue,
    ROUND(
        SUM(oi.freight_value)::numeric, 2
    ) AS freight_value
FROM olist.orders AS o
JOIN olist.order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    o.order_id,
    o.customer_id,
    o.order_purchase_timestamp,
    o.order_status;



CREATE OR REPLACE VIEW olist.vw_customer_metrics AS
SELECT
    c.customer_unique_id,
    COUNT(*) AS total_orders,
    ROUND(
        SUM(v.product_revenue)::numeric, 2
    ) AS total_spend,
    MAX(v.order_purchase_timestamp)
        AS last_purchase_date
FROM olist.vw_order_revenue AS v
JOIN olist.customers AS c
    ON v.customer_id = c.customer_id
GROUP BY c.customer_unique_id;




SELECT *
FROM olist.vw_order_revenue
LIMIT 10;

SELECT *
FROM olist.vw_customer_metrics
LIMIT 10;





-- Check that the order revenue view has unique orders
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders
FROM olist.vw_order_revenue;

-- Compare revenue from the original source
-- against the new order-level view
SELECT
    ROUND(SUM(product_revenue)::numeric, 2)
        AS view_revenue
FROM olist.vw_order_revenue;

-- Check customer view for duplicate customer IDs
SELECT
    customer_unique_id,
    COUNT(*) AS occurrences
FROM olist.vw_customer_metrics
GROUP BY customer_unique_id
HAVING COUNT(*) > 1;

