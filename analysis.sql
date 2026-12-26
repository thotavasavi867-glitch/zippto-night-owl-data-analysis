
-- ZIPPTO NIGHT OWL PROJECT
-- SQL Analysis: 12 Business Questions

-- Q1. Total cleaned delivered orders
SELECT COUNT(*) AS delivered_orders
FROM delivered;


-- Q2. Net GMV by city since launch (delivered GMV - refunds)
WITH city_gmv AS (
    SELECT city, SUM(gmv) AS delivered_gmv
    FROM delivered_since_launch
    GROUP BY city
),
city_refunds AS (
    SELECT city_original AS city, SUM(refunded_gmv) AS refund_gmv
    FROM refunds_since_launch
    GROUP BY city_original
)
SELECT
    g.city,
    ROUND(g.delivered_gmv - COALESCE(r.refund_gmv, 0), 2) AS net_gmv
FROM city_gmv g
LEFT JOIN city_refunds r ON g.city = r.city
ORDER BY net_gmv DESC;


-- Q3. Night order share since launch
SELECT
    COUNT(*) FILTER (WHERE hour_band = 'Night') AS night_orders,
    COUNT(*) AS total_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE hour_band = 'Night')
        / COUNT(*), 2
    ) AS night_share_pct
FROM delivered_since_launch;


-- Q4. AOV: night vs day
SELECT
    hour_band,
    COUNT(*) AS orders,
    ROUND(AVG(gmv), 2) AS aov
FROM delivered_since_launch
GROUP BY hour_band;


-- Q5. On-time delivery percentage: night vs day
SELECT
    hour_band,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE delivered_minutes <= promised_minutes
        ) / COUNT(*), 2
    ) AS on_time_pct
FROM delivered_since_launch
GROUP BY hour_band;


-- Q6. Contribution margin per order: night vs day
SELECT
    hour_band,
    COUNT(*) AS orders,
    ROUND(
        (
            SUM(cm_before_store_cost)
            - CASE WHEN hour_band = 'Night' THEN 2097600 ELSE 0 END
        ) / COUNT(*), 2
    ) AS contribution_margin_per_order
FROM delivered_since_launch
GROUP BY hour_band;


-- Q7. City with lowest night contribution margin per order
SELECT
    city,
    COUNT(*) AS night_orders,
    ROUND(
        (SUM(cm_before_store_cost) - 524400) / COUNT(*), 2
    ) AS night_cm_per_order
FROM delivered_since_launch
WHERE hour_band = 'Night'
GROUP BY city
ORDER BY night_cm_per_order ASC;


-- Q8. Night repeat customer rate
WITH customer_night_orders AS (
    SELECT customer_id, COUNT(*) AS order_count
    FROM delivered_since_launch
    WHERE hour_band = 'Night'
    GROUP BY customer_id
)
SELECT
    COUNT(*) AS night_customers,
    COUNT(*) FILTER (WHERE order_count >= 2) AS repeat_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_count >= 2)
        / COUNT(*), 2
    ) AS repeat_rate_pct
FROM customer_night_orders;


-- Q9. Refund GMV as percentage of delivered GMV: night vs day
WITH delivered_gmv AS (
    SELECT hour_band, SUM(gmv) AS total_gmv
    FROM delivered_since_launch
    GROUP BY hour_band
),
refund_gmv AS (
    SELECT hour_band, SUM(refunded_gmv) AS refunded_gmv
    FROM refunds_since_launch
    GROUP BY hour_band
)
SELECT
    d.hour_band,
    ROUND(
        100.0 * COALESCE(r.refunded_gmv, 0) / d.total_gmv, 2
    ) AS refund_rate_pct
FROM delivered_gmv d
LEFT JOIN refund_gmv r ON d.hour_band = r.hour_band;


-- Q10. Number of duplicate order rows removed
SELECT COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_rows_removed
FROM orders_raw;


-- Q11. Number of raw timestamps stamped in UTC
SELECT COUNT(*) AS utc_timestamp_rows
FROM orders_raw
WHERE created_at LIKE '%Z';



-- Q12. Night orders per assigned user by experiment group
WITH group_orders AS (
    SELECT
        e.experiment_group,
        COUNT(DISTINCT e.customer_id) AS assigned_users,
        COUNT(d.order_id) AS night_orders
    FROM experiment e
    LEFT JOIN delivered_since_launch d
        ON e.customer_id = d.customer_id
        AND d.hour_band = 'Night'
    GROUP BY e.experiment_group
),
group_rates AS (
    SELECT *,
        1.0 * night_orders / assigned_users AS orders_per_user
    FROM group_orders
)
SELECT
    experiment_group,
    assigned_users,
    night_orders,
    ROUND(orders_per_user, 4) AS orders_per_user,
    ROUND(
        100.0 * (
            orders_per_user /
            MAX(CASE WHEN experiment_group = 'control'
                THEN orders_per_user END) OVER () - 1
        ), 2
    ) AS lift_vs_control_pct
FROM group_rates
ORDER BY experiment_group;
