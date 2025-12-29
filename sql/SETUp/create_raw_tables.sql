USE DATABASE DWH_DB;
USE SCHEMA RAW;
USE WAREHOUSE DWH_WH;


CREATE OR REPLACE TABLE RAW.raw_orders (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    product_id VARCHAR(50),
    order_date VARCHAR(50),
    quantity VARCHAR(50),
    price VARCHAR(50),
    status VARCHAR(50),
    loaded_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    source_file VARCHAR(255)
);


CREATE OR REPLACE TABLE RAW.raw_products (
    product_id VARCHAR(50),
    product_name VARCHAR(255),
    category VARCHAR(100),
    unit_price VARCHAR(50),
    is_active VARCHAR(10),
    loaded_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    source_file VARCHAR(255)
);
