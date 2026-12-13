/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
INSERT INTO CUSTOMER (
    customer_id,
    full_name,
    email,
    phone,
    join_date
)
SELECT
    customer_id,
    full_name,
    email,
    phone,
    join_date
FROM CLN_CUSTOMERS;


INSERT INTO INVENTORY (
    equipment_id,
    product_name,
    category,
    availability,
    last_maintenance
)
SELECT
    equipment_id,
    product_name,
    category,
    availability,
    last_maintenance
FROM CLN_INVENTORY;


INSERT INTO RENTAL_ORDER (
    order_id,
    customer_id,
    equipment_id,
    order_date,
    return_date,
    total_amount,
    rental_duration_days
)
SELECT
    order_id,
    customer_id,
    equipment_id,
    order_date,
    return_date,
    total_amount,
    rental_duration_days
FROM CLN_ORDERS;


INSERT INTO MAINTENANCE_LOG (
    maintenance_id,
    equipment_id,
    maintenance_date,
    notes,
    maintenance_cost,
    next_due_date
)
SELECT
    maintenance_id,
    equipment_id,
    maintenance_date,
    notes,
    maintenance_cost,
    next_due_date
FROM CLN_MAINTENANCE_LOGS;


INSERT INTO SUPPORT_TICKET (
    ticket_id,
    customer_id,
    ticket_date,
    status,
    priority_level,
    resolution_time_hours
)
SELECT
    ticket_id,
    customer_id,
    ticket_date,
    status,
    priority_level,
    resolution_time_hours
FROM CLN_SUPPORT_TICKETS;


COMMIT;


SELECT 'CUSTOMER' AS table_name, COUNT(*) AS total_rows
FROM CUSTOMER

UNION ALL

SELECT 'INVENTORY', COUNT(*)
FROM INVENTORY

UNION ALL

SELECT 'RENTAL_ORDER', COUNT(*)
FROM RENTAL_ORDER

UNION ALL

SELECT 'MAINTENANCE_LOG', COUNT(*)
FROM MAINTENANCE_LOG

UNION ALL

SELECT 'SUPPORT_TICKET', COUNT(*)
FROM SUPPORT_TICKET;
