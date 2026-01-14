

CREATE OR REPLACE TABLE PROCESSED.test_backup AS
SELECT * FROM PROCESSED.stg_products;


SELECT COUNT(*) AS rows_created FROM PROCESSED.test_backup;


DROP TABLE PROCESSED.test_backup;


UNDROP TABLE PROCESSED.test_backup;


SELECT COUNT(*) AS rows_restored FROM PROCESSED.test_backup;


DROP TABLE IF EXISTS PROCESSED.test_backup;