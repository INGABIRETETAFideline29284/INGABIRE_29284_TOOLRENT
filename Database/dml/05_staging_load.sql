/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
BEGIN
    FOR t IN (SELECT table_name
              FROM   user_tables
              WHERE  table_name IN ('STG_CUSTOMERS', 'STG_INVENTORY',
                                    'STG_ORDERS', 'STG_MAINTENANCE_LOGS',
                                    'STG_SUPPORT_TICKETS'))
    LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' PURGE';
    END LOOP;
END;
/

CREATE TABLE stg_customers (
    id          VARCHAR2(4000),
    full_name   VARCHAR2(4000),
    email       VARCHAR2(4000),
    phone       VARCHAR2(4000),
    join_date   VARCHAR2(4000)
) TABLESPACE toolrent_data;

CREATE TABLE stg_inventory (
    id                VARCHAR2(4000),
    product_name      VARCHAR2(4000),
    category          VARCHAR2(4000),
    availability      VARCHAR2(4000),
    last_maintenance  VARCHAR2(4000)
) TABLESPACE toolrent_data;

CREATE TABLE stg_orders (
    id                    VARCHAR2(4000),
    customer_id           VARCHAR2(4000),
    equipment_id          VARCHAR2(4000),
    order_date            VARCHAR2(4000),
    return_date           VARCHAR2(4000),
    total_amount          VARCHAR2(4000),
    rental_duration_days  VARCHAR2(4000)
) TABLESPACE toolrent_data;

CREATE TABLE stg_maintenance_logs (
    id                VARCHAR2(4000),
    equipment_id      VARCHAR2(4000),
    maintenance_date  VARCHAR2(4000),
    notes             VARCHAR2(4000),
    maintenance_cost  VARCHAR2(4000),
    next_due_date     VARCHAR2(4000)
) TABLESPACE toolrent_data;

CREATE TABLE stg_support_tickets (
    id                     VARCHAR2(4000),
    customer_id            VARCHAR2(4000),
    ticket_date            VARCHAR2(4000),
    status                 VARCHAR2(4000),
    priority_level         VARCHAR2(4000),
    resolution_time_hours  VARCHAR2(4000)
) TABLESPACE toolrent_data;

SELECT 'STG_CUSTOMERS' AS staging_table, COUNT(*) AS rows_loaded FROM stg_customers
UNION ALL SELECT 'STG_INVENTORY',        COUNT(*) FROM stg_inventory
UNION ALL SELECT 'STG_ORDERS',           COUNT(*) FROM stg_orders
UNION ALL SELECT 'STG_MAINTENANCE_LOGS', COUNT(*) FROM stg_maintenance_logs
UNION ALL SELECT 'STG_SUPPORT_TICKETS',  COUNT(*) FROM stg_support_tickets;
