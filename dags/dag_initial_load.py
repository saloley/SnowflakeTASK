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
    'retries': 2,
    'retry_delay': timedelta(minutes=5),
}


@dag(
    dag_id='dag_initial_load',
    default_args=default_args,
    description='Initial data load from CSV to Snowflake RAW layer',
    schedule=None,  
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=['snowflake', 'initial_load', 'raw'],
)
def initial_load_dag():

    @task
    def upload_files_info():

        logger.info(
            "Files should be uploaded to Snowflake stage using SnowSQL: "
            "PUT file:///opt/airflow/data/orders.csv @DWH_DB.RAW.DATA_STAGE; "
            "PUT file:///opt/airflow/data/products.csv @DWH_DB.RAW.DATA_STAGE;"
        )
        return "Files upload instructions logged"
    
    @task
    def truncate_raw_tables():

        logger.info('Truncating RAW tables')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['truncate_raw']
        )
        
        logger.info('RAW tables truncated')
        return "RAW tables truncated"
    
    @task
    def load_orders_from_stage():

        logger.info('Loading orders from stage')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['load_orders_direct']
        )
        
        logger.info('Orders loaded successfully')
        return result
    
    @task
    def load_products_from_stage():

        logger.info('Loading products from stage')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['load_products_direct']
        )
        
        logger.info('Products loaded successfully')
        return result
    
    @task
    def validate_raw_data(orders_result, products_result):

        logger.info('Validating loaded data')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['validate_raw']
        )
        
        logger.info(f'Validation complete: {result}')
        return result
    
    @task
    def log_initial_load_success(validation_result):

        logger.info('Logging initial load to audit')
        
        result = execute_sql_file(
            conn_id=SNOWFLAKE_CONN_ID,
            sql_file_path=SQL_PATHS['log_initial_load']
        )
        
        logger.info('Initial load logged to audit')
        return "Initial load completed successfully"
    

    upload_info = upload_files_info()
    truncate = truncate_raw_tables()
    
    orders = load_orders_from_stage()
    products = load_products_from_stage()
    
    validation = validate_raw_data(orders, products)
    log_success = log_initial_load_success(validation)
    
 
    upload_info >> truncate >> [orders, products] >> validation >> log_success



dag_instance = initial_load_dag()