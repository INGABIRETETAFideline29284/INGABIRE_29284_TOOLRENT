/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

ALTER FUNCTION  fn_get_setting             COMPILE;
ALTER PROCEDURE pr_create_rental_order     COMPILE;
ALTER PROCEDURE pr_return_rental_order     COMPILE;
ALTER PROCEDURE pr_record_maintenance      COMPILE;
ALTER PROCEDURE pr_update_ticket_status    COMPILE;
ALTER PROCEDURE pr_extend_rental           COMPILE;
ALTER PROCEDURE pr_bulk_rental_review      COMPILE;
ALTER FUNCTION  fn_customer_rental_total   COMPILE;
ALTER FUNCTION  fn_equipment_availability  COMPILE;
ALTER FUNCTION  fn_open_ticket_count       COMPILE;
ALTER FUNCTION  fn_average_resolution      COMPILE;
ALTER PACKAGE   pkg_toolrent_ops           COMPILE SPECIFICATION;
ALTER PACKAGE   pkg_toolrent_ops           COMPILE BODY;

-- 1. Every required object and its status (expected: all VALID, none MISSING)
WITH required_objects (object_name, object_type) AS (
    SELECT 'FN_GET_SETTING',            'FUNCTION'     FROM dual UNION ALL
    SELECT 'PR_CREATE_RENTAL_ORDER',    'PROCEDURE'    FROM dual UNION ALL
    SELECT 'PR_RETURN_RENTAL_ORDER',    'PROCEDURE'    FROM dual UNION ALL
    SELECT 'PR_RECORD_MAINTENANCE',     'PROCEDURE'    FROM dual UNION ALL
    SELECT 'PR_UPDATE_TICKET_STATUS',   'PROCEDURE'    FROM dual UNION ALL
    SELECT 'PR_EXTEND_RENTAL',          'PROCEDURE'    FROM dual UNION ALL
    SELECT 'PR_BULK_RENTAL_REVIEW',     'PROCEDURE'    FROM dual UNION ALL
    SELECT 'FN_CUSTOMER_RENTAL_TOTAL',  'FUNCTION'     FROM dual UNION ALL
    SELECT 'FN_EQUIPMENT_AVAILABILITY', 'FUNCTION'     FROM dual UNION ALL
    SELECT 'FN_OPEN_TICKET_COUNT',      'FUNCTION'     FROM dual UNION ALL
    SELECT 'FN_AVERAGE_RESOLUTION',     'FUNCTION'     FROM dual UNION ALL
    SELECT 'PKG_TOOLRENT_OPS',          'PACKAGE'      FROM dual UNION ALL
    SELECT 'PKG_TOOLRENT_OPS',          'PACKAGE BODY' FROM dual UNION ALL
    SELECT 'SEQ_RENTAL_ORDER_ID',       'SEQUENCE'     FROM dual UNION ALL
    SELECT 'SEQ_MAINTENANCE_ID',        'SEQUENCE'     FROM dual UNION ALL
    SELECT 'TOOLRENT_SETTINGS',         'TABLE'        FROM dual
)
SELECT r.object_type,
       r.object_name,
       NVL(o.status, 'MISSING')                   AS status,
       TO_CHAR(o.last_ddl_time, 'YYYY-MM-DD HH24:MI') AS last_compiled
FROM   required_objects r
LEFT   JOIN user_objects o
       ON  o.object_name = r.object_name
       AND o.object_type = r.object_type
ORDER  BY r.object_type, r.object_name;

-- 2. Compilation errors (expected: no rows selected)
SELECT name, type, line, position, text
FROM   user_errors
ORDER  BY name, type, sequence;

-- 3. Any invalid PL/SQL object in the schema (expected: no rows selected)
SELECT object_name, object_type, status
FROM   user_objects
WHERE  status = 'INVALID'
ORDER  BY object_type, object_name;
