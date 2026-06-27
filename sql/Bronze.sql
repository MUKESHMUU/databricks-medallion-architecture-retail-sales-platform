-- =====================================================
-- BRONZE LAYER
-- Raw ingestion from source
-- =====================================================

CREATE OR REPLACE TEMP VIEW bronze_source AS
SELECT *
FROM datamodeling.default.source_data;

CREATE OR REPLACE TABLE datamodeling.bronze.bronze_table
AS
SELECT *
FROM bronze_source;

SELECT *
FROM datamodeling.bronze.bronze_table;

if spark.catalog.tableExists("datamodeling.bronze.bronze_table"):
    last_load_date = spark.sql("""
        SELECT MAX(order_date)
        FROM datamodeling.bronze.bronze_table
    """).collect()[0][0]
else:
    last_load_date = '1000-01-01'

spark.sql(f"""
SELECT *
FROM datamodeling.default.source_data
WHERE order_date > '{last_load_date}'
""").createOrReplaceTempView("bronze_source")