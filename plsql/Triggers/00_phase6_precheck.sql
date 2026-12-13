/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SET SERVEROUTPUT ON;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME')      AS pdb_name,
       SYS_CONTEXT('USERENV', 'SESSION_USER')  AS session_user,
       SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') AS current_schema,
       SYS_CONTEXT('USERENV', 'SERVICE_NAME')  AS service_name
FROM dual;

WITH required_tables (table_name) AS (
    SELECT 'CUSTOMER' FROM dual UNION ALL
    SELECT 'INVENTORY' FROM dual UNION ALL
    SELECT 'RENTAL_ORDER' FROM dual UNION ALL
    SELECT 'MAINTENANCE_LOG' FROM dual UNION ALL
    SELECT 'SUPPORT_TICKET' FROM dual
)
SELECT r.table_name,
       CASE WHEN t.table_name IS NULL THEN 'MISSING' ELSE 'FOUND' END AS status,
       t.tablespace_name
FROM required_tables r
LEFT JOIN user_tables t ON t.table_name = r.table_name
ORDER BY r.table_name;

SELECT table_name, column_id, column_name, data_type,
       data_length, data_precision, data_scale, nullable
FROM user_tab_columns
WHERE table_name IN ('CUSTOMER','INVENTORY','RENTAL_ORDER',
                     'MAINTENANCE_LOG','SUPPORT_TICKET')
ORDER BY table_name, column_id;

WITH required_objects (object_name, object_type) AS (
    SELECT 'TOOLRENT_SETTINGS','TABLE' FROM dual UNION ALL
    SELECT 'SEQ_RENTAL_ORDER_ID','SEQUENCE' FROM dual UNION ALL
    SELECT 'SEQ_MAINTENANCE_ID','SEQUENCE' FROM dual UNION ALL
    SELECT 'FN_GET_SETTING','FUNCTION' FROM dual UNION ALL
    SELECT 'SEQ_RENTAL_ORDER_ID','SEQUENCE' FROM dual UNION ALL
    SELECT 'SEQ_MAINTENANCE_ID','SEQUENCE' FROM dual UNION ALL
    SELECT 'PR_CREATE_RENTAL_ORDER','PROCEDURE' FROM dual UNION ALL
    SELECT 'PR_RETURN_RENTAL_ORDER','PROCEDURE' FROM dual UNION ALL
    SELECT 'PR_RECORD_MAINTENANCE','PROCEDURE' FROM dual UNION ALL
    SELECT 'PR_UPDATE_TICKET_STATUS','PROCEDURE' FROM dual UNION ALL
    SELECT 'PR_EXTEND_RENTAL','PROCEDURE' FROM dual UNION ALL
    SELECT 'PR_BULK_RENTAL_REVIEW','PROCEDURE' FROM dual UNION ALL
    SELECT 'FN_CUSTOMER_RENTAL_TOTAL','FUNCTION' FROM dual UNION ALL
    SELECT 'FN_EQUIPMENT_AVAILABILITY','FUNCTION' FROM dual UNION ALL
    SELECT 'FN_OPEN_TICKET_COUNT','FUNCTION' FROM dual UNION ALL
    SELECT 'FN_AVERAGE_RESOLUTION','FUNCTION' FROM dual UNION ALL
    SELECT 'PKG_TOOLRENT_OPS','PACKAGE' FROM dual UNION ALL
    SELECT 'PKG_TOOLRENT_OPS','PACKAGE BODY' FROM dual
)
SELECT r.object_type, r.object_name,
       NVL(o.status,'MISSING') AS status
FROM required_objects r
LEFT JOIN user_objects o
  ON o.object_name = r.object_name
 AND o.object_type = r.object_type
ORDER BY r.object_type, r.object_name;

SELECT object_name, object_type, status, last_ddl_time
FROM user_objects
WHERE object_name LIKE '%HOLIDAY%'
   OR object_name LIKE '%AUDIT%'
   OR object_name LIKE '%RULE_CLOCK%'
   OR object_name LIKE '%RESTRICTED_DAY%'
   OR object_name LIKE '%DML_RULE%'
   OR object_name LIKE '%SEARCH_CUSTOMERS%'
ORDER BY object_type, object_name;

SELECT trigger_name, table_name, trigger_type,
       triggering_event, status
FROM user_triggers
ORDER BY table_name, trigger_name;

SELECT privilege, admin_option
FROM user_sys_privs
ORDER BY privilege;

SELECT granted_role
FROM user_role_privs
ORDER BY granted_role;

SELECT name, type, line, position, text
FROM user_errors
ORDER BY name, type, sequence;

