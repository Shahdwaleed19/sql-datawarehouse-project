/*
===============================================================================
    Gold Layer - Star Schema Views
===============================================================================
    Script Name : gold_layer_views

    Purpose     : Create the Gold layer views for the Data Warehouse,
                 transforming Silver layer data into business-ready dimensions
                 and fact tables.

    Objects Created:
        - gold.dim_customers  : Customer dimension with demographic and location data
        - gold.dim_products   : Product dimension with category and product details
        - gold.fact_sales    : Sales fact view containing transactional measures
                               and links to customers and products

    Data Sources:
        - Silver CRM tables
        - Silver ERP tables

    Key Transformations:
        - Generate surrogate keys using ROW_NUMBER()
        - Integrate CRM and ERP data using LEFT JOINs
        - Resolve missing gender values using fallback logic
        - Filter out inactive products
        - Prepare data for analytical reporting and BI

===============================================================================
*/

-- =============================================================================
-- Create Dimension: gold.dim_customers
-- =============================================================================

IF OBJECT_ID('gold.dim_customers','V') IS NOT NULL
	DROP VIEW gold.dim_customers;
GO

CREATE VIEW gold.dim_customers AS
SELECT
	ROW_NUMBER() OVER(ORDER BY ci.cst_id) AS customer_number,
	ci.cst_id AS customer_id,
	ci.cst_key AS customer_key,
	ci.cst_firstname AS first_name,
	ci.cst_lastname AS last_name,
	CASE 
		WHEN ci.cst_gndr != 'N/A' THEN ci.cst_gndr
		ELSE COALESCE(ca.gen,'N/A')
	END AS gender,
	la.cntry AS country,
	ci.cst_marital_status AS marital_status,
	ca.bdate AS birthdate,
	ci.cst_create_date AS create_date
FROM
	silver.crm_cust_info ci
LEFT JOIN
	silver.erp_cust_az12 ca
	ON ci.cst_key = ca.cid
LEFT JOIN
	silver.erp_loc_a101 la
	ON ci.cst_key = la.cid
;
GO

-- =============================================================================
-- Create Dimension: gold.dim_products
-- =============================================================================

IF OBJECT_ID('gold.dim_products','V') IS NOT NULL
	DROP VIEW gold.dim_products;
GO

CREATE VIEW gold.dim_products AS
SELECT
	ROW_NUMBER() OVER (ORDER BY pi.prd_start_dt, pi.prd_key) AS product_key ,
	pi.prd_id AS product_id,
	pi.prd_key AS product_number,
	pi.prd_nm AS product_name,
	pi.cat_id AS category_id,
	pc.cat AS category,
	pc.subcat AS subcategory,
	pc.maintenance AS maintenance,
	pi.prd_cost AS product_cost,
	pi.prd_line AS product_line,
	pi.prd_start_dt AS product_start_date
FROM 
	silver.crm_prd_info pi
LEFT JOIN
	silver.erp_px_cat_g1v2 pc
	ON pi.cat_id = pc.id
WHERE
		pi.prd_end_dt IS NULL;
GO

-- =============================================================================
-- Create Fact Table: gold.fact_sales
-- =============================================================================

IF OBJECT_ID('gold.fact_sales','V') IS NOT NULL
	DROP VIEW gold.fact_sales;
GO

CREATE VIEW gold.fact_sales AS 
SELECT
	sd.sls_ord_num AS order_number,
	pi.prd_key AS product_number,
	ci.cst_id AS customer_id,
	sd.sls_sales AS sales_amount,
	sd.sls_quant AS quantity,
	sd.sls_price AS price,
	sd.sls_order_dt AS order_date,
	sd.sls_ship_dt AS ship_date,
	sd.sls_due_dt AS due_date
FROM
	silver.crm_sales_details sd
LEFT JOIN
	silver.crm_prd_info pi
	ON pi.prd_key = sd.sls_prd_key
LEFT JOIN
	silver.crm_cust_info ci
	ON ci.cst_id = sd.sls_cust_id;
GO
