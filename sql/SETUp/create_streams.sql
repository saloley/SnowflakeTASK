

CREATE OR REPLACE STREAM RAW.stream_raw_orders 
ON TABLE RAW.raw_orders;

CREATE OR REPLACE STREAM RAW.stream_raw_products 
ON TABLE RAW.raw_products;


CREATE OR REPLACE STREAM PROCESSED.stream_stg_orders 
ON TABLE PROCESSED.stg_orders;

CREATE OR REPLACE STREAM PROCESSED.stream_stg_products 
ON TABLE PROCESSED.stg_products;


SELECT 'SUCCESSFUL' AS STATUS;

SHOW STREAMS IN DATABASE DWH_DB;

SELECT * FROM RAW.stream_raw_orders;
SELECT * FROM RAW.stream_raw_products;
SELECT * FROM PROCESSED.stream_stg_orders;
SELECT * FROM PROCESSED.stream_stg_products;
