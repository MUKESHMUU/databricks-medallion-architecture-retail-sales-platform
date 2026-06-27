-- =====================================================
-- SILVER LAYER
-- Data Cleansing and Transformation
-- =====================================================

CREATE OR REPLACE TEMP VIEW silver_source AS
SELECT *,
       UPPER(customer_name) AS Customer_Name_Upper,
       DATE(current_timestamp()) AS processDate
FROM datamodeling.bronze.bronze_table;

---------------------------------------------------------
-- Create Silver Table
---------------------------------------------------------

CREATE TABLE IF NOT EXISTS datamodeling.silver.silver_table
AS
SELECT *
FROM silver_source;

---------------------------------------------------------
-- MERGE Incremental Data
---------------------------------------------------------

MERGE INTO datamodeling.silver.silver_table T
USING silver_source S
ON T.order_id = S.order_id

WHEN MATCHED
THEN UPDATE SET *

WHEN NOT MATCHED
THEN INSERT *;

SELECT *
FROM datamodeling.silver.silver_table;