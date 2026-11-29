/*
================================================================================
    Script Name:    Gold_Layer_Data_Quality_Checks
    Database:       DataWarehouse
    Layer:          Gold

    Description:
        This script performs data quality checks on Gold layer dimension
        and fact views to validate uniqueness and referential integrity.

        The checks help ensure that the Gold layer provides reliable,
        consistent, and accurate data for analytical reporting and
        business intelligence.

    Data Quality Dimensions:
        1. Uniqueness:
            - Detect duplicate customer keys.
            - Detect duplicate product keys.
        2. Referential Integrity:
            - Identify sales records with missing customer references.
            - Identify sales records with missing product references.

    Source Views:
        Dimensions:
            - gold.dim_customers
            - gold.dim_products

        Fact:
            - gold.fact_sales

    Validation Areas:
        - Customer key uniqueness.
        - Product key uniqueness.
        - Customer reference validation in the sales fact view.
        - Product reference validation in the sales fact view.

    Expected Outcome:
        Identify duplicate dimension keys and unmatched fact records
        that may affect analytical accuracy and reporting reliability.

    Important Notes:
        - This script is intended for data quality inspection.
        - It does not modify, delete, or transform existing records.
        - Duplicate checks should return no records.
        - Referential integrity checks should return no unmatched records.
        - Query results should be reviewed before using the Gold layer
          for reporting and business intelligence.

================================================================================
*/

-- ============================================================================
-- 1. GOLD: CUSTOMER DIMENSION QUALITY CHECKS
-- ============================================================================

-- Check customer key uniqueness.
-- Identify customer keys appearing more than once.
SELECT
    customer_key,
    COUNT(*) AS duplicate_count
FROM
    gold.dim_customers
GROUP BY
    customer_key
HAVING
    COUNT(*) > 1;
GO


-- ============================================================================
-- 2. GOLD: PRODUCT DIMENSION QUALITY CHECKS
-- ============================================================================

-- Check product key uniqueness.
-- Identify product keys appearing more than once.
SELECT
    product_key,
    COUNT(*) AS duplicate_count
FROM
    gold.dim_products
GROUP BY
    product_key
HAVING
    COUNT(*) > 1;
GO


-- ============================================================================
-- 3. GOLD: FACT TABLE REFERENTIAL INTEGRITY CHECKS
-- ============================================================================

-- Validate customer and product references in the sales fact view.
-- Identify sales records without matching customer or product dimensions.
SELECT *
FROM
    gold.fact_sales s
LEFT JOIN
    gold.dim_customers c
    ON c.customer_id = s.customer_id
LEFT JOIN
    gold.dim_products p
    ON p.product_key = s.product_key
WHERE
    p.product_key IS NULL
    OR c.customer_id IS NULL;
GO


-- ============================================================================
-- END OF GOLD LAYER DATA QUALITY CHECKS
-- ============================================================================
