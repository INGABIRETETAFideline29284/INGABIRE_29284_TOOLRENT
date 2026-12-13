/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SET SERVEROUTPUT ON;

BEGIN
    FOR t IN (SELECT table_name
              FROM   user_tables
              WHERE  table_name IN ('CLN_CUSTOMERS', 'CLN_INVENTORY',
                                    'CLN_ORDERS', 'CLN_MAINTENANCE_LOGS',
                                    'CLN_SUPPORT_TICKETS', 'CLEANING_LOG'))
    LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' PURGE';
    END LOOP;
END;
/

CREATE TABLE cleaning_log (
    step_no       NUMBER(2),
    step_name     VARCHAR2(60),
    table_name    VARCHAR2(30),
    rows_changed  NUMBER,
    logged_at     TIMESTAMP DEFAULT SYSTIMESTAMP
) TABLESPACE toolrent_data;

CREATE TABLE cln_customers (
    customer_id NUMBER(10,0),
    full_name   VARCHAR2(100 CHAR),
    email       VARCHAR2(254 CHAR),
    phone       VARCHAR2(30 CHAR),
    join_date   DATE
) TABLESPACE toolrent_data;

CREATE TABLE cln_inventory (
    equipment_id     NUMBER(10,0),
    product_name     VARCHAR2(100 CHAR),
    category         VARCHAR2(30 CHAR),
    availability     NUMBER(6,0),
    last_maintenance TIMESTAMP
) TABLESPACE toolrent_data;

CREATE TABLE cln_orders (
    order_id             NUMBER(10,0),
    customer_id          NUMBER(10,0),
    equipment_id         NUMBER(10,0),
    order_date           TIMESTAMP,
    return_date          TIMESTAMP,
    total_amount         NUMBER(12,2),
    rental_duration_days NUMBER(5,0)
) TABLESPACE toolrent_data;

CREATE TABLE cln_maintenance_logs (
    maintenance_id   NUMBER(10,0),
    equipment_id     NUMBER(10,0),
    maintenance_date TIMESTAMP,
    notes            VARCHAR2(500 CHAR),
    maintenance_cost NUMBER(12,2),
    next_due_date    DATE
) TABLESPACE toolrent_data;

CREATE TABLE cln_support_tickets (
    ticket_id             NUMBER(10,0),
    customer_id           NUMBER(10,0),
    ticket_date           TIMESTAMP,
    status                VARCHAR2(20 CHAR),
    priority_level        VARCHAR2(10 CHAR),
    resolution_time_hours NUMBER(6,0)
) TABLESPACE toolrent_data;


DECLARE
    v_rows  NUMBER;

    PROCEDURE log_step (p_no NUMBER, p_name VARCHAR2,
                        p_table VARCHAR2, p_rows NUMBER) IS
    BEGIN
        INSERT INTO cleaning_log (step_no, step_name, table_name, rows_changed)
        VALUES (p_no, p_name, p_table, p_rows);
        DBMS_OUTPUT.PUT_LINE(RPAD('Step ' || p_no || ' ' || p_name, 45)
                             || RPAD(p_table, 22) || p_rows);
    END log_step;
BEGIN
    DBMS_OUTPUT.PUT_LINE('---------------- ToolRent data cleaning ----------------');

    /* Step 1 - trim spaces (only rows that really had extra spaces) */
    UPDATE stg_customers
    SET    id = TRIM(id), full_name = TRIM(full_name), email = TRIM(email),
           phone = TRIM(phone), join_date = TRIM(join_date)
    WHERE  id <> TRIM(id) OR full_name <> TRIM(full_name)
       OR  email <> TRIM(email) OR phone <> TRIM(phone)
       OR  join_date <> TRIM(join_date);
    log_step(1, 'Trim spaces', 'STG_CUSTOMERS', SQL%ROWCOUNT);

    UPDATE stg_inventory
    SET    id = TRIM(id), product_name = TRIM(product_name),
           category = TRIM(category), availability = TRIM(availability),
           last_maintenance = TRIM(last_maintenance)
    WHERE  id <> TRIM(id) OR product_name <> TRIM(product_name)
       OR  category <> TRIM(category) OR availability <> TRIM(availability)
       OR  last_maintenance <> TRIM(last_maintenance);
    log_step(1, 'Trim spaces', 'STG_INVENTORY', SQL%ROWCOUNT);

    UPDATE stg_orders
    SET    id = TRIM(id), customer_id = TRIM(customer_id),
           equipment_id = TRIM(equipment_id), order_date = TRIM(order_date),
           return_date = TRIM(return_date), total_amount = TRIM(total_amount),
           rental_duration_days = TRIM(rental_duration_days)
    WHERE  id <> TRIM(id) OR customer_id <> TRIM(customer_id)
       OR  equipment_id <> TRIM(equipment_id) OR order_date <> TRIM(order_date)
       OR  return_date <> TRIM(return_date) OR total_amount <> TRIM(total_amount)
       OR  rental_duration_days <> TRIM(rental_duration_days);
    log_step(1, 'Trim spaces', 'STG_ORDERS', SQL%ROWCOUNT);

    UPDATE stg_maintenance_logs
    SET    id = TRIM(id), equipment_id = TRIM(equipment_id),
           maintenance_date = TRIM(maintenance_date), notes = TRIM(notes),
           maintenance_cost = TRIM(maintenance_cost),
           next_due_date = TRIM(next_due_date)
    WHERE  id <> TRIM(id) OR equipment_id <> TRIM(equipment_id)
       OR  maintenance_date <> TRIM(maintenance_date) OR notes <> TRIM(notes)
       OR  maintenance_cost <> TRIM(maintenance_cost)
       OR  next_due_date <> TRIM(next_due_date);
    log_step(1, 'Trim spaces', 'STG_MAINTENANCE_LOGS', SQL%ROWCOUNT);

    UPDATE stg_support_tickets
    SET    id = TRIM(id), customer_id = TRIM(customer_id),
           ticket_date = TRIM(ticket_date), status = TRIM(status),
           priority_level = TRIM(priority_level),
           resolution_time_hours = TRIM(resolution_time_hours)
    WHERE  id <> TRIM(id) OR customer_id <> TRIM(customer_id)
       OR  ticket_date <> TRIM(ticket_date) OR status <> TRIM(status)
       OR  priority_level <> TRIM(priority_level)
       OR  resolution_time_hours <> TRIM(resolution_time_hours);
    log_step(1, 'Trim spaces', 'STG_SUPPORT_TICKETS', SQL%ROWCOUNT);

    /* Step 2 - merge spelling variants into the one allowed spelling */
    UPDATE stg_inventory
    SET    category = CASE REPLACE(REPLACE(UPPER(category), '-', ''), ' ', '')
                          WHEN 'CAMPING'     THEN 'Camping'
                          WHEN 'CLIMBING'    THEN 'Climbing'
                          WHEN 'WATERSPORTS' THEN 'Water Sports'
                          WHEN 'WATERSPORT'  THEN 'Water Sports'
                          ELSE category
                      END
    WHERE  category NOT IN ('Camping', 'Climbing', 'Water Sports');
    log_step(2, 'Merge category spellings', 'STG_INVENTORY', SQL%ROWCOUNT);

    UPDATE stg_support_tickets
    SET    status = CASE REPLACE(REPLACE(UPPER(status), '-', ''), ' ', '')
                        WHEN 'OPEN'       THEN 'Open'
                        WHEN 'INPROGRESS' THEN 'In Progress'
                        WHEN 'RESOLVED'   THEN 'Resolved'
                        WHEN 'CLOSED'     THEN 'Resolved'
                        ELSE status
                    END
    WHERE  status NOT IN ('Open', 'In Progress', 'Resolved');
    log_step(2, 'Merge status spellings', 'STG_SUPPORT_TICKETS', SQL%ROWCOUNT);

    UPDATE stg_support_tickets
    SET    priority_level = INITCAP(priority_level)
    WHERE  priority_level NOT IN ('Low', 'Medium', 'High')
    AND    UPPER(priority_level) IN ('LOW', 'MEDIUM', 'HIGH');
    log_step(2, 'Merge priority spellings', 'STG_SUPPORT_TICKETS', SQL%ROWCOUNT);

    /* Step 3 - remove duplicates: keep the first copy of each id */
    DELETE FROM stg_customers s
    WHERE  s.ROWID NOT IN (SELECT MIN(ROWID) FROM stg_customers GROUP BY id);
    log_step(3, 'Remove duplicate ids', 'STG_CUSTOMERS', SQL%ROWCOUNT);

    DELETE FROM stg_inventory s
    WHERE  s.ROWID NOT IN (SELECT MIN(ROWID) FROM stg_inventory GROUP BY id);
    log_step(3, 'Remove duplicate ids', 'STG_INVENTORY', SQL%ROWCOUNT);

    DELETE FROM stg_orders s
    WHERE  s.ROWID NOT IN (SELECT MIN(ROWID) FROM stg_orders GROUP BY id);
    log_step(3, 'Remove duplicate ids', 'STG_ORDERS', SQL%ROWCOUNT);

    DELETE FROM stg_maintenance_logs s
    WHERE  s.ROWID NOT IN (SELECT MIN(ROWID) FROM stg_maintenance_logs GROUP BY id);
    log_step(3, 'Remove duplicate ids', 'STG_MAINTENANCE_LOGS', SQL%ROWCOUNT);

    DELETE FROM stg_support_tickets s
    WHERE  s.ROWID NOT IN (SELECT MIN(ROWID) FROM stg_support_tickets GROUP BY id);
    log_step(3, 'Remove duplicate ids', 'STG_SUPPORT_TICKETS', SQL%ROWCOUNT);

    /* Step 4 - values that would fail conversion (should be 0) */
    SELECT COUNT(*) INTO v_rows FROM stg_customers
    WHERE  join_date IS NOT NULL
    AND    VALIDATE_CONVERSION(join_date AS DATE, 'YYYY-MM-DD') = 0;
    log_step(4, 'Bad dates found', 'STG_CUSTOMERS', v_rows);

    SELECT COUNT(*) INTO v_rows FROM stg_orders
    WHERE  VALIDATE_CONVERSION(order_date AS TIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') = 0
       OR (return_date IS NOT NULL
           AND VALIDATE_CONVERSION(return_date AS TIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') = 0)
       OR  VALIDATE_CONVERSION(total_amount AS NUMBER, '999999999999D99',
                               'NLS_NUMERIC_CHARACTERS=''.,''') = 0;
    log_step(4, 'Bad dates/amounts found', 'STG_ORDERS', v_rows);

    SELECT COUNT(*) INTO v_rows FROM stg_maintenance_logs
    WHERE  VALIDATE_CONVERSION(maintenance_date AS TIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') = 0
       OR  VALIDATE_CONVERSION(next_due_date AS DATE, 'YYYY-MM-DD') = 0
       OR  VALIDATE_CONVERSION(maintenance_cost AS NUMBER, '999999999999D99',
                               'NLS_NUMERIC_CHARACTERS=''.,''') = 0;
    log_step(4, 'Bad dates/costs found', 'STG_MAINTENANCE_LOGS', v_rows);

    /* Step 5 - convert and copy into the typed CLN_ tables */
    INSERT INTO cln_customers (customer_id, full_name, email, phone, join_date)
    SELECT TO_NUMBER(id), full_name, email, phone,
           TO_DATE(join_date, 'YYYY-MM-DD')
    FROM   stg_customers;
    log_step(5, 'Converted and copied', 'CLN_CUSTOMERS', SQL%ROWCOUNT);

    INSERT INTO cln_inventory (equipment_id, product_name, category,
                               availability, last_maintenance)
    SELECT TO_NUMBER(id), product_name, category, TO_NUMBER(availability),
           TO_TIMESTAMP(last_maintenance, 'YYYY-MM-DD HH24:MI:SS')
    FROM   stg_inventory;
    log_step(5, 'Converted and copied', 'CLN_INVENTORY', SQL%ROWCOUNT);

    INSERT INTO cln_orders (order_id, customer_id, equipment_id, order_date,
                            return_date, total_amount, rental_duration_days)
    SELECT TO_NUMBER(id), TO_NUMBER(customer_id), TO_NUMBER(equipment_id),
           TO_TIMESTAMP(order_date, 'YYYY-MM-DD HH24:MI:SS'),
           TO_TIMESTAMP(return_date, 'YYYY-MM-DD HH24:MI:SS'),
           TO_NUMBER(total_amount, '999999999999D99',
                     'NLS_NUMERIC_CHARACTERS=''.,'''),
           TO_NUMBER(rental_duration_days)
    FROM   stg_orders;
    log_step(5, 'Converted and copied', 'CLN_ORDERS', SQL%ROWCOUNT);

    INSERT INTO cln_maintenance_logs (maintenance_id, equipment_id,
                                      maintenance_date, notes,
                                      maintenance_cost, next_due_date)
    SELECT TO_NUMBER(id), TO_NUMBER(equipment_id),
           TO_TIMESTAMP(maintenance_date, 'YYYY-MM-DD HH24:MI:SS'), notes,
           TO_NUMBER(maintenance_cost, '999999999999D99',
                     'NLS_NUMERIC_CHARACTERS=''.,'''),
           TO_DATE(next_due_date, 'YYYY-MM-DD')
    FROM   stg_maintenance_logs;
    log_step(5, 'Converted and copied', 'CLN_MAINTENANCE_LOGS', SQL%ROWCOUNT);

    INSERT INTO cln_support_tickets (ticket_id, customer_id, ticket_date,
                                     status, priority_level,
                                     resolution_time_hours)
    SELECT TO_NUMBER(id), TO_NUMBER(customer_id),
           TO_TIMESTAMP(ticket_date, 'YYYY-MM-DD HH24:MI:SS'),
           status, priority_level, TO_NUMBER(resolution_time_hours)
    FROM   stg_support_tickets;
    log_step(5, 'Converted and copied', 'CLN_SUPPORT_TICKETS', SQL%ROWCOUNT);

    /* Step 6 - anomalies we report but keep (see dataset_card.md) */
    SELECT COUNT(*) INTO v_rows
    FROM   cln_orders o JOIN cln_customers c ON c.customer_id = o.customer_id
    WHERE  c.join_date IS NOT NULL
    AND    CAST(o.order_date AS DATE) < c.join_date;
    log_step(6, 'Kept: order before join_date', 'CLN_ORDERS', v_rows);

    SELECT COUNT(*) INTO v_rows
    FROM   cln_maintenance_logs
    WHERE  next_due_date < TRUNC(CAST(maintenance_date AS DATE));
    log_step(6, 'Kept: next_due before service', 'CLN_MAINTENANCE_LOGS', v_rows);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Cleaning finished and committed.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Cleaning failed, nothing was kept: ' || SQLERRM);
        RAISE;
END;
/

-- Evidence 1: rows changed per step
SELECT step_no, step_name, table_name, rows_changed
FROM   cleaning_log
ORDER  BY step_no, table_name;

-- Evidence 2: rows per cleaned table (expected 200/100/470/153/385)
SELECT 'CLN_CUSTOMERS' AS table_name, COUNT(*) AS total_rows FROM cln_customers
UNION ALL SELECT 'CLN_INVENTORY',        COUNT(*) FROM cln_inventory
UNION ALL SELECT 'CLN_ORDERS',           COUNT(*) FROM cln_orders
UNION ALL SELECT 'CLN_MAINTENANCE_LOGS', COUNT(*) FROM cln_maintenance_logs
UNION ALL SELECT 'CLN_SUPPORT_TICKETS',  COUNT(*) FROM cln_support_tickets;

-- Evidence 3: the three maintenance rows whose next due date is earlier
SELECT maintenance_id, maintenance_date, next_due_date
FROM   cln_maintenance_logs
WHERE  next_due_date < TRUNC(CAST(maintenance_date AS DATE))
ORDER  BY maintenance_id;
