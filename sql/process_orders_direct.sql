USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

MERGE INTO PROCESSED.stg_orders AS target
USING (
    SELECT 
        TRY_CAST(order_id AS INTEGER) AS order_id,
        TRY_CAST(customer_id AS INTEGER) AS customer_id,
        TRY_CAST(product_id AS INTEGER) AS product_id,
        TRY_TO_DATE(order_date, 'YYYY-MM-DD') AS order_date,
        TRY_CAST(quantity AS INTEGER) AS quantity,
        TRY_CAST(price AS DECIMAL(10,2)) AS price,
        TRY_CAST(quantity AS INTEGER) * TRY_CAST(price AS DECIMAL(10,2)) AS total_amount,
        UPPER(TRIM(status)) AS status,
        CASE 
            WHEN TRY_CAST(order_id AS INTEGER) IS NULL 
              OR TRY_CAST(quantity AS INTEGER) <= 0 
              OR TRY_CAST(price AS DECIMAL(10,2)) <= 0 
            THEN FALSE 
            ELSE TRUE 
        END AS is_valid
    FROM RAW.stream_raw_orders
    WHERE METADATA$ACTION = 'INSERT'
      AND order_id IS NOT NULL
) AS source
ON target.order_id = source.order_id
WHEN MATCHED THEN
    UPDATE SET
        customer_id = source.customer_id,
        product_id = source.product_id,
        order_date = source.order_date,
        quantity = source.quantity,
        price = source.price,
        total_amount = source.total_amount,
        status = source.status,
        is_valid = source.is_valid,
        processed_at = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN
    INSERT (order_id, customer_id, product_id, order_date, quantity, 
            price, total_amount, status, is_valid, processed_at)
    VALUES (source.order_id, source.customer_id, source.product_id, 
            source.order_date, source.quantity, source.price, 
            source.total_amount, source.status, source.is_valid, 
            CURRENT_TIMESTAMP());

INSERT INTO AUDIT.audit_log (procedure_name, table_name, operation_type, 
                              rows_affected, execution_time)
SELECT 
    'process_orders_direct' AS procedure_name,
    'stg_orders' AS table_name,
    'MERGE' AS operation_type,
    COUNT(*) AS rows_affected,
    CURRENT_TIMESTAMP() AS execution_time
FROM RAW.stream_raw_orders 
WHERE METADATA$ACTION = 'INSERT';

SELECT 'Orders processed successfully' AS status;
