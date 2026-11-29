<div align="center">

<img src="documents/banner.png" alt="SQL Data Warehouse" width="100%"/>

<br/>

![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![T-SQL](https://img.shields.io/badge/T--SQL-0078D4?style=for-the-badge&logo=microsoft&logoColor=white)
![ETL](https://img.shields.io/badge/ETL-Pipeline-6f42c1?style=for-the-badge)
![Medallion](https://img.shields.io/badge/Architecture-Medallion-c9783a?style=for-the-badge)
![Star Schema](https://img.shields.io/badge/Model-Star%20Schema-f2c811?style=for-the-badge&logoColor=black)

![Last Commit](https://img.shields.io/github/last-commit/Shahdwaleed19/sql-datawarehouse-project?style=flat-square&color=blue)
![Repo Size](https://img.shields.io/github/repo-size/Shahdwaleed19/sql-datawarehouse-project?style=flat-square&color=green)
![Stars](https://img.shields.io/github/stars/Shahdwaleed19/sql-datawarehouse-project?style=flat-square&color=yellow)

**Building a modern data warehouse with SQL Server — ETL pipelines, data modeling and analytics.**

[Architecture](#️-architecture) •
[Data Flow](#-data-flow) •
[Data Model](#-data-model) •
[Quick Start](#-quick-start) •
[Docs](#-documentation)

</div>

---

## 💡 About the Project

Two systems, two sets of messy CSV files, one question: **how are sales really going?**

This project takes raw exports from a **CRM** and an **ERP** system, cleans them, ties them together, and serves them as a clean **star schema** ready for BI dashboards, ad-hoc SQL and machine learning, all inside SQL Server.

<div align="center">

| 📥 Source rows | 🗂️ Source tables | 🥉🥈🥇 Layers | ⭐ Gold views | 🧾 Sales lines | 👥 Customers |
|:---:|:---:|:---:|:---:|:---:|:---:|
| **~116K** | **6** | **3** | **3** | **~60K** | **~18.5K** |

</div>

---

## 🏗️ Architecture

The warehouse follows the **Medallion Architecture**: every layer has one job.

![High Level Architecture](documents/data_architecture.png)

| | Layer | What it holds | Object | Load | Transformations |
|:---:|---|---|---|---|---|
| 🥉 | **Bronze** | Raw data, exactly as it arrived | Tables | Truncate & Bulk Insert | None |
| 🥈 | **Silver** | Cleaned & standardized data | Tables | Truncate & Insert | Cleansing, standardization, normalization, derived columns, enrichment |
| 🥇 | **Gold** | Business-ready star schema | Views | None (computed on read) | Integration, surrogate keys, business logic |

---

## 🔄 Data Flow

```mermaid
flowchart LR
    subgraph SRC["📁 Sources"]
        CRM[(CRM CSVs)]
        ERP[(ERP CSVs)]
    end
    subgraph B["🥉 Bronze"]
        B1[6 raw tables]
    end
    subgraph S["🥈 Silver"]
        S1[6 clean tables]
    end
    subgraph G["🥇 Gold"]
        D1[dim_customers]
        D2[dim_products]
        F1[fact_sales]
    end
    CRM & ERP -->|bronze.load_bronze| B1
    B1 -->|silver.load_silver| S1
    S1 -->|views| D1 & D2 & F1
    G --> BI[📊 BI & Reporting]
    G --> SQL[🔍 Ad-hoc SQL]
    G --> ML[🤖 Machine Learning]

    classDef bronze fill:#fde6d2,stroke:#c9783a,color:#000
    classDef silver fill:#f2f2f2,stroke:#7a7a7a,color:#000
    classDef gold fill:#fff3c9,stroke:#c99a06,color:#000
    class B,B1 bronze
    class S,S1 silver
    class G,D1,D2,F1 gold
```

<details>
<summary><b>🔍 Table-level lineage</b> (click to expand)</summary>
<br/>

![Data Flow](documents/data_flow.png)

</details>

<details>
<summary><b>🔗 How the CRM and ERP tables connect</b> (click to expand)</summary>
<br/>

![Data Integration](documents/data_integration.png)

</details>

---

## ⭐ Data Model

The Gold layer is a classic **star schema**: one fact in the middle, two dimensions around it.

![Star Schema](documents/data_model.png)

| View | Type | One row per… | Highlights |
|---|---|---|---|
| `gold.dim_customers` | 🟨 Dimension | customer | Name, gender, marital status, birthdate, country (CRM + ERP merged) |
| `gold.dim_products` | 🟨 Dimension | current product | Category, subcategory, product line, cost, maintenance flag |
| `gold.fact_sales` | 🟦 Fact | sales order line | Order/ship/due dates, quantity, price, sales amount |

📖 Every column is described in the **[Data Catalog](documents/data_catalog.md)**.

---

## 🧹 What Gets Cleaned

A taste of the data quality issues fixed in the Silver layer:

| Problem in the raw data | Fix |
|---|---|
| Duplicate customers | Keep only the latest record per `cst_id` |
| `" Jon"`, `"Yang "` | Trim leading and trailing spaces |
| `M` / `F` / `S` codes | Expand to `Male`, `Female`, `Single`, `Married` |
| `DE`, `US`, `USA`, blanks | Standardize to `Germany`, `United States`, `N/A` |
| Dates stored as `20101229` integers | Validate and cast to `DATE` |
| Birthdates in the future | Set to `NULL` |
| Sales ≠ quantity × price | Recalculate from quantity and price |
| Missing product cost | Default to `0` |
| Overlapping product versions | Derive end dates with `LEAD()` |
| Mismatched keys (`NASAW000…`, `AW-000…`) | Clean IDs so CRM and ERP can be joined |

---

## 🚀 Quick Start

### Prerequisites
- [SQL Server](https://www.microsoft.com/en-us/sql-server/sql-server-downloads) (Express or Developer edition, both free)
- [SSMS](https://learn.microsoft.com/en-us/sql/ssms/download-sql-server-management-studio-ssms) or Azure Data Studio

### Run it in 5 steps

```text
1️⃣  scripts/Create_DataWarehouse_Database.sql              → database + bronze/silver/gold schemas
2️⃣  scripts/bronze/Create_Bronze_Layer_Tables.sql           → bronze tables
    scripts/bronze/Bronze_Layer_Data_Loading_Procedure.sql  → bronze.load_bronze
3️⃣  scripts/silver/Create_Silver_Layer_Tables.sql           → silver tables
    scripts/silver/Silver_Layer_Data_Loading_Procedure.sql  → silver.load_silver
4️⃣  EXEC bronze.load_bronze;  EXEC silver.load_silver;      → load the data
5️⃣  scripts/gold/gold_layer_views.sql                       → star schema views
```

> [!WARNING]
> `Create_DataWarehouse_Database.sql` **drops and recreates** the `DataWarehouse` database.

> [!IMPORTANT]
> Update the file paths in the `BULK INSERT` statements of `bronze.load_bronze` to point to the `datasets/` folder on your machine.

### ✅ Verify

Run the data quality checks. **Every query should return no rows.**

- [`tests/Silver_Layer_Data_Quality_Checks.sql`](tests/Silver_Layer_Data_Quality_Checks.sql)
- [`tests/Gold_Layer_Data_Quality_Checks.sql`](tests/Gold_Layer_Data_Quality_Checks.sql)

---

## 🛠️ ETL Toolbox

<details>
<summary><b>Techniques used in this project</b> (click to expand the full map)</summary>
<br/>

![ETL Methods](documents/etl_methods.png)

</details>

| Stage | Techniques |
|---|---|
| **Extract** | Pull · Full extraction · File parsing (CSV via `BULK INSERT`) |
| **Process** | Batch |
| **Load** | Full load (truncate & insert) · SCD 1 (overwrite, no history) |
| **Transform** | Dedup · Trimming · Missing & invalid values · Type casting · Normalization · Derived columns · Enrichment · Integration · Business rules |

---

## 📂 Repository Structure

```
sql-datawarehouse-project/
├── 📁 datasets/
│   ├── source_crm/          # cust_info · prd_info · sales_details
│   └── source_erp/          # CUST_AZ12 · LOC_A101 · PX_CAT_G1V2
├── 📁 documents/            # diagrams, data catalog, naming conventions, requirements
├── 📁 scripts/
│   ├── Create_DataWarehouse_Database.sql
│   ├── bronze/              # tables + load_bronze
│   ├── silver/              # tables + load_silver
│   └── gold/                # star schema views
├── 📁 tests/                # data quality checks
└── 📄 README.md
```

---

## 🎯 Project Requirements

<table>
<tr>
<td width="50%" valign="top">

### 🔧 Data Engineering
- Import **ERP + CRM** CSV files
- **Cleanse** data quality issues
- **Integrate** into one user-friendly model
- Latest data only, **no history**
- **Document** the model

</td>
<td width="50%" valign="top">

### 📊 Analytics & Reporting
SQL-based insights into:
- 👥 **Customer behavior**
- 📦 **Product performance**
- 📈 **Sales trends**

</td>
</tr>
</table>

---

## 📚 Documentation

| Document | Description |
|---|---|
| 📖 [Data Catalog](documents/data_catalog.md) | Every Gold column, explained |
| 🏷️ [Naming Conventions](documents/naming_conventions.md) | Rules for schemas, tables, columns and procedures |
| 🎯 [Requirements](documents/requirements.md) | What the project sets out to do |

---

<div align="center">

⭐ **If you found this project useful, give it a star!** ⭐

</div>
