USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

SELECT 'RAW.raw_orders' AS table_name, COUNT(*) AS row_count 
FROM RAW.raw_orders
UNION ALL
SELECT 'RAW.raw_products' AS table_name, COUNT(*) AS row_count 
FROM RAW.raw_products;
