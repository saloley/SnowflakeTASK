USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

CREATE TABLE IF NOT EXISTS MART.mart_sales_snapshots (
    snapshot_date DATE,
    sale_date DATE,
    customer_id INTEGER,
    product_id INTEGER,
    product_name VARCHAR(255),
    category VARCHAR(100),
    total_quantity INTEGER,
    total_revenue DECIMAL(15,2),
    avg_price DECIMAL(10,2),
    order_count INTEGER
);

INSERT INTO MART.mart_sales_snapshots
SELECT 
    CURRENT_DATE() AS snapshot_date,
    sale_date,
    customer_id,
    product_id,
    product_name,
    category,
    total_quantity,
    total_revenue,
    avg_price,
    order_count
FROM MART.mart_sales
WHERE sale_date >= CURRENT_DATE() - 7;
