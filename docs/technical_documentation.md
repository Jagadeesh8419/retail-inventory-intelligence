
# Technical Documentation

## 1. Data Source

Maven Analytics – Mexico Toy Sales dataset.

The dataset contains sales transactions, product information, store details, calendar dates and inventory records.

## 2. ETL Pipeline

The Python pipeline consists of four stages:

1. Data Exploration – Understand source files, record counts and data types.
2. Data Validation – Check missing values, duplicate keys, foreign keys and invalid values.
3. Data Transformation – Standardize column names, dates and numeric values.
4. Database Loading – Load processed data into MySQL using batch inserts and transactions.

The run_pipeline.py script coordinates these stages and generates execution logs.

## 3. Database Design

Database: retail_inventory

| Table | Records |
|---|---:|
| sales | 829,262 |
| products | 35 |
| stores | 50 |
| calendar | 638 |
| inventory | 1,593 |
| Total | 831,578 |

The database uses primary keys and foreign keys to maintain data integrity.

## 4. SQL Reporting Views

### vw_monthly_sales

Aggregates sales by month, store and product.

Includes transactions, units sold, revenue, cost and gross profit.

The original 829,262 sales records are summarized into 22,931 reporting records, reducing the reporting row count by approximately 97.23%.

### vw_inventory_risk

Combines inventory records with sales activity from September 1–30, 2023, the final 30 days of recorded sales.

Calculates stock availability, average daily sales, inventory value, days of stock and inventory health status.

### vw_months

Provides month-level attributes for chronological sales analysis.

## 5. Inventory Risk Classification

| Stock Status | Business Rule |
|---|---|
| Out of Stock | Stock equals zero |
| No Recent Sales | Positive stock but no sales in the last 30 days |
| Critical | Less than 7 days of stock |
| Low Stock | 7 to less than 15 days of stock |
| Healthy | 15 to 60 days of stock |
| Excess Stock | More than 60 days of stock |

Out-of-stock classification takes priority over the other rules.

At-risk inventory includes Out of Stock, Critical and Low Stock combinations.

These thresholds are illustrative business assumptions, not confirmed company policies.

## 6. Power BI Semantic Model

Imported tables:

- Monthly Sales
- Inventory Risk
- Products
- Stores
- Months

Five active one-to-many business relationships connect dimension tables to fact tables.

Two additional disconnected parameter tables support What-if analysis.

## 7. Key Business Calculations

- Revenue = Units Sold × Product Price
- Gross Profit = Revenue − Total Cost
- Profit Margin = Gross Profit / Revenue
- Inventory Value = Stock on Hand × Product Cost
- Average Daily Sales = Last 30-Day Sales / 30
- Days of Stock = Stock on Hand / Average Daily Sales
- At Risk Percentage = At Risk Count / Inventory Combinations

## 8. Replenishment Simulator

Parameters:

- Supplier Lead Time: 1–30 days
- Demand Growth: -50% to 100%, in increments of 5%
- Default Scenario: 14 days and 0% growth

Calculation logic:

Demand Multiplier = 1 + Demand Growth / 100

Projected Demand = Average Daily Sales × Demand Multiplier × Lead Time

Projected demand is rounded up separately for each store-product record.

Estimated Shortage = Maximum of zero or Projected Demand minus Available Stock.

Projected Shortage Count = Number of store-product combinations with a positive estimated shortage.

Surplus stock at one store does not automatically offset shortages at another store.

## 9. Validation

Validation activities included:

- Python source data integrity checks.
- MySQL record count and aggregate checks.
- Power BI relationship validation.
- Comparison of DAX KPIs against SQL reference values.
- Manual testing of dashboard What-if interactions.
- Claude MCP read-only semantic model audit.

Claude reported five valid business relationships, zero orphan keys, 23 measures in Ready state, and successful execution of three What-if scenarios.

Claude did not independently query MySQL or inspect the report visuals.

## 10. Known Limitations

- Actual inventory snapshot date is unknown.
- Recent sales are used as a proxy for demand.
- Stockouts may suppress observed sales.
- Zero recent sales are treated as zero baseline demand.
- Actual supplier lead times, incoming inventory, safety stock and seasonal demand are not available.
- Missing inventory combinations are not classified as out of stock.
- The complete automated pipeline was tested in skip-load mode, while the MySQL loading stage was tested separately.

The simulator supports exploratory inventory planning rather than production-level forecasting.
