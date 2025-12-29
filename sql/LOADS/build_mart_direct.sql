USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

MERGE INTO MART.mart_sales AS target
USING (
    SELECT 
        o.order_date AS sale_date,
        o.customer_id,
        o.product_id,
        p.product_name,
        p.category,
        SUM(o.quantity) AS total_quantity,
        SUM(o.total_amount) AS total_revenue,
        AVG(o.price) AS avg_price,
        COUNT(o.order_id) AS order_count
    FROM PROCESSED.stream_stg_orders o
    INNER JOIN PROCESSED.stg_products p ON o.product_id = p.product_id
    WHERE o.is_valid = TRUE 
      AND METADATA$ACTION = 'INSERT'
    GROUP BY o.order_date, o.customer_id, o.product_id, 
             p.product_name, p.category
) AS source
ON target.sale_date = source.sale_date 
   AND target.customer_id = source.customer_id 
   AND target.product_id = source.product_id
WHEN MATCHED THEN
    UPDATE SET
        product_name = source.product_name,
        category = source.category,
        total_quantity = target.total_quantity + source.total_quantity,
        total_revenue = target.total_revenue + source.total_revenue,
        avg_price = source.avg_price,
        order_count = target.order_count + source.order_count,
        updated_at = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN
    INSERT (sale_date, customer_id, product_id, product_name, category,
            total_quantity, total_revenue, avg_price, order_count, 
            created_at, updated_at)
    VALUES (source.sale_date, source.customer_id, source.product_id, 
            source.product_name, source.category, source.total_quantity,
            source.total_revenue, source.avg_price, source.order_count,
            CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP());

INSERT INTO AUDIT.audit_log (procedure_name, table_name, operation_type, 
                              rows_affected, execution_time)
SELECT 
    'build_mart_direct' AS procedure_name,
    'mart_sales' AS table_name,
    'MERGE' AS operation_type,
    COUNT(*) AS rows_affected,
    CURRENT_TIMESTAMP() AS execution_time
FROM PROCESSED.stream_stg_orders 
WHERE METADATA$ACTION = 'INSERT';

SELECT 'Sales mart built successfully' AS status;
