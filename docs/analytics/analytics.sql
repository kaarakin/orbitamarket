-- Топ покупателей
WITH buyer_ranking AS (
    SELECT
        user_id,
        COUNT(*) AS order_quantity,
        SUM(price) AS credits_spent
    FROM orders
    WHERE status = 'PAID'
    GROUP BY user_id
)
SELECT
    RANK() OVER (ORDER BY credits_spent DESC) AS position,
    user_id,
    order_quantity AS purchases_count,
    credits_spent AS total_geocredits
FROM buyer_ranking
ORDER BY credits_spent DESC
LIMIT 10;

-- Статистика по платежам
WITH payment_summary AS (
    SELECT
        status,
        COUNT(*) AS payments_count,
        SUM(amount) AS total_spent_geocredits
    FROM payment_inbox_events
    GROUP BY status
)
SELECT
    status,
    payments_count,
    total_spent_geocredits,
    ROUND(payments_count * 100.0 / SUM(payments_count) OVER (), 2) AS percentage
FROM payment_summary
ORDER BY payments_count DESC;

-- Аналитика по продуктам
WITH product_metrics AS (
    SELECT
        product_type,
        COUNT(*) AS orders_total,
        COUNT(DISTINCT user_id) AS customers_total,
        SUM(price) AS revenue_geocredits,
        AVG(price) AS average_price,
        MIN(price) AS cheapest_price,
        MAX(price) AS most_expensive_price
    FROM orders
    WHERE status = 'PAID'
    GROUP BY product_type
)
SELECT
    ROW_NUMBER() OVER (ORDER BY revenue_geocredits DESC) AS ranking,
    product_type AS category,
    orders_total,
    customers_total AS unique_buyers,
    revenue_geocredits AS total_revenue,
    ROUND(average_price, 2) AS avg_price_rounded,
    cheapest_price AS min_price,
    most_expensive_price AS max_price
FROM product_metrics
ORDER BY revenue_geocredits DESC;