from __future__ import annotations
from datetime import datetime
from airflow.sdk import DAG
from airflow.providers.standard.operators.bash import BashOperator

with DAG(
    dag_id="test_minimal_airflow3",
    start_date=datetime(2025, 1, 1),
    schedule="@once",
    catchup=False,
) as dag:

    t1 = BashOperator(
        task_id="say_hello",
        bash_command='echo "Hello from Airflow 3.1.5!"'
    )
