# **Naming Conventions**

This document outlines the naming conventions used for schemas, tables, views, columns, and other objects in the data warehouse.

## **Table of Contents**

1. [General Principles](#general-principles)
2. [Table Naming Conventions](#table-naming-conventions)
   - [Bronze Rules](#bronze-rules)
   - [Silver Rules](#silver-rules)
   - [Gold Rules](#gold-rules)
3. [Column Naming Conventions](#column-naming-conventions)
   - [Surrogate Keys](#surrogate-keys)
   - [Technical Columns](#technical-columns)
4. [Stored Procedures](#stored-procedures)
5. [Scripts and Files](#scripts-and-files)

---

## **General Principles**

- **Naming Conventions**: Use snake_case, with lowercase letters and underscores (`_`) to separate words.
- **Language**: Use English for all names.
- **Avoid Reserved Words**: Do not use SQL reserved words as object names.
- **Schemas**: One schema per layer — `bronze`, `silver`, `gold` — inside the `DataWarehouse` database.

## **Table Naming Conventions**

### **Bronze Rules**
- All names must start with the source system name, and table names must match their original names without renaming.
- **`<sourcesystem>_<entity>`**
  - `<sourcesystem>`: Name of the source system (e.g., `crm`, `erp`).
  - `<entity>`: Exact table name from the source system.
  - Example: `crm_cust_info` → Customer information from the CRM system (source file `cust_info.csv`).

### **Silver Rules**
- All names must start with the source system name, and table names must match their original names without renaming.
- **`<sourcesystem>_<entity>`**
  - `<sourcesystem>`: Name of the source system (e.g., `crm`, `erp`).
  - `<entity>`: Exact table name from the source system.
  - Example: `erp_loc_a101` → Customer location from the ERP system (source file `LOC_A101.csv`).

### **Gold Rules**
- All names must use meaningful, business-aligned names for tables, starting with the category prefix.
- **`<category>_<entity>`**
  - `<category>`: Describes the role of the table, such as `dim` (dimension) or `fact` (fact table).
  - `<entity>`: Descriptive name of the table, aligned with the business domain (e.g., `customers`, `products`, `sales`).
  - Examples:
    - `dim_customers` → Dimension view for customer data.
    - `fact_sales` → Fact view containing sales transactions.

#### **Glossary of Category Patterns**

| Pattern     | Meaning                           | Example(s)                                   |
|-------------|-----------------------------------|----------------------------------------------|
| `dim_`      | Dimension table                   | `dim_customers`, `dim_products`              |
| `fact_`     | Fact table                        | `fact_sales`                                 |
| `report_`   | Report table                      | `report_customers`, `report_sales_monthly`   |

## **Column Naming Conventions**

### **Surrogate Keys**
- All primary keys in dimension tables must use the suffix `_key`.
- **`<table_name>_key`**
  - `<table_name>`: Refers to the name of the table or entity the key belongs to.
  - `_key`: A suffix indicating that this column is a surrogate key.
  - Example: `customer_key` → Surrogate key in the `dim_customers` table.

### **Technical Columns**
- All technical columns must start with the prefix `dwh_`, followed by a descriptive name indicating the column's purpose.
- **`dwh_<column_name>`**
  - `dwh`: Prefix exclusively for system-generated metadata.
  - `<column_name>`: Descriptive name indicating the column's purpose.
  - Example: `dwh_create_date` → System-generated column used to store the date when the record was loaded into the warehouse.

## **Stored Procedures**

- All stored procedures used for loading data must follow the naming pattern **`load_<layer>`** and live in the schema of the layer they load.
  - `<layer>`: Represents the layer being loaded, such as `bronze` or `silver`.
  - Examples:
    - `bronze.load_bronze` → Stored procedure for loading data into the Bronze layer.
    - `silver.load_silver` → Stored procedure for loading data into the Silver layer.
- The Gold layer has no load procedure because it is built from views.

## **Scripts and Files**

| Folder             | Content                                         | Example                                        |
|--------------------|-------------------------------------------------|------------------------------------------------|
| `datasets/`        | Source CSV files, one folder per source system  | `datasets/source_crm/cust_info.csv`            |
| `scripts/<layer>/` | DDL and load scripts for each layer             | `scripts/silver/Create_Silver_Layer_Tables.sql` |
| `tests/`           | Data quality checks, one script per layer       | `tests/Gold_Layer_Data_Quality_Checks.sql`     |
| `documents/`       | Documentation and diagrams                      | `documents/data_catalog.md`                    |
