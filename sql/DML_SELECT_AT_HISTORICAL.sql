USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

INSERT INTO PROCESSED.stg_orders 
(order_id, customer_id, product_id, order_date, quantity, price, total_amount, status, is_valid)
VALUES (99999, 999, 1, CURRENT_DATE(), 10, 100.00, 1000.00, 'TEST', TRUE);

SELECT 'TEST ORDER quantity = 10' AS step_1;


SELECT CURRENT_TIMESTAMP() AS insertion_time;


CALL SYSTEM$WAIT(5);

UPDATE PROCESSED.stg_orders 
SET quantity = 20, total_amount = 2000.00 
WHERE order_id = 99999;

SELECT 'TEST ORDER UPDATE quantity = 20' AS step_2;

SELECT 
    'CURRENT STATE' AS state,
    order_id, 
    quantity, 
    total_amount,
    processed_at
FROM PROCESSED.stg_orders 
WHERE order_id = 99999;

SELECT 
    'PAST STATE (10 seconds ago)' AS state,
    order_id, 
    quantity, 
    total_amount,
    processed_at
FROM PROCESSED.stg_orders AT (OFFSET => -10)
WHERE order_id = 99999;

SELECT 
    'BEFORE UPDATE' AS moment,
    quantity AS qty,
    total_amount AS amount
FROM PROCESSED.stg_orders AT (OFFSET => -10)
WHERE order_id = 99999
UNION ALL
SELECT 
    'AFTER UPDATE' AS moment,
    quantity AS qty,
    total_amount AS amount
FROM PROCESSED.stg_orders
WHERE order_id = 99999;

DELETE FROM PROCESSED.stg_orders WHERE order_id = 99999;

