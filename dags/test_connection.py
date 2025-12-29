from datetime import datetime
from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator

with DAG(
    dag_id = "test_snowflake_connection",
    start_date=datetime(2025,1,1),
    schedule=None,
    catchup=False
):

    test_conn = SQLExecuteQueryOperator(
        task_id="test_snowflake_conn",
        conn_id="snowflake_default",
        sql="SELECT CURRENT_VERSION(), CURRENT_USER(), CURRENT_ROLE();"
    )
