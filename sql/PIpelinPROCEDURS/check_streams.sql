USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

SELECT 
    'raw_orders_stream' AS stream_name,
    COUNT(*) AS pending_records
FROM RAW.stream_raw_orders
UNION ALL
SELECT 
    'raw_products_stream' AS stream_name,
    COUNT(*) AS pending_records
FROM RAW.stream_raw_products
UNION ALL
SELECT 
    'stg_orders_stream' AS stream_name,
    COUNT(*) AS pending_records
FROM PROCESSED.stream_stg_orders
UNION ALL
SELECT 
    'stg_products_stream' AS stream_name,
    COUNT(*) AS pending_records
FROM PROCESSED.stream_stg_products;
