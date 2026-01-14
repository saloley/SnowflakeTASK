from airflow.providers.snowflake.hooks.snowflake import SnowflakeHook
from typing import List, Any
import logging

logger = logging.getLogger(__name__)


def execute_sql_file(conn_id: str, sql_file_path: str) -> Any:

    logger.info(f"Executing SQL file: {sql_file_path}")
    

    hook = SnowflakeHook(snowflake_conn_id = conn_id)
    

    with open(sql_file_path, 'r') as f:
        sql = f.read()
    
    result = hook.run(sql=sql, autocommit=True, handler=lambda cur: cur.fetchall())
    
    logger.info(f"SQL execution completed. Rows returned: {len(result) if result else 0}")
    
    return result