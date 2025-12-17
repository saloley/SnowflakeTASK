from airflow.decorators import dag, task
from airflow.datasets import Dataset
from datetime import datetime
import pandas as pd
from pymongo import MongoClient

PROCESSED_FILE_PATH = "/opt/airflow/data/processed_data.csv"
processed_dataset = Dataset(PROCESSED_FILE_PATH)

@task
def connect_and_load_to_mongodb():
    client = MongoClient("mongodb://root:root@mongodb:27017/")
    db = client["airflow_data"]
    collection = db["processed_comments"]

    df = pd.read_csv(PROCESSED_FILE_PATH)
    collection.delete_many({})
    records = df.to_dict("records")

    for record in records:
        if 'at' in record and pd.notna(record['at']):
            try:
                record['at'] = pd.to_datetime(record['at']).to_pydatetime()
            except:
                pass
        
        if 'score' in record:
            try:
                record['score'] = int(record['score']) if record['score'] != '-' else None
            except:
                pass

    if records:
        result = collection.insert_many(records)
        print(f"Inserted {len(result.inserted_ids)} records")

    client.close()
    return len(records)

@dag(
    dag_id="load_to_mongodb_dag",
    start_date=datetime(2020, 1, 1),
    schedule=[processed_dataset],
    catchup=False
)
def load_to_mongodb_dag():
    connect_and_load_to_mongodb()

dag_obj = load_to_mongodb_dag()