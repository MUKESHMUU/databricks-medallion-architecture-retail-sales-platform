CREATE OR REPLACE TABLE datamodeling.gold.DimCustomers
AS
WITH rem_dup AS
(
SELECT DISTINCT
       customer_id,
       customer_email,
       customer_name,
       Customer_Name_Upper
FROM datamodeling.silver.silver_table
)
SELECT *,
       ROW_NUMBER() OVER(ORDER BY customer_id) AS DimCustomerKey
FROM rem_dup;



CREATE OR REPLACE TABLE datamodeling.gold.DimProducts
AS
WITH rem_dup AS
(
SELECT DISTINCT
       product_id,
       product_name,
       product_category
FROM datamodeling.silver.silver_table
)
SELECT *,
       ROW_NUMBER() OVER(ORDER BY product_id) AS DimProductKey
FROM rem_dup;



CREATE OR REPLACE TABLE datamodeling.gold.DimPayments
AS
WITH rem_dup AS
(
SELECT DISTINCT
       payment_type
FROM datamodeling.silver.silver_table
)
SELECT *,
       ROW_NUMBER() OVER(ORDER BY payment_type) AS DimPaymentKey
FROM rem_dup;



CREATE OR REPLACE TABLE datamodeling.gold.DimRegions
AS
WITH rem_dup AS
(
SELECT DISTINCT
       country
FROM datamodeling.silver.silver_table
)
SELECT *,
       ROW_NUMBER() OVER(ORDER BY country) AS DimRegionKey
FROM rem_dup;



CREATE OR REPLACE TABLE datamodeling.gold.DimSales
AS
SELECT
       ROW_NUMBER() OVER(ORDER BY order_id) AS DimSaleKey,
       order_id,
       order_date,
       customer_id,
       customer_name,
       customer_email,
       product_id,
       product_name,
       product_category,
       payment_type,
       country,
       last_updated,
       Customer_Name_Upper,
       processDate
FROM datamodeling.silver.silver_table;



CREATE OR REPLACE TABLE datamodeling.gold.FactSales
AS
SELECT
       S.DimSaleKey,
       C.DimCustomerKey,
       P.DimProductKey,
       R.DimRegionKey,
       PY.DimPaymentKey,
       F.quantity,
       F.unit_price
FROM datamodeling.silver.silver_table F
LEFT JOIN datamodeling.gold.DimCustomers C
       ON F.customer_id = C.customer_id
LEFT JOIN datamodeling.gold.DimProducts P
       ON F.product_id = P.product_id
LEFT JOIN datamodeling.gold.DimRegions R
       ON F.country = R.country
LEFT JOIN datamodeling.gold.DimPayments PY
       ON F.payment_type = PY.payment_type
LEFT JOIN datamodeling.gold.DimSales S
       ON F.order_id = S.order_id;


 SELECT *
FROM datamodeling.gold.FactSales;      