from airflow.decorators import dag, task
from datetime import datetime, timedelta
import logging

from paths import SNOWFLAKE_CONN_ID, SQL_PATHS
from funcs import execute_sql_file

logger = logging.getLogger(__name__)

default_args = {
    'owner': 'data_engineer',
    'depends_on_past': False,
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=2),
}


@dag(
    dag_id='dag_main_etl_pipeline',
    default_args=default_args,
    description='Main ETL pipeline: RAW -> PROCESSED -> MART',
    schedule='0 */6 * * *', 
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=['snowflake', 'etl', 'pipeline', 'production'],
)
def main_pipeline_dag():

    @task
    def check_streams_for_data():

        logger.info('Checking streams for new data')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['check_streams']
        )
        
        logger.info(f'Streams checked: {len(result)} streams')
        return result
    

    @task
    def process_orders_raw_to_stg(streams_check):
        
        logger.info('Processing orders: RAW -> PROCESSED')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['process_orders']
        )
        
        logger.info('Orders processed successfully')
        return result
    
    @task
    def process_products_raw_to_stg(streams_check):

        logger.info('Processing products: RAW -> PROCESSED')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['process_products']
        )
        
        logger.info('Products processed successfully')
        return result
    
    @task
    def validate_processed_layer(orders_result, products_result):

        logger.info('Validating PROCESSED layer')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['validate_processed']
        )
        
        logger.info(f'Validation complete: {result}')
        return result
    

    @task
    def build_sales_mart(validation_result):

        logger.info('Building sales mart: PROCESSED -> MART')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['build_mart']
        )
        
        logger.info('Sales mart built successfully')
        return result
    
    @task
    def validate_mart_layer(mart_result):

        logger.info('Validating MART layer')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['validate_mart']
        )
        
        logger.info(f'Validation complete: {result}')
        return result
    

    @task
    def check_audit_logs(mart_validation):

        logger.info('Checking audit logs')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['check_audit']
        )
        
        logger.info(f'Audit logs reviewed: {len(result)} entries')
        return result
    
    @task
    def log_pipeline_completion(audit_check):

        logger.info('Logging pipeline completion')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['log_completion']
        )
        
        logger.info('Pipeline completion logged')
        return result
    
    @task
    def create_daily_snapshot(completion_log):

        logger.info('Creating daily snapshot')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['create_snapshot']
        )
        
        logger.info('Daily snapshot created')
        return "Pipeline completed successfully"
    

    streams_check = check_streams_for_data()
    

    orders_processed = process_orders_raw_to_stg(streams_check)
    products_processed = process_products_raw_to_stg(streams_check)
    
    processed_validation = validate_processed_layer(orders_processed, products_processed)
    

    mart_built = build_sales_mart(processed_validation)
    mart_validation = validate_mart_layer(mart_built)

    audit_check = check_audit_logs(mart_validation)
    completion = log_pipeline_completion(audit_check)
    snapshot = create_daily_snapshot(completion)


dag_instance = main_pipeline_dag()