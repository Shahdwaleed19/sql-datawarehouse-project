# Data Catalog for Gold Layer

## Overview
The Gold Layer is the business-level data representation, structured to support analytical and reporting use cases. It is built as **SQL views** on top of the Silver layer and organised as a **star schema**: two **dimension** views and one **fact** view.

![Sales Data Mart (Star Schema)](data_model.png)

| Object               | Type      | Grain                                   | Sources (Silver)                                             |
|----------------------|-----------|-----------------------------------------|--------------------------------------------------------------|
| `gold.dim_customers` | Dimension | One row per customer                    | `crm_cust_info`, `erp_cust_az12`, `erp_loc_a101`             |
| `gold.dim_products`  | Dimension | One row per **current** product         | `crm_prd_info`, `erp_px_cat_g1v2`                            |
| `gold.fact_sales`    | Fact      | One row per sales order line            | `crm_sales_details` (+ `crm_prd_info`, `crm_cust_info` for keys) |

---

### 1. **gold.dim_customers**
- **Purpose:** Stores customer details enriched with demographic and geographic data.
- **Columns:**

| Column Name      | Data Type     | Description                                                                                                  |
|------------------|---------------|--------------------------------------------------------------------------------------------------------------|
| customer_number  | BIGINT        | Surrogate key generated with `ROW_NUMBER()` (ordered by `customer_id`), uniquely identifying each row.       |
| customer_id      | INT           | Unique numerical identifier of the customer in the CRM. Used by `fact_sales` to link to this dimension.      |
| customer_key     | NVARCHAR(50)  | Alphanumeric business key of the customer (e.g., `AW00011000`), used to integrate CRM and ERP data.           |
| first_name       | NVARCHAR(50)  | The customer's first name, trimmed of leading/trailing spaces.                                               |
| last_name        | NVARCHAR(50)  | The customer's last name or family name, trimmed of leading/trailing spaces.                                 |
| gender           | NVARCHAR(50)  | The gender of the customer (`Male`, `Female`, `N/A`). CRM is the master; ERP is used when CRM is `N/A`.      |
| country          | NVARCHAR(50)  | The country of residence for the customer (e.g., `Australia`, `Germany`, `United States`).                   |
| marital_status   | NVARCHAR(50)  | The marital status of the customer (`Married`, `Single`, `N/A`).                                             |
| birthdate        | DATE          | The date of birth of the customer, formatted as YYYY-MM-DD (e.g., 1971-10-06). Future dates are set to NULL. |
| create_date      | DATE          | The date when the customer record was created in the CRM system.                                             |

---

### 2. **gold.dim_products**
- **Purpose:** Provides information about the products and their attributes. Only **current** products are included (historical versions, where `prd_end_dt` is not NULL, are filtered out).
- **Columns:**

| Column Name          | Data Type     | Description                                                                                                  |
|----------------------|---------------|--------------------------------------------------------------------------------------------------------------|
| product_number       | BIGINT        | Surrogate key generated with `ROW_NUMBER()` (ordered by start date and product key), uniquely identifying each row. |
| product_id           | INT           | A unique identifier assigned to the product for internal tracking and referencing.                           |
| product_key          | NVARCHAR(50)  | Alphanumeric business key of the product (e.g., `FR-R92B-58`). Used by `fact_sales` to link to this dimension. |
| product_name         | NVARCHAR(50)  | Descriptive name of the product, including key details such as type, color, and size.                        |
| category_id          | NVARCHAR(50)  | Identifier of the product's category (e.g., `CO_RF`), derived from the first part of the source product key. |
| category             | NVARCHAR(50)  | The broader classification of the product (e.g., `Bikes`, `Components`) to group related items.             |
| subcategory          | NVARCHAR(50)  | A more detailed classification of the product within the category, such as product type.                     |
| maintenance          | NVARCHAR(50)  | Indicates whether the product requires maintenance (`Yes`, `No`).                                            |
| product_cost         | INT           | The cost or base price of the product, in whole currency units. Missing costs are set to 0.                  |
| product_line         | NVARCHAR(50)  | The product line or series the product belongs to (`Mountain`, `Road`, `Touring`, `Other Sales`, `N/A`).    |
| product_start_date   | DATE          | The date when the product (this version of it) became available for sale or use.                            |

---

### 3. **gold.fact_sales**
- **Purpose:** Stores transactional sales data for analytical purposes.
- **Columns:**

| Column Name     | Data Type     | Description                                                                                   |
|-----------------|---------------|-----------------------------------------------------------------------------------------------|
| order_number    | NVARCHAR(50)  | A unique alphanumeric identifier for each sales order (e.g., `SO54496`).                      |
| product_key     | NVARCHAR(50)  | Key linking the order line to `gold.dim_products.product_key`.                                |
| customer_id     | INT           | Key linking the order line to `gold.dim_customers.customer_id`.                               |
| sales_amount    | INT           | The total monetary value of the sale for the line item, in whole currency units (e.g., 25). Recalculated as `quantity × price` when missing, negative, or inconsistent. |
| quantity        | INT           | The number of units of the product ordered for the line item (e.g., 1).                       |
| price           | INT           | The price per unit of the product for the line item, in whole currency units (e.g., 25). Derived from `sales_amount / quantity` when missing or not positive. |
| order_date      | DATE          | The date when the order was placed.                                                           |
| ship_date       | DATE          | The date when the order was shipped to the customer.                                          |
| due_date        | DATE          | The date when the order payment was due.                                                      |

---

## Related Diagrams
- [High Level Architecture](data_architecture.png)
- [Data Flow (Data Lineage)](data_flow.png)
- [Data Integration](data_integration.png)
- [Sales Data Mart (Star Schema)](data_model.png)
- [ETL Methods](etl_methods.png)
