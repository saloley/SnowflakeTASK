USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

SELECT 
    'stg_orders' AS table_name,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN is_valid = TRUE THEN 1 ELSE 0 END) AS valid_rows,
    SUM(CASE WHEN is_valid = FALSE THEN 1 ELSE 0 END) AS invalid_rows
FROM PROCESSED.stg_orders
UNION ALL
SELECT 
    'stg_products' AS table_name,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN is_active = TRUE THEN 1 ELSE 0 END) AS active_products,
    SUM(CASE WHEN is_active = FALSE THEN 1 ELSE 0 END) AS inactive_products
FROM PROCESSED.stg_products;
