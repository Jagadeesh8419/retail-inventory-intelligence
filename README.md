
# AI Retail Inventory Control Tower

An end-to-end retail analytics project designed to monitor inventory health, analyze product performance, identify stock shortages, and simulate replenishment scenarios.

## Project Overview

This project uses historical sales and inventory data from Maven Toys to support data-driven retail inventory decisions.

- 50 retail stores
- 35 products
- 829,262 sales transactions
- 1,593 recorded store-product inventory combinations
- Sales period: January 2022 – September 2023

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data cleaning, validation and ETL automation |
| Pandas | Data transformation |
| MySQL | Database management and business analysis |
| SQL | CTEs, joins, window functions and reporting views |
| Power BI | Data modeling and interactive dashboards |
| DAX | Business KPIs and What-if analysis |
| Claude MCP | AI-assisted semantic model validation |
| Git & GitHub | Version control and documentation |

## Data Architecture

Raw CSV Files → Python ETL → MySQL Database → SQL Reporting Views → Power BI → AI Model Validation

## Dashboards

### 1. Inventory Command Center

Monitors inventory value, available stock, stock health and replenishment priorities across stores and products.

![Inventory Command Center](dashboards/Inventory_Command_Center.png)

### 2. Product Performance & Sales Intelligence

Analyzes monthly revenue trends, product profitability, category performance and top-selling products by revenue.

![Product Performance](dashboards/Product_Performance.png)

### 3. Inventory Replenishment Simulator

An interactive What-if analysis tool that estimates potential inventory shortages based on demand growth and assumed supplier lead times.

![Replenishment Simulator](dashboards/Replenishment_Simulator.png)

## Key Business Findings

| Metric | Result |
|---|---:|
| Total Revenue | $14,444,572.35 |
| Gross Profit | $4,014,029 |
| Profit Margin | 27.79% |
| Total Units Sold | 1,090,565 |
| Inventory Value | $300,209.58 |
| Available Stock Units | 29,742 |
| At-Risk Inventory Combinations | 599 |
| At-Risk Percentage | 37.60% |
| Out-of-Stock Combinations | 77 |

Toys generates the highest revenue, while Electronics delivers the highest profit margin. Approximately 34.9% of inventory value is classified as excess stock or no recent sales.

## What-if Scenario Analysis

| Scenario | Lead Time | Demand Growth | Projected Demand | Estimated Shortage | Affected Combinations |
|---|---:|---:|---:|---:|---:|
| Baseline | 14 days | 0% | 24,897 | 10,468 | 584 |
| Increased Demand | 14 days | 50% | 37,052 | 19,688 | 747 |
| High Risk | 30 days | 50% | 78,499 | 57,305 | 1,009 |

Under the high-risk scenario, estimated inventory shortages increase approximately 5.47 times compared with the baseline.

Shortages are calculated at the individual store-product level rather than against aggregated inventory.

## AI-Assisted Validation

Claude was connected to the Power BI semantic model using MCP to assist with:

- Validating five business relationships.
- Checking unmatched relationship keys.
- Reviewing 23 DAX measures.
- Comparing KPI results against previously obtained SQL results.
- Testing three What-if scenarios.
- Identifying business insights and analytical limitations.

The final read-only model audit reported PASS with no calculation errors found.

## Project Structure

    retail-inventory-intelligence/
    ├── data/
    ├── src/
    │   ├── 01_explore_data.py
    │   ├── 02_validate_data.py
    │   ├── 03_transform_data.py
    │   └── 04_load_to_mysql.py
    ├── sql/
    │   ├── 01_create_database.sql
    │   ├── 02_business_analysis.sql
    │   └── 03_create_reporting_views.sql
    ├── dashboards/
    ├── docs/
    ├── run_pipeline.py
    ├── requirements.txt
    └── README.md

## Limitations

- The replenishment simulator is scenario-based, not a predictive machine learning model.
- Demand estimates use the final 30 days of recorded sales.
- Incoming orders, safety stock and seasonality are not included.
- Supplier lead times are user-defined assumptions.
- The exact inventory snapshot date is not documented.
- Missing store-product inventory combinations are not assumed to have zero stock.
- Historical sales may underestimate demand for products affected by stockouts.

## Data Source

[Maven Analytics – Mexico Toy Sales](https://mavenanalytics.io/data-playground/mexico-toy-sales)

This project uses a fictional retail business dataset for educational and portfolio purposes.

## Author

Jagadeesh Kumar Malladi

Data Analytics | Business Intelligence | SQL | Python | Power BI
