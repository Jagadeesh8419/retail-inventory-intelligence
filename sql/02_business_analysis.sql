USE retail_inventory;

-- Query 1: Overall sales performance

SELECT
    COUNT(*) AS total_transactions,
    SUM(s.units) AS total_units_sold,

    ROUND(SUM(s.units * p.product_price), 2)
        AS total_revenue,

    ROUND(SUM(s.units * p.product_cost), 2)
        AS total_cost,

    ROUND(SUM(s.units *
        (p.product_price - p.product_cost)), 2)
        AS gross_profit,

    ROUND(
        SUM(s.units * (p.product_price - p.product_cost))
        / NULLIF(SUM(s.units * p.product_price), 0)
        * 100, 2
    ) AS profit_margin_pct

FROM sales s
INNER JOIN products p
    ON s.product_id = p.product_id;


    -- Query 2: Product ranking

WITH product_sales AS (
    SELECT
        p.product_id,
        p.product_name,
        p.product_category,
        SUM(s.units) AS units_sold,
        SUM(s.units * p.product_price) AS revenue,
        SUM(s.units *
            (p.product_price - p.product_cost))
            AS gross_profit
    FROM sales s
    INNER JOIN products p
        ON s.product_id = p.product_id
    GROUP BY
        p.product_id,
        p.product_name,
        p.product_category
)

SELECT
    DENSE_RANK() OVER (ORDER BY revenue DESC)
        AS revenue_rank,

    product_name,
    product_category,
    units_sold,
    ROUND(revenue, 2) AS revenue,
    ROUND(gross_profit, 2) AS gross_profit,

    ROUND(
        revenue / NULLIF(SUM(revenue) OVER (), 0)
        * 100, 2
    ) AS revenue_share_pct

FROM product_sales
ORDER BY revenue DESC;


-- Query 3: Monthly revenue and growth

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(s.date, '%Y-%m') AS sales_month,
        SUM(s.units) AS units_sold,
        SUM(s.units * p.product_price) AS revenue
    FROM sales s
    INNER JOIN products p
        ON s.product_id = p.product_id
    GROUP BY DATE_FORMAT(s.date, '%Y-%m')
),

monthly_comparison AS (
    SELECT
        sales_month,
        units_sold,
        revenue,
        LAG(revenue) OVER (ORDER BY sales_month)
            AS previous_month_revenue
    FROM monthly_sales
)

SELECT
    sales_month,
    units_sold,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_month_revenue, 2)
        AS previous_month_revenue,

    ROUND(
        (revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0)
        * 100, 2
    ) AS mom_growth_pct,

    ROUND(
        SUM(revenue) OVER (ORDER BY sales_month), 2
    ) AS cumulative_revenue

FROM monthly_comparison
ORDER BY sales_month;


-- Query 4: Inventory coverage and replenishment risk

WITH latest_date AS (
    SELECT MAX(date) AS last_sales_date
    FROM sales
),

recent_sales AS (
    SELECT
        s.store_id,
        s.product_id,
        SUM(s.units) AS units_last_30_days
    FROM sales s
    CROSS JOIN latest_date d
    WHERE s.date BETWEEN
        DATE_SUB(d.last_sales_date, INTERVAL 29 DAY)
        AND d.last_sales_date
    GROUP BY s.store_id, s.product_id
),

stock_analysis AS (
    SELECT
        i.store_id,
        i.product_id,
        st.store_name,
        p.product_name,
        p.product_category,
        i.stock_on_hand,

        COALESCE(r.units_last_30_days, 0)
            AS units_last_30_days,

        COALESCE(r.units_last_30_days, 0) / 30.0
            AS avg_daily_sales,

        i.stock_on_hand * p.product_cost
            AS inventory_value,

        i.stock_on_hand /
            NULLIF(COALESCE(r.units_last_30_days, 0)
            / 30.0, 0) AS days_of_stock

    FROM inventory i
    JOIN products p
        ON i.product_id = p.product_id
    JOIN stores st
        ON i.store_id = st.store_id
    LEFT JOIN recent_sales r
        ON i.store_id = r.store_id
        AND i.product_id = r.product_id
)

SELECT
    *,
    CASE
        WHEN stock_on_hand = 0 THEN 'Out of Stock'
        WHEN avg_daily_sales = 0 THEN 'No Recent Sales'
        WHEN days_of_stock < 7 THEN 'Critical'
        WHEN days_of_stock < 15 THEN 'Low Stock'
        WHEN days_of_stock <= 60 THEN 'Healthy'
        ELSE 'Excess Stock'
    END AS stock_status
FROM stock_analysis
ORDER BY days_of_stock ASC;