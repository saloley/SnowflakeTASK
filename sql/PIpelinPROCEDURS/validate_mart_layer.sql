USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

SELECT 
    'mart_sales' AS table_name,
    COUNT(*) AS total_records,
    SUM(total_quantity) AS total_quantity_sold,
    SUM(total_revenue) AS total_revenue,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT product_id) AS unique_products,
    MIN(sale_date) AS earliest_sale,
    MAX(sale_date) AS latest_sale
FROM MART.mart_sales;
