USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

COPY INTO RAW.raw_orders (order_id, customer_id, product_id, order_date, 
                          quantity, price, status, source_file)
FROM (
    SELECT 
        $1, $2, $3, $4, $5, $6, $7,
        METADATA$FILENAME
    FROM @DWH_DB.RAW.DATA_STAGE
)
PATTERN = '.*orders.*[.]csv'
FILE_FORMAT = DWH_DB.RAW.CSV_FORMAT
ON_ERROR = 'CONTINUE';

SELECT 'Orders loaded successfully' AS status, COUNT(*) AS rows_loaded FROM RAW.raw_orders;
