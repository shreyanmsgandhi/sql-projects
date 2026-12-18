# 🏗️ SQL Data Warehouse Project (Medallion Architecture)

Welcome to my **SQL Data Warehouse Project**! 🚀
This project builds a modern data warehouse using **SQL Server**, consolidating sales data from two source systems (CRM and ERP) into a clean, analytics-ready **star schema**.

I built this project by following the free tutorial by **Data With Baraa**, and documented everything in this repository as part of my **Data Analyst portfolio**.

---

## 📌 Project Overview

This project covers the complete data warehousing workflow:

1. **Data Architecture** – Medallion Architecture with **Bronze, Silver and Gold** layers
2. **ETL Pipelines** – Extract, transform and load data from CSV files into SQL Server
3. **Data Cleansing** – Fix quality issues (duplicates, nulls, invalid dates, wrong calculations)
4. **Data Integration** – Merge CRM and ERP data into one business-friendly model
5. **Data Modeling** – Star schema with one fact table and two dimension tables
6. **Quality Checks** – SQL tests to validate Silver and Gold layers

🎯 **Skills demonstrated:** SQL Server (T-SQL) • ETL Development • Data Cleansing • Data Modeling • Window Functions • Stored Procedures • Data Architecture • Documentation

---

## 🏛️ Data Architecture

The project follows the **Medallion Architecture**:

| Layer | Purpose | Object Type | Load Method | Transformations |
|-------|---------|-------------|-------------|-----------------|
| 🥉 **Bronze** | Raw data, stored as-is from source CSV files | Tables | Batch, Full Load (Truncate & Insert) | None |
| 🥈 **Silver** | Cleaned and standardized data | Tables | Batch, Full Load (Truncate & Insert) | Cleansing, standardization, normalization, derived columns, enrichment |
| 🥇 **Gold** | Business-ready data for reporting | Views | No load needed | Data integration, aggregations, business logic |

![High Level Architecture](docs/data_architecture.png)

---

## 📂 Data Sources

Two source systems are provided as CSV files:

**CRM (Customer Relationship Management)**
- `cust_info.csv` – Customer information
- `prd_info.csv` – Current and historical product information
- `sales_details.csv` – Sales transactions

**ERP (Enterprise Resource Planning)**
- `CUST_AZ12.csv` – Extra customer information (birthdate, gender)
- `LOC_A101.csv` – Customer location (country)
- `PX_CAT_G1V2.csv` – Product categories and subcategories

![Data Integration](docs/data_integration.png)

---

## ⭐ Data Model (Gold Layer – Star Schema)

The Gold layer contains three views:

- **`gold.dim_customers`** – Customer details (name, country, gender, marital status, birthdate)
- **`gold.dim_products`** – Product details (category, subcategory, cost, product line, start date)
- **`gold.fact_sales`** – Sales transactions linked to both dimensions using surrogate keys

![Data Model](docs/data_model.png)

---

## 🧹 Key Data Transformations

**Bronze → Silver**

| Table | What was fixed |
|-------|----------------|
| `crm_cust_info` | Removed duplicate customers (kept latest record using `ROW_NUMBER()`), trimmed spaces, mapped `M/F/S` codes to `Male/Female/Single/Married` |
| `crm_prd_info` | Split `prd_key` into `cat_id` and product key, replaced null costs with 0, mapped product line codes, rebuilt end dates with `LEAD()` |
| `crm_sales_details` | Converted integer dates to `DATE`, handled invalid dates, recalculated wrong `sales` and `price` values (`sales = quantity × price`) |
| `erp_cust_az12` | Removed `NAS` prefix from IDs, set future birthdates to `NULL`, standardized gender |
| `erp_loc_a101` | Removed `-` from IDs, standardized country names (`DE → Germany`, `US/USA → United States`) |
| `erp_px_cat_g1v2` | Loaded as-is (data was already clean) |

**Silver → Gold**

- Joined CRM and ERP tables using `LEFT JOIN` so no customers or products are lost
- Integrated gender from two sources (**CRM is the master**, ERP is the fallback)
- Filtered out historical product records (kept only current products)
- Generated **surrogate keys** with `ROW_NUMBER()`
- Renamed columns to friendly, business-aligned names (snake_case)

---

## 📁 Repository Structure

```
sql-data-warehouse-project/
│
├── datasets/                    # Raw CSV files (CRM and ERP)
│
├── docs/                        # Diagrams and documentation
│   ├── data_architecture.png
│   ├── data_flow.png
│   ├── data_integration.png
│   ├── data_model.png
│   └── ETL.png
│
├── scripts/
│   ├── init_database.sql        # Creates DataWarehouse database and schemas
│   ├── bronze/
│   │   ├── ddl_bronze.sql       # Bronze table definitions
│   │   └── proc_load_bronze.sql # bronze.load_bronze stored procedure
│   ├── silver/
│   │   ├── ddl_silver.sql       # Silver table definitions
│   │   └── proc_load_silver.sql # silver.load_silver stored procedure
│   └── gold/
│       └── ddl_gold.sql         # Gold views (star schema)
│
├── tests/
│   ├── quality_checks_silver.sql
│   └── quality_checks_gold.sql
│
└── README.md
```

---

## 🔍 Example Query

```sql
-- Total sales by country and product category
SELECT
    c.country,
    p.category,
    SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c ON c.customer_key = f.customer_key
LEFT JOIN gold.dim_products  p ON p.product_key  = f.product_key
GROUP BY c.country, p.category
ORDER BY total_sales DESC;
```

---

## ✅ Data Quality Checks

**Silver layer** – checks for duplicate/null primary keys, unwanted spaces, invalid dates and date order, data standardization, and `sales = quantity × price` consistency.

**Gold layer** – checks for unique surrogate keys and referential integrity between the fact table and both dimensions.

---

## 💡 What I Learned

- How to design a **Medallion architecture** and decide the role of each layer
- Writing **ETL stored procedures** with error handling (`TRY...CATCH`) and load-time logging
- Cleaning real-world messy data using SQL (window functions, `CASE`, `TRIM`, `SUBSTRING`, `LEAD`)
- Integrating two source systems and choosing a master source for conflicting data
- Building a **star schema** with surrogate keys and validating it
- Writing quality checks and documentation (data flow, integration model, data model)

---

## 🙏 Credits

This project was built by following the **SQL Data Warehouse tutorial by [Data With Baraa](https://www.youtube.com/@DataWithBaraa)**. Datasets and project structure are from his free course materials.
