USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

MERGE INTO PROCESSED.stg_products AS target
USING (
    SELECT 
        TRY_CAST(product_id AS INTEGER) AS product_id,
        TRIM(product_name) AS product_name,
        UPPER(TRIM(category)) AS category,
        TRY_CAST(unit_price AS DECIMAL(10,2)) AS unit_price,
        CASE WHEN UPPER(TRIM(is_active)) = 'TRUE' THEN TRUE ELSE FALSE END AS is_active
    FROM RAW.stream_raw_products
    WHERE METADATA$ACTION = 'INSERT'
      AND product_id IS NOT NULL
) AS source
ON target.product_id = source.product_id
WHEN MATCHED THEN
    UPDATE SET
        product_name = source.product_name,
        category = source.category,
        unit_price = source.unit_price,
        is_active = source.is_active,
        processed_at = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN
    INSERT (product_id, product_name, category, unit_price, is_active, processed_at)
    VALUES (source.product_id, source.product_name, source.category, 
            source.unit_price, source.is_active, CURRENT_TIMESTAMP());

INSERT INTO AUDIT.audit_log (procedure_name, table_name, operation_type, 
                              rows_affected, execution_time)
SELECT 
    'process_products_direct' AS procedure_name,
    'stg_products' AS table_name,
    'MERGE' AS operation_type,
    COUNT(*) AS rows_affected,
    CURRENT_TIMESTAMP() AS execution_time
FROM RAW.stream_raw_products 
WHERE METADATA$ACTION = 'INSERT';

SELECT 'Products processed successfully' AS status;
