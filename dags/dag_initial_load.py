from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from airflow.operators.python import PythonOperator
from datetime import datetime,timedelta
import logging
import os


SNOWFLAKE_CONN_ID = 'snowflake_default'
SQL_DIR = '/opt/airflow/sql'

default_args = {
    'owner': 'data_engineer',
    'depends_on_past': False,
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 2,
    'retry_delay': timedelta(minutes=5),
}

def read_sql_file(filename):

    filepath = os.path.join(SQL_DIR, filename)
    with open(filepath, 'r') as f:
        return f.read()

with DAG(
    dag_id='dag_initial_load',
    default_args=default_args,
    description='Initial data load from CSV to Snowflake RAW layer',
    schedule=None, 
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=['snowflake', 'initial_load', 'raw'],
) as dag:


    check_connection = SQLExecuteQueryOperator(
        task_id='check_snowflake_connection',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('check_connection.sql'),
    )

  
    truncate_raw_tables = SQLExecuteQueryOperator(
        task_id='truncate_raw_tables',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('truncate_raw_tables.sql'),
    )

    upload_files_info = PythonOperator(
        task_id='upload_files_info',
        python_callable=lambda: logging.info(
            "Files should be uploaded to Snowflake stage using: "
            "PUT file:///opt/airflow/data/orders.csv @DWH_DB.RAW.DATA_STAGE; "
            "PUT file:///opt/airflow/data/products.csv @DWH_DB.RAW.DATA_STAGE;"
        )
    )

    load_orders = SQLExecuteQueryOperator(
        task_id='load_orders_from_stage',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('load_orders_direct.sql'),
    )

    load_products = SQLExecuteQueryOperator(
        task_id='load_products_from_stage',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('load_products_direct.sql'),
    )

    validate_raw_data = SQLExecuteQueryOperator(
        task_id='validate_raw_data',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('validate_raw_data.sql'),
    )

    log_success = SQLExecuteQueryOperator(
        task_id='log_initial_load_success',
        conn_id=SNOWFLAKE_CONN_ID,
        sql=read_sql_file('log_initial_load.sql'),
    )

    check_connection >> truncate_raw_tables >> upload_files_info
    upload_files_info >> [load_orders, load_products]
    [load_orders, load_products] >> validate_raw_data >> log_success
