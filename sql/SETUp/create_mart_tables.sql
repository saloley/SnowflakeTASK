USE DATABASE DWH_DB;
USE SCHEMA MART;
USE WAREHOUSE DWH_WH;


CREATE OR REPLACE TABLE MART.mart_sales (
    sale_date DATE NOT NULL,
    customer_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    product_name VARCHAR(255),
    category VARCHAR(100),
    total_quantity INTEGER NOT NULL,
    total_revenue DECIMAL(15,2) NOT NULL,
    avg_price DECIMAL(10,2),
    order_count INTEGER NOT NULL,
    created_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    updated_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    CONSTRAINT pk_mart_sales PRIMARY KEY (sale_date, customer_id, product_id)
);

SELECT 'SUCCESSFUL' AS STATUS;

