# Data Warehouse Analytics Project

A PostgreSQL-based data analytics project that explores sales performance, product trends, category contribution, and customer purchasing behaviour using a simple Gold-layer data warehouse.

## Project Overview

This project uses three tables in the `gold` schema:

- `gold.dim_customers` — customer attributes.
- `gold.dim_products` — product attributes, categories, and costs.
- `gold.fact_sales` — sales transactions, dates, quantities, and amounts.

The project demonstrates how SQL can be used to transform warehouse data into business insights.

## Technology

- PostgreSQL
- pgAdmin 4
- SQL

> **Note:** The original tutorial examples use some SQL Server syntax. The queries in this project have been adapted for PostgreSQL.

## Analyses Included

1. **Yearly sales analysis** — total sales, distinct customers, and quantity by year.
2. **Monthly sales analysis** — monthly revenue, unique customers, and quantities.
3. **Cumulative sales analysis** — running sales totals and average selling price over time.
4. **Yearly product performance** — compares each product's annual sales with its average and previous year's sales.
5. **Category contribution** — calculates each category's percentage of overall sales.
6. **Product cost segmentation** — groups products into cost ranges.
7. **Customer segmentation** — groups customers using sales amount and the time between their first and last recorded orders.

## SQL Concepts Practised

- `JOIN` and `LEFT JOIN`
- `GROUP BY` and aggregate functions
- Date and time functions such as `EXTRACT` and `DATE_TRUNC`
- Common Table Expressions (CTEs)
- Window functions: `SUM() OVER`, `AVG() OVER`, and `LAG()`
- `CASE WHEN` conditional logic
- `COUNT(DISTINCT ...)`
- Numeric casting, `ROUND`, and percentage calculations

## Repository Structure

```text
data-warehouse-analytics/
├── datasets/
│   ├── gold.dim_customers.csv
│   ├── gold.dim_products.csv
│   └── gold.fact_sales.csv
├── sql/
│   └── DataWarehouseAnalytics.sql
├── README.md
└── LICENSE
```

The `datasets/` folder is optional if the dataset is not permitted to be redistributed. If you do not include the CSV files, explain where the dataset can be obtained in the section below.

## Getting Started

1. Install PostgreSQL and pgAdmin 4.
2. Create a database named `DataWarehouseAnalytics`.
3. Create the `gold` schema and the three tables.
4. Import the customer, product, and sales CSV files into their matching tables.
5. Open the SQL script in pgAdmin's Query Tool and execute the analyses.

**Important:** The analysis queries expect the three Gold tables and their data to exist. The SQL script should include the table-creation and data-loading instructions, or those steps should be documented separately.

## Dataset and Acknowledgements

Add the original dataset source and its licence here before publishing. If this project follows a tutorial or adapts another creator's SQL scripts, acknowledge that tutorial/creator here and clearly identify your own PostgreSQL adaptations and analysis work.

## Author

**Muhammad Zain Ul Aabidin**

- GitHub: https://github.com/zain0812
- Portfolio: https://muhammad-zain-ul-aabidin.lovable.app/

## License

Choose and add a licence only after confirming that you have the right to license the SQL code and redistribute the dataset. If you choose the MIT License, include the full MIT licence text in a `LICENSE` file. A licence for your code does not automatically grant permission to redistribute third-party datasets.
