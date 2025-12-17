from airflow.decorators import dag, task, task_group
from airflow.datasets import Dataset
from datetime import datetime
import os
import pandas as pd
import re

DATA_FILE_PATH = "/opt/airflow/data/tiktok_google_play_reviews.csv"
PROCESSED_FILE_PATH = "/opt/airflow/data/processed_data.csv"

processed_dataset = Dataset(PROCESSED_FILE_PATH)

@task.sensor(poke_interval=10, timeout=600, mode="poke")
def file_sensor():
    return os.path.exists(DATA_FILE_PATH)

@task.branch()
def is_empty():
    if os.path.getsize(DATA_FILE_PATH) == 0:
        return "log_empty_file"
    else:
        return "process_group.replace_nulls"

@task
def log_empty_file():
    print("File is empty")

@task_group(group_id="process_group")
def process_group():

    @task
    def replace_nulls():
        df = pd.read_csv(DATA_FILE_PATH)
        df = df.fillna("-")
        df.to_csv(PROCESSED_FILE_PATH, index=False)
        print(f"Nulls replaced, total rows: {len(df)}")

    @task
    def sort_by_date():
        df = pd.read_csv(PROCESSED_FILE_PATH)
        if 'at' in df.columns:
            df['at'] = pd.to_datetime(df['at'])
            df = df.sort_values("at")
            df.to_csv(PROCESSED_FILE_PATH, index=False)
            print(f"Data sorted by date")
        else:
            print("Date column not found, skipping sort")

    @task(outlets=[processed_dataset])
    def clean_text():
        df = pd.read_csv(PROCESSED_FILE_PATH)
        if 'content' in df.columns:
            df["content"] = df["content"].apply(
                lambda x: re.sub(r"[^a-zA-Zа-яА-Я0-9 ,.!?-]", "", str(x))
            )
            df.to_csv(PROCESSED_FILE_PATH, index=False)
            print(f"Text cleaning done")
        else:
            print("Content column not found")

    replace_nulls() >> sort_by_date() >> clean_text()

@dag(
    dag_id="data_processing_dag",
    start_date=datetime(2020, 1, 1),
    schedule=None,
    catchup=False
)
def data_processing_dag():
    file_waited = file_sensor()
    branch = is_empty()
    empty_log = log_empty_file()
    processed = process_group()

    file_waited >> branch
    branch >> empty_log
    branch >> processed

dag_obj = data_processing_dag()