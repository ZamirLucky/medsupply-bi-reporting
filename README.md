# MedSupply BI Reporting

A data warehouse and reporting project for MedSupply, a medical supplies distributor. Python synchronizes a local SQL Server warehouse with Supabase PostgreSQL, which supplies sales and product data to Power BI.

```text
SQL Server (MedSupply_DW) -> Python ETL -> Supabase PostgreSQL -> Power BI
```

## Implementation

- **Warehouse:** a star schema with date, facility, and product dimensions linked to an order-line fact table.
- **ETL:** loads dimensions before facts, uses each target table's latest `last_updated` timestamp to extract changes, and inserts or updates rows with PostgreSQL `ON CONFLICT`.
- **Validation:** prints source and target row counts after synchronization.
- **Reporting:** SQL views provide monthly revenue with growth percentages and product revenue rankings.

## Tech Stack

| Technology | Purpose |
| --- | --- |
| SQL Server | Local source data warehouse |
| Supabase PostgreSQL | Cloud data warehouse and analytical views |
| Python | ETL orchestration |
| pandas | Data extraction and transformation |
| SQLAlchemy and pyodbc | SQL Server connectivity |
| psycopg2 | PostgreSQL connectivity and bulk upserts |
| python-dotenv | Environment variable configuration |
| Jupyter Notebook | ETL development and execution |
| Power BI | Data modelling and interactive dashboards |

## Data Model

| Table | Purpose |
| --- | --- |
| `dw.dim_date` | Calendar attributes for time-based analysis |
| `dw.dim_facility` | Facility, country, and region attributes |
| `dw.dim_product` | Product, category, price, and history fields |
| `dw.fact_orders` | One row per order line, with quantity, selling price, and line total |

The warehouse includes foreign keys, reporting indexes, and unknown facility and product members. The views are `dw.vw_monthly_revenue` and `dw.vw_product_revenue_rank`.

## Project Files

| File | Purpose |
| --- | --- |
| [etl_orchestrator.ipynb](etl_orchestrator.ipynb) | Incremental synchronization, row-count validation, and connection cleanup |
| [sql/medsupply_cloud_postgres.sql](sql/medsupply_cloud_postgres.sql) | PostgreSQL tables, indexes, unknown members, and OLAP views |
| [sql/test database creation.sql](sql/test%20database%20creation.sql) | SQL Server warehouse row-count queries |
| [.envexample](.envexample) | Environment configuration template |
| `image/README/` | Dashboard screenshots |

## Local Setup

Requires Python, SQL Server with a populated `MedSupply_DW` database, a SQL Server ODBC driver, and a Supabase PostgreSQL database. The source warehouse must have matching `dw` tables and `last_updated` columns. Its creation and population scripts were provided by the lecturer and are excluded from this repository because they were not developed as part of this project.

1. Clone the repository and install the Python dependencies:

   ```powershell
   git clone https://github.com/ZamirLucky/medsupply-bi-reporting.git
   cd medsupply-bi-reporting
   python -m venv .venv
   .\.venv\Scripts\Activate.ps1
   pip install pandas sqlalchemy pyodbc psycopg2-binary python-dotenv notebook
   ```

2. Copy the configuration template and enter your connection details:

   ```powershell
   Copy-Item .envexample .env
   ```

   Required variables:

   ```env
   SQLSERVER_DRIVER=ODBC Driver 17 for SQL Server
   SQLSERVER_SERVER=your_sql_server_instance
   SQLSERVER_DATABASE=MedSupply_DW
   SUPABASE_HOST=your_supabase_host
   SUPABASE_PORT=5432
   SUPABASE_DATABASE=postgres
   SUPABASE_USER=your_supabase_user
   SUPABASE_PASSWORD=your_password
   ```

   SQL Server uses Windows authentication; PostgreSQL uses SSL.

3. Run `sql/medsupply_cloud_postgres.sql` against your Supabase database to initialize the warehouse. The script drops existing warehouse tables, so use it for initial setup.

4. Start the ETL notebook and run its cells in order:

   ```powershell
   jupyter notebook etl_orchestrator.ipynb
   ```

   Review the synchronization logs and row-count comparison at the end.

## Power BI Report

The report imports the four warehouse tables from PostgreSQL and uses `dim_date.full_date` as its date table column.

- **Sales:** total sales, order count, sales over time, and sales by country.
- **Product:** revenue by category, top five products by revenue, and units sold versus average unit price.
- Both pages include date, country, and facility filters.

[Open the Power BI report](https://app.powerbi.com/groups/me/reports/740242af-7fc9-442c-a75b-37dbd02f6718/7f5b0cbe59ee42a41702?experience=power-bi) (workspace access required). The `.pbix` file is not included in this repository.

### Sales

![Sales dashboard](image/README/1779625211959.png)

### Product

![Product dashboard](image/README/1779625254204.png)
