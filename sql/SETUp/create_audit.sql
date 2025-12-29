USE DATABASE DWH_DB;
USE SCHEMA AUDIT;
USE WAREHOUSE DWH_WH;


CREATE OR REPLACE TABLE AUDIT.audit_log (
    log_id INTEGER AUTOINCREMENT,
    procedure_name VARCHAR(255) NOT NULL,
    table_name VARCHAR(255) NOT NULL,
    operation_type VARCHAR(50) NOT NULL,
    rows_affected INTEGER NOT NULL,
    execution_time TIMESTAMP_NTZ NOT NULL,
    error_message VARCHAR(1000),
    CONSTRAINT pk_audit_log PRIMARY KEY (log_id)
);


SELECT 'Audit table created successfully!' AS STATUS;


DESCRIBE TABLE AUDIT.audit_log;


SELECT * FROM AUDIT.audit_log ORDER BY execution_time DESC LIMIT 10;
