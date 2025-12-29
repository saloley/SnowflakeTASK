USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

COPY INTO RAW.raw_products (product_id, product_name, category, 
                            unit_price, is_active, source_file)
FROM (
    SELECT 
        $1, $2, $3, $4, $5,
        METADATA$FILENAME
    FROM @DWH_DB.RAW.DATA_STAGE
)
PATTERN = '.*products.*[.]csv'
FILE_FORMAT = DWH_DB.RAW.CSV_FORMAT
ON_ERROR = 'CONTINUE';

SELECT 'Products loaded successfully' AS status, COUNT(*) AS rows_loaded FROM RAW.raw_products;
