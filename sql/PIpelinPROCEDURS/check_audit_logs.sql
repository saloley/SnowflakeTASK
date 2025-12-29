USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

SELECT 
    log_id,
    procedure_name,
    table_name,
    operation_type,
    rows_affected,
    execution_time
FROM AUDIT.audit_log
ORDER BY execution_time DESC
LIMIT 10;
