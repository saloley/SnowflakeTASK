USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;


CREATE OR REPLACE TABLE PROCESSED.products_1h_ago
CLONE PROCESSED.stg_products AT (OFFSET => -3600);

SELECT 
    'Cloned from 1 hour ago' AS description,
    COUNT(*) AS row_count 
FROM PROCESSED.products_1h_ago;

CREATE OR REPLACE TABLE PROCESSED.products_5min_ago
CLONE PROCESSED.stg_products AT (OFFSET => -300);

SELECT 
    'Cloned from 5 minutes ago' AS description,
    COUNT(*) AS row_count 
FROM PROCESSED.products_5min_ago;

CREATE OR REPLACE TABLE PROCESSED.products_timestamp
CLONE PROCESSED.stg_products 
AT (TIMESTAMP => DATEADD(minute, -10, CURRENT_TIMESTAMP()));

SELECT 
    'Cloned from specific timestamp' AS description,
    COUNT(*) AS row_count 
FROM PROCESSED.products_timestamp;


SELECT 
    'Original (current)' AS version, 
    COUNT(*) AS row_count 
FROM PROCESSED.stg_products
UNION ALL
SELECT 
    'Clone: 1 hour ago' AS version, 
    COUNT(*) AS row_count 
FROM PROCESSED.products_1h_ago
UNION ALL
SELECT 
    'Clone: 5 min ago' AS version, 
    COUNT(*) AS row_count 
FROM PROCESSED.products_5min_ago
UNION ALL
SELECT 
    'Clone: 10 min ago (timestamp)' AS version, 
    COUNT(*) AS row_count 
FROM PROCESSED.products_timestamp;


DROP TABLE IF EXISTS PROCESSED.products_1h_ago;
DROP TABLE IF EXISTS PROCESSED.products_5min_ago;
DROP TABLE IF EXISTS PROCESSED.products_timestamp;


