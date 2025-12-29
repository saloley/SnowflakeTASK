

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from airflow.operators.empty import EmptyOperator
from datetime import datetime,timedelta
import os


SNOWFLAKE_CONN_ID = 'snowflake_default'
SQL_DIR = '/opt/airflow/sql'

default_args = {
    'owner': 'data_engineer',
    'depends_on_past': False,
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=2),
}

def read_sql_file(filename):

    filepath = os.path.join(SQL_DIR, filename)
    with open(filepath, 'r') as f:
        return f.read()

with DAG(
    dag_id='dag_main_etl_pipeline',
    default_args=default_args,
    description='Main ETL pipeline: Stage1 -> Stage2 -> Stage3',
    schedule='0 */6 * * *', 
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=['snowflake', 'etl', 'pipeline', 'production'],
) as dag:


    start_pipeline = EmptyOperator(
        task_id='start_etl_pipeline',
    )

    check_connection = SQLExecuteQueryOperator(
        task_id='check_snowflake_connection',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('check_connection.sql'),
    )

    check_streams = SQLExecuteQueryOperator(
        task_id='check_streams_for_new_data',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('check_streams.sql'),
    )


    process_raw_to_stg_start = EmptyOperator(
        task_id='process_raw_to_stg_start',
    )

    process_orders_raw_to_stg = SQLExecuteQueryOperator(
        task_id='process_orders_raw_to_stg',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('process_orders_direct.sql'),
    )

    process_products_raw_to_stg = SQLExecuteQueryOperator(
        task_id='process_products_raw_to_stg',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('process_products_direct.sql'),
    )

    validate_processed_layer = SQLExecuteQueryOperator(
        task_id='validate_processed_layer',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('validate_processed_layer.sql'),
    )


    process_stg_to_mart_start = EmptyOperator(
        task_id='process_stg_to_mart_start',
    )

    build_sales_mart = SQLExecuteQueryOperator(
        task_id='build_sales_mart',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('build_mart_direct.sql'),
    )

    validate_mart_layer = SQLExecuteQueryOperator(
        task_id='validate_mart_layer',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('validate_mart_layer.sql'),
    )



    check_audit_logs = SQLExecuteQueryOperator(
        task_id='check_audit_logs',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('check_audit_logs.sql'),
    )

    log_pipeline_completion = SQLExecuteQueryOperator(
        task_id='log_pipeline_completion',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('log_pipeline_completion.sql'),
    )

    create_daily_snapshot = SQLExecuteQueryOperator(
        task_id='create_daily_snapshot',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('create_daily_snapshot.sql'),
    )

    end_pipeline = EmptyOperator(
        task_id='end_etl_pipeline',
    )


    start_pipeline >> check_connection >> check_streams >> process_raw_to_stg_start


    process_raw_to_stg_start >> [process_orders_raw_to_stg, process_products_raw_to_stg]
    [process_orders_raw_to_stg, process_products_raw_to_stg] >> validate_processed_layer


    validate_processed_layer >> process_stg_to_mart_start >> build_sales_mart
    build_sales_mart >> validate_mart_layer

    validate_mart_layer >> check_audit_logs >> log_pipeline_completion
    log_pipeline_completion >> create_daily_snapshot >> end_pipeline
