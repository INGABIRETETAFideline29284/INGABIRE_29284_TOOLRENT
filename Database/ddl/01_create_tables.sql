/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
CREATE TABLE customer (
    customer_id  NUMBER(10,0),
    full_name    VARCHAR2(100 CHAR),
    email        VARCHAR2(254 CHAR),
    phone        VARCHAR2(30 CHAR),
    join_date    DATE            DEFAULT TRUNC(SYSDATE)
)
TABLESPACE toolrent_data;

CREATE TABLE inventory (
    equipment_id      NUMBER(10,0),
    product_name      VARCHAR2(100 CHAR),
    category          VARCHAR2(30 CHAR),
    availability      NUMBER(6,0)     DEFAULT 0,
    last_maintenance  TIMESTAMP
)
TABLESPACE toolrent_data;

CREATE TABLE rental_order (
    order_id              NUMBER(10,0),
    customer_id           NUMBER(10,0),
    equipment_id          NUMBER(10,0),
    order_date            TIMESTAMP       DEFAULT SYSTIMESTAMP,
    return_date           TIMESTAMP,
    total_amount          NUMBER(12,2),
    rental_duration_days  NUMBER(5,0)
)
TABLESPACE toolrent_data;

CREATE TABLE maintenance_log (
    maintenance_id    NUMBER(10,0),
    equipment_id      NUMBER(10,0),
    maintenance_date  TIMESTAMP       DEFAULT SYSTIMESTAMP,
    notes             VARCHAR2(500 CHAR),
    maintenance_cost  NUMBER(12,2),
    next_due_date     DATE
)
TABLESPACE toolrent_data;

CREATE TABLE support_ticket (
    ticket_id              NUMBER(10,0),
    customer_id            NUMBER(10,0),
    ticket_date            TIMESTAMP       DEFAULT SYSTIMESTAMP,
    status                 VARCHAR2(20 CHAR) DEFAULT 'Open',
    priority_level         VARCHAR2(10 CHAR) DEFAULT 'Medium',
    resolution_time_hours  NUMBER(6,0)     DEFAULT 0
)
TABLESPACE toolrent_data;

SELECT table_name, tablespace_name
FROM   user_tables
WHERE  table_name IN ('CUSTOMER', 'INVENTORY', 'RENTAL_ORDER',
                      'MAINTENANCE_LOG', 'SUPPORT_TICKET')
ORDER  BY table_name;

SELECT table_name, column_name, data_default
FROM   user_tab_columns
WHERE  table_name IN ('CUSTOMER', 'INVENTORY', 'RENTAL_ORDER',
                      'MAINTENANCE_LOG', 'SUPPORT_TICKET')
AND    data_default IS NOT NULL
ORDER  BY table_name, column_id;
