
USE DATABASE DWH_DB;
USE WAREHOUSE DWH_WH;

CREATE OR REPLACE PROCEDURE RAW.load_orders_from_stage(stage_path VARCHAR)
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
BEGIN
    COPY INTO RAW.raw_orders (order_id, customer_id, product_id, order_date, 
                              quantity, price, status, source_file)
    FROM (
        SELECT 
            $1, $2, $3, $4, $5, $6, $7,
            METADATA$FILENAME
        FROM @DWH_DB.RAW.DATA_STAGE
    )
    PATTERN = '.*orders.*[.]csv'
    FILE_FORMAT = DWH_DB.RAW.CSV_FORMAT
    ON_ERROR = 'CONTINUE';
    
    RETURN 'Orders loaded from stage successfully';
END;
$$;

CREATE OR REPLACE PROCEDURE RAW.load_products_from_stage(stage_path VARCHAR)
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
BEGIN
    COPY INTO RAW.raw_products (product_id, product_name, category, 
                                unit_price, is_active, source_file)
    FROM (
        SELECT 
            $1, $2, $3, $4, $5,
            METADATA$FILENAME
        FROM @DWH_DB.RAW.DATA_STAGE
    )
    PATTERN = '.*products.*[.]csv'
    FILE_FORMAT = DWH_DB.RAW.CSV_FORMAT
    ON_ERROR = 'CONTINUE';
    
    RETURN 'Products loaded from stage successfully';
END;
$$;


CREATE OR REPLACE PROCEDURE PROCESSED.process_raw_orders()
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    rows_affected INTEGER DEFAULT 0;
BEGIN

    MERGE INTO PROCESSED.stg_orders AS target
    USING (
        SELECT 
            TRY_CAST(order_id AS INTEGER) AS order_id,
            TRY_CAST(customer_id AS INTEGER) AS customer_id,
            TRY_CAST(product_id AS INTEGER) AS product_id,
            TRY_TO_DATE(order_date, 'YYYY-MM-DD') AS order_date,
            TRY_CAST(quantity AS INTEGER) AS quantity,
            TRY_CAST(price AS DECIMAL(10,2)) AS price,
            TRY_CAST(quantity AS INTEGER) * TRY_CAST(price AS DECIMAL(10,2)) AS total_amount,
            UPPER(TRIM(status)) AS status,
            CASE 
                WHEN TRY_CAST(order_id AS INTEGER) IS NULL 
                  OR TRY_CAST(quantity AS INTEGER) <= 0 
                  OR TRY_CAST(price AS DECIMAL(10,2)) <= 0 
                THEN FALSE 
                ELSE TRUE 
            END AS is_valid
        FROM RAW.stream_raw_orders
        WHERE METADATA$ACTION = 'INSERT'
          AND order_id IS NOT NULL
    ) AS source
    ON target.order_id = source.order_id
    WHEN MATCHED THEN
        UPDATE SET
            customer_id = source.customer_id,
            product_id = source.product_id,
            order_date = source.order_date,
            quantity = source.quantity,
            price = source.price,
            total_amount = source.total_amount,
            status = source.status,
            is_valid = source.is_valid,
            processed_at = CURRENT_TIMESTAMP()
    WHEN NOT MATCHED THEN
        INSERT (order_id, customer_id, product_id, order_date, quantity, 
                price, total_amount, status, is_valid, processed_at)
        VALUES (source.order_id, source.customer_id, source.product_id, 
                source.order_date, source.quantity, source.price, 
                source.total_amount, source.status, source.is_valid, 
                CURRENT_TIMESTAMP());
    
    rows_affected := SQLROWCOUNT;
    

    INSERT INTO AUDIT.audit_log (procedure_name, table_name, operation_type, 
                                  rows_affected, execution_time)
    VALUES ('process_raw_orders', 'stg_orders', 'MERGE', rows_affected, CURRENT_TIMESTAMP());
    
    RETURN 'Processed ' || rows_affected || ' orders from RAW to PROCESSED';
END;
$$;


CREATE OR REPLACE PROCEDURE PROCESSED.process_raw_products()
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    rows_affected INTEGER DEFAULT 0;
BEGIN

    MERGE INTO PROCESSED.stg_products AS target
    USING (
        SELECT 
            TRY_CAST(product_id AS INTEGER) AS product_id,
            TRIM(product_name) AS product_name,
            UPPER(TRIM(category)) AS category,
            TRY_CAST(unit_price AS DECIMAL(10,2)) AS unit_price,
            CASE WHEN UPPER(TRIM(is_active)) = 'TRUE' THEN TRUE ELSE FALSE END AS is_active
        FROM RAW.stream_raw_products
        WHERE METADATA$ACTION = 'INSERT'
          AND product_id IS NOT NULL
    ) AS source
    ON target.product_id = source.product_id
    WHEN MATCHED THEN
        UPDATE SET
            product_name = source.product_name,
            category = source.category,
            unit_price = source.unit_price,
            is_active = source.is_active,
            processed_at = CURRENT_TIMESTAMP()
    WHEN NOT MATCHED THEN
        INSERT (product_id, product_name, category, unit_price, is_active, processed_at)
        VALUES (source.product_id, source.product_name, source.category, 
                source.unit_price, source.is_active, CURRENT_TIMESTAMP());
    
    rows_affected := SQLROWCOUNT;
    

    INSERT INTO AUDIT.audit_log (procedure_name, table_name, operation_type, 
                                  rows_affected, execution_time)
    VALUES ('process_raw_products', 'stg_products', 'MERGE', rows_affected, CURRENT_TIMESTAMP());
    
    RETURN 'Processed ' || rows_affected || ' products from RAW to PROCESSED';
END;
$$;

CREATE OR REPLACE PROCEDURE MART.build_sales_mart()
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    rows_affected INTEGER DEFAULT 0;
BEGIN

    MERGE INTO MART.mart_sales AS target
    USING (
        SELECT 
            o.order_date AS sale_date,
            o.customer_id,
            o.product_id,
            p.product_name,
            p.category,
            SUM(o.quantity) AS total_quantity,
            SUM(o.total_amount) AS total_revenue,
            AVG(o.price) AS avg_price,
            COUNT(o.order_id) AS order_count
        FROM PROCESSED.stream_stg_orders o
        INNER JOIN PROCESSED.stg_products p ON o.product_id = p.product_id
        WHERE o.is_valid = TRUE 
          AND METADATA$ACTION = 'INSERT'
        GROUP BY o.order_date, o.customer_id, o.product_id, 
                 p.product_name, p.category
    ) AS source
    ON target.sale_date = source.sale_date 
       AND target.customer_id = source.customer_id 
       AND target.product_id = source.product_id
    WHEN MATCHED THEN
        UPDATE SET
            product_name = source.product_name,
            category = source.category,
            total_quantity = target.total_quantity + source.total_quantity,
            total_revenue = target.total_revenue + source.total_revenue,
            avg_price = source.avg_price,
            order_count = target.order_count + source.order_count,
            updated_at = CURRENT_TIMESTAMP()
    WHEN NOT MATCHED THEN
        INSERT (sale_date, customer_id, product_id, product_name, category,
                total_quantity, total_revenue, avg_price, order_count, 
                created_at, updated_at)
        VALUES (source.sale_date, source.customer_id, source.product_id, 
                source.product_name, source.category, source.total_quantity,
                source.total_revenue, source.avg_price, source.order_count,
                CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP());
    
    rows_affected := SQLROWCOUNT;
    

    INSERT INTO AUDIT.audit_log (procedure_name, table_name, operation_type, 
                                  rows_affected, execution_time)
    VALUES ('build_sales_mart', 'mart_sales', 'MERGE', rows_affected, CURRENT_TIMESTAMP());
    
    RETURN 'Built sales mart with ' || rows_affected || ' records';
END;
$$;

SELECT 'All stored procedures created successfully!' AS STATUS;


SHOW PROCEDURES IN DATABASE DWH_DB;