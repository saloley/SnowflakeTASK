
SNOWFLAKE_CONN_ID = 'snowflake_default'


SQL_DIR = '/opt/airflow/sql'


SQL_PATHS = {

    'truncate_raw': f'{SQL_DIR}/truncate_raw_tables.sql',
    'load_orders_direct': f'{SQL_DIR}/load_orders_direct.sql',
    'load_products_direct': f'{SQL_DIR}/load_products_direct.sql',
    'validate_raw': f'{SQL_DIR}/validate_raw_data.sql',
    'log_initial_load': f'{SQL_DIR}/log_initial_load.sql',
    

    'check_streams': f'{SQL_DIR}/check_streams.sql',
    'process_orders': f'{SQL_DIR}/process_orders_direct.sql',
    'process_products': f'{SQL_DIR}/process_products_direct.sql',
    'validate_processed': f'{SQL_DIR}/validate_processed_layer.sql',
    'build_mart': f'{SQL_DIR}/build_mart_direct.sql',
    'validate_mart': f'{SQL_DIR}/validate_mart_layer.sql',
    'check_audit': f'{SQL_DIR}/check_audit_logs.sql',
    'log_completion': f'{SQL_DIR}/log_pipeline_completion.sql',
    'create_snapshot': f'{SQL_DIR}/create_daily_snapshot.sql',
}