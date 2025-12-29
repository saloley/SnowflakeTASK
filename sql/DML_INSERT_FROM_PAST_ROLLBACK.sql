USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

SELECT 
    'INITIAL STATE' AS step,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_orders,
    SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders
FROM PROCESSED.stg_orders 
WHERE order_date >= CURRENT_DATE() - 7;


UPDATE PROCESSED.stg_orders 
SET status = 'CANCELLED' 
WHERE order_date >= CURRENT_DATE() - 7
  AND status = 'COMPLETED';

SELECT 
    'AFTER WRONG UPDATE' AS step,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_orders,
    SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders
FROM PROCESSED.stg_orders 
WHERE order_date >= CURRENT_DATE() - 7;


DELETE FROM PROCESSED.stg_orders 
WHERE order_date >= CURRENT_DATE() - 7
  AND status = 'CANCELLED';

SELECT 
    'AFTER DELETE' AS step,
    COUNT(*) AS remaining_orders
FROM PROCESSED.stg_orders 
WHERE order_date >= CURRENT_DATE() - 7;


INSERT INTO PROCESSED.stg_orders
SELECT * 
FROM PROCESSED.stg_orders AT (OFFSET => -30)
WHERE order_date >= CURRENT_DATE() - 7
  AND order_id NOT IN (
      SELECT order_id 
      FROM PROCESSED.stg_orders 
      WHERE order_date >= CURRENT_DATE() - 7
  );

SELECT 
    'AFTER ROLLBACK' AS step,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_orders,
    SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders
FROM PROCESSED.stg_orders 
WHERE order_date >= CURRENT_DATE() - 7;


SELECT 
    'CURRENT COUNT' AS comparison,
    COUNT(*) AS order_count
FROM PROCESSED.stg_orders 
WHERE order_date >= CURRENT_DATE() - 7
UNION ALL
SELECT 
    'PAST COUNT (30 sec ago)' AS comparison,
    COUNT(*) AS order_count
FROM PROCESSED.stg_orders AT (OFFSET => -30)
WHERE order_date >= CURRENT_DATE() - 7;
