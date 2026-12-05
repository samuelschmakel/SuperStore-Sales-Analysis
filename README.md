# Superstore Sales Analysis — SQL Server Star Schema & Power BI Report

An end-to-end analytics project: raw retail transaction data is loaded into SQL Server, modeled into a star schema, and analyzed in an interactive Power BI report.

![Report overview](images/category_page.png)

## Business Questions

Which product categories and sub-categories drive the most sales and profit?

## Dataset

- **Source:** [Sample Superstore on Kaggle](https://www.kaggle.com/datasets/naveenkumar20bps1137/sample-superstore)
- **Size:** 9,994 order lines _(confirm against your source table)_
- **Period:** 2014–2017 _(confirm against your data)_
- **Content:** U.S. retail orders with product, customer, geography, shipping, sales, quantity, discount, and profit fields

## Tools

- **SQL Server / SSMS:** data loading, data modeling, transformation, validation
- **Power BI Desktop / Power BI Service:** semantic model, DAX measures, report design, publishing
- **Git / GitHub:** version control

## Project Workflow

1. **Load:** Imported the raw CSV into a SQL Server staging table.
2. **Model:** Split the flat table into a star schema with one fact table and five dimensions.
3. **Validate:** Checked row counts and sales totals between the source table and the fact table, and checked dimensions for duplicate keys.
4. **Analyze:** Wrote analytical SQL queries to establish reference totals.
5. **Visualize:** Connected Power BI to the star schema, built relationships and DAX measures, and validated report totals against the SQL results.
6. **Publish:** Published the report to the Power BI Service.

## Data Model

![Data model](images/data_model.png)

```mermaid
erDiagram
    DimDate      ||--o{ FactSales : "OrderDateKey / ShipDateKey"
    DimCustomer  ||--o{ FactSales : CustomerKey
    DimProduct   ||--o{ FactSales : ProductKey
    DimGeography ||--o{ FactSales : GeographyKey
    DimShipping  ||--o{ FactSales : ShippingKey
```

| Table | Grain | Key Columns |
|---|---|---|
| **FactSales** | One row per order line | RowID, OrderID, date/dimension keys, Sales, Quantity, Discount, Profit, DaysToShip |
| **DimDate** | One row per calendar day (continuous) | DateKey (yyyymmdd), Year, Quarter, Month, Day of Week, IsWeekend |
| **DimCustomer** | One row per customer | CustomerKey, CustomerID, CustomerName, Segment |
| **DimProduct** | One row per product | ProductKey, ProductID, Category, SubCategory, ProductName |
| **DimGeography** | One row per city/state combination | GeographyKey, Country, Region, State, City |
| **DimShipping** | One row per ship mode | ShippingKey, ShipMode |

### Design notes

- **Role-playing date dimension:** `DimDate` is related to `FactSales` twice, on order date and ship date. In Power BI, the order-date relationship is active, and ship-date measures use `USERELATIONSHIP`.
- **Continuous calendar:** The date table is generated for every day in the data's range, not taken from distinct order dates. This avoids gaps in time-series visuals and supports time intelligence.
- **Data quality:** Some Product IDs in the source map to more than one product name. These were resolved to one name per ID so that joins don't duplicate fact rows.
- **Fail-loud loading:** The fact table loads with `LEFT JOIN`s into `NOT NULL` key columns, so any unmatched row makes the load fail instead of being silently dropped.

## Key DAX Measures

```DAX
Total Sales      = SUM ( FactSales[Sales] )
Total Profit     = SUM ( FactSales[Profit] )
Profit Margin    = DIVIDE ( [Total Profit], [Total Sales] )
% of Total Sales = DIVIDE ( [Total Sales], CALCULATE ( [Total Sales], ALL ( DimProduct ) ) )
Avg Discount     = AVERAGE ( FactSales[Discount] )
```

## Repository Structure

```
├── README.md
├── sql/
│   ├── 00_build_all.sql         # Rebuilds the full star schema in dependency order
│   ├── 01_dim_date.sql
│   ├── 02_dim_customer.sql
│   ├── 03_dim_product.sql
│   ├── 04_dim_geography.sql
│   ├── 05_dim_shipping.sql
│   ├── 06_fact_sales.sql
│   └── analysis_queries.sql     # Analytical and validation queries
├── powerbi/
│   └── Superstore_Sales.pbix
└── images/
    ├── data_model.png
    └── category_page.png
```

## How to Reproduce

1. Download the dataset from Kaggle and import the CSV into a SQL Server database as `dbo.[Sample_ Superstore]`. In SSMS: **Tasks → Import Flat File**.
2. Run `sql/00_build_all.sql` to build the dimension and fact tables.
3. Open `powerbi/Superstore_Sales.pbix`, update the data source to your SQL Server instance (**Transform data → Data source settings**), and refresh.

## Author

**Sam Schmakel**
