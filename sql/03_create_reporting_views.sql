USE retail_inventory;

-- 1. Monthly Sales Reporting View

CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT
    CAST(DATE_FORMAT(s.date, '%Y-%m-01') AS DATE)
        AS sales_month,
    s.store_id,
    s.product_id,
    COUNT(*) AS total_transactions,
    SUM(s.units) AS units_sold,
    SUM(s.units * p.product_price) AS revenue,
    SUM(s.units * p.product_cost) AS total_cost,
    SUM(s.units * (p.product_price - p.product_cost))
        AS gross_profit
FROM sales s
INNER JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    sales_month,
    s.store_id,
    s.product_id;

-- Verify the view

SELECT COUNT(*) AS total_rows
FROM vw_monthly_sales;

SELECT * FROM vw_monthly_sales LIMIT 10;

-- 2. Inventory Risk Reporting View

CREATE OR REPLACE VIEW vw_inventory_risk AS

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
        i.stock_on_hand,
        COALESCE(r.units_last_30_days, 0)
            AS units_last_30_days,
        COALESCE(r.units_last_30_days, 0) / 30.0
            AS avg_daily_sales,
        i.stock_on_hand * p.product_cost
            AS inventory_value,
        i.stock_on_hand * 30.0 /
            NULLIF(COALESCE(r.units_last_30_days, 0), 0)
            AS days_of_stock
    FROM inventory i
    JOIN products p
        ON i.product_id = p.product_id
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
FROM stock_analysis;


-- Verify inventory risk distribution

SELECT
    stock_status,
    COUNT(*) AS inventory_combinations,
    SUM(stock_on_hand) AS total_stock,
    ROUND(SUM(inventory_value), 2) AS inventory_value
FROM vw_inventory_risk
GROUP BY stock_status;


-- 3. Month Dimension View

CREATE OR REPLACE VIEW vw_months AS
SELECT DISTINCT
    CAST(DATE_FORMAT(date, '%Y-%m-01') AS DATE)
        AS sales_month,
    YEAR(date) AS sales_year,
    MONTH(date) AS month_number,
    MONTHNAME(date) AS month_name,
    DATE_FORMAT(date, '%b %Y') AS month_label
FROM calendar;

-- Verify all months

SELECT *
FROM vw_months
ORDER BY sales_month;

-- Final Sales Validation

SELECT
    COUNT(*) AS aggregated_rows,
    SUM(total_transactions) AS total_transactions,
    SUM(units_sold) AS total_units,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(total_cost), 2) AS total_cost,
    ROUND(SUM(gross_profit), 2) AS gross_profit,
    ROUND(
        SUM(gross_profit) /
        NULLIF(SUM(revenue), 0) * 100, 2
    ) AS profit_margin_pct
FROM vw_monthly_sales;