USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

CREATE OR REPLACE TABLE PROCESSED.test_backup AS
SELECT * FROM PROCESSED.stg_products;

SELECT COUNT(*) AS created FROM PROCESSED.test_backup;

DROP TABLE PROCESSED.test_backup;

UNDROP TABLE PROCESSED.test_backup;

SELECT COUNT(*) AS restored FROM PROCESSED.test_backup;

SELECT 'DDL UNDO DROP' AS status;









CREATE OR REPLACE TABLE PROCESSED.products_1h_ago
CLONE PROCESSED.stg_products AT (OFFSET => -3600);


CREATE OR REPLACE TABLE PROCESSED.products_5min_ago
CLONE PROCESSED.stg_products AT (OFFSET => -300);

SELECT 'DDL CLONE PAST 1h and 5min' AS status;








SELECT 
    'Original' AS version, 
    COUNT(*) AS rows 
FROM PROCESSED.stg_products
UNION ALL
SELECT 
    '1h ago' AS version, 
    COUNT(*) AS rows 
FROM PROCESSED.products_1h_ago
UNION ALL
SELECT 
    '5min ago' AS version, 
    COUNT(*) AS rows 
FROM PROCESSED.products_5min_ago;


INSERT INTO PROCESSED.stg_orders 
(order_id, customer_id, product_id, order_date, quantity, price, total_amount, status)
VALUES (99999, 999, 1, CURRENT_DATE(), 10, 100.00, 1000.00, 'TEST');

CALL SYSTEM$WAIT(5);


UPDATE PROCESSED.stg_orders 
SET quantity = 20, total_amount = 2000.00 
WHERE order_id = 99999;


SELECT 
    'CURRENT' AS state,
    order_id, 
    quantity, 
    total_amount 
FROM PROCESSED.stg_orders 
WHERE order_id = 99999;

SELECT 
    'PAST' AS state,
    order_id, 
    quantity, 
    total_amount 
FROM PROCESSED.stg_orders AT (OFFSET => -10)
WHERE order_id = 99999;

SELECT 'DML HISTORYCAl DATA' AS status;










SELECT COUNT(*) AS orders_before 
FROM PROCESSED.stg_orders 
WHERE order_date >= CURRENT_DATE() - 7;


DELETE FROM PROCESSED.stg_orders 
WHERE order_date >= CURRENT_DATE() - 7
  AND order_id != 99999;


SELECT COUNT(*) AS orders_after_delete 
FROM PROCESSED.stg_orders 
WHERE order_date >= CURRENT_DATE() - 7;


INSERT INTO PROCESSED.stg_orders
SELECT * 
FROM PROCESSED.stg_orders AT (OFFSET => -30)
WHERE order_date >= CURRENT_DATE() - 7
  AND order_id NOT IN (SELECT order_id FROM PROCESSED.stg_orders);


SELECT COUNT(*) AS orders_after_rollback 
FROM PROCESSED.stg_orders 
WHERE order_date >= CURRENT_DATE() - 7;

SELECT 'DML ROLLBACK' AS status;

DELETE FROM PROCESSED.stg_orders WHERE order_id = 99999;
DROP TABLE IF EXISTS PROCESSED.test_backup;
DROP TABLE IF EXISTS PROCESSED.products_1h_ago;
DROP TABLE IF EXISTS PROCESSED.products_5min_ago;