USE DATABASE DWH_DB;
USE SCHEMA MART;
USE WAREHOUSE DWH_WH;


CREATE OR REPLACE TABLE MART.user_customer_mapping (
    snowflake_user VARCHAR(255) NOT NULL,
    customer_id INTEGER NOT NULL,
    access_level VARCHAR(50) DEFAULT 'USER',
    CONSTRAINT pk_user_customer_mapping PRIMARY KEY (snowflake_user, customer_id)
);


INSERT INTO MART.user_customer_mapping VALUES ('ADMIN', -1, 'ADMIN');
INSERT INTO MART.user_customer_mapping VALUES ('USER1', 101, 'USER');
INSERT INTO MART.user_customer_mapping VALUES ('USER1', 102, 'USER');
INSERT INTO MART.user_customer_mapping VALUES ('USER2', 103, 'USER');


CREATE OR REPLACE ROW ACCESS POLICY MART.sales_access_policy
AS (customer_id INTEGER) RETURNS BOOLEAN ->

    CURRENT_USER() IN (
        SELECT snowflake_user 
        FROM MART.user_customer_mapping 
        WHERE access_level = 'ADMIN'
    )
    OR

    customer_id IN (
        SELECT customer_id 
        FROM MART.user_customer_mapping 
        WHERE snowflake_user = CURRENT_USER()
    );


ALTER TABLE MART.mart_sales 
ADD ROW ACCESS POLICY MART.sales_access_policy ON (customer_id);


CREATE OR REPLACE SECURE VIEW MART.vw_sales_secure
AS
SELECT 
    sale_date,
    customer_id,
    product_id,
    product_name,
    category,
    total_quantity,
    total_revenue,
    avg_price,
    order_count,
    created_at,
    updated_at
FROM MART.mart_sales;


CREATE OR REPLACE SECURE VIEW MART.vw_sales_summary
AS
SELECT 
    category,
    DATE_TRUNC('MONTH', sale_date) AS sale_month,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(total_quantity) AS total_quantity_sold,
    SUM(total_revenue) AS total_revenue,
    AVG(avg_price) AS avg_product_price,
    SUM(order_count) AS total_orders
FROM MART.mart_sales
GROUP BY category, DATE_TRUNC('MONTH', sale_date);


SELECT 'Secure views and RLS policy created successfully!' AS STATUS;


SHOW ROW ACCESS POLICIES IN SCHEMA MART;


DESCRIBE TABLE MART.mart_sales;

-- Примеры запросов для проверки RLS:
-- (выполнить под разными пользователями)

-- Как ADMIN (видит всё)
-- SELECT * FROM MART.vw_sales_secure;

-- Как USER1 (видит только customer_id 101, 102)
-- SELECT * FROM MART.vw_sales_secure;

-- Как USER2 (видит только customer_id 103)
-- SELECT * FROM MART.vw_sales_secure;

-- Проверка summary view (тоже с RLS)
-- SELECT * FROM MART.vw_sales_summary;
