USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

INSERT INTO AUDIT.audit_log (procedure_name, table_name, operation_type, 
                             rows_affected, execution_time)
SELECT 
    'dag_initial_load' AS procedure_name,
    'RAW.raw_orders' AS table_name,
    'INITIAL_LOAD' AS operation_type,
    COUNT(*) AS rows_affected,
    CURRENT_TIMESTAMP() AS execution_time
FROM RAW.raw_orders;

INSERT INTO AUDIT.audit_log (procedure_name, table_name, operation_type, 
                             rows_affected, execution_time)
SELECT 
    'dag_initial_load' AS procedure_name,
    'RAW.raw_products' AS table_name,
    'INITIAL_LOAD' AS operation_type,
    COUNT(*) AS rows_affected,
    CURRENT_TIMESTAMP() AS execution_time
FROM RAW.raw_products;
