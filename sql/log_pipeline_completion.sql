USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

INSERT INTO AUDIT.audit_log (procedure_name, table_name, operation_type, 
                             rows_affected, execution_time)
VALUES ('dag_main_etl_pipeline', 'ALL_LAYERS', 'PIPELINE_COMPLETE', 1, 
        CURRENT_TIMESTAMP());
