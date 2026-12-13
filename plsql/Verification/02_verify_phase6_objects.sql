/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

PROMPT ===== 1. CONNECTION =====
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       USER AS schema_user
FROM dual;

PROMPT ===== 2. REQUIRED PHASE VI OBJECTS =====
WITH required_objects (object_name, object_type) AS (
    SELECT 'HOLIDAYS',                     'TABLE'        FROM dual UNION ALL
    SELECT 'AUDIT_LOG',                    'TABLE'        FROM dual UNION ALL
    SELECT 'VW_UPCOMING_HOLIDAYS',         'VIEW'         FROM dual UNION ALL
    SELECT 'PKG_RULE_CLOCK',               'PACKAGE'      FROM dual UNION ALL
    SELECT 'PKG_RULE_CLOCK',               'PACKAGE BODY' FROM dual UNION ALL
    SELECT 'FN_CHECK_RESTRICTED_DAY',      'FUNCTION'     FROM dual UNION ALL
    SELECT 'PR_LOG_AUDIT',                 'PROCEDURE'    FROM dual UNION ALL
    SELECT 'PR_UPDATE_AUDIT',              'PROCEDURE'    FROM dual UNION ALL
    SELECT 'PR_ENFORCE_DML_RULE',          'PROCEDURE'    FROM dual UNION ALL
    SELECT 'FN_SEARCH_CUSTOMERS',          'FUNCTION'     FROM dual UNION ALL
    SELECT 'TRG_CUSTOMER_DML_RULE',        'TRIGGER'      FROM dual UNION ALL
    SELECT 'TRG_INVENTORY_DML_RULE',       'TRIGGER'      FROM dual UNION ALL
    SELECT 'TRG_MAINTENANCE_LOG_DML_RULE', 'TRIGGER'      FROM dual UNION ALL
    SELECT 'TRG_SUPPORT_TICKET_DML_RULE',  'TRIGGER'      FROM dual UNION ALL
    SELECT 'TRG_RENTAL_ORDER_COMPOUND',    'TRIGGER'      FROM dual
)
SELECT r.object_type, r.object_name,
       NVL(o.status, 'MISSING') AS status
FROM required_objects r
LEFT JOIN user_objects o
  ON o.object_name = r.object_name
 AND o.object_type = r.object_type
ORDER BY r.object_type, r.object_name;

PROMPT ===== 3. TRIGGER ENABLEMENT =====
SELECT trigger_name, table_name, trigger_type,
       triggering_event, status
FROM user_triggers
WHERE trigger_name IN (
    'TRG_CUSTOMER_DML_RULE',
    'TRG_INVENTORY_DML_RULE',
    'TRG_MAINTENANCE_LOG_DML_RULE',
    'TRG_SUPPORT_TICKET_DML_RULE',
    'TRG_RENTAL_ORDER_COMPOUND'
)
ORDER BY table_name, trigger_name;

PROMPT ===== 4. PHASE VI COMPILATION ERRORS (EXPECTED: NO ROWS) =====
SELECT name, type, line, position, text
FROM user_errors
WHERE name IN (
    'PKG_RULE_CLOCK',
    'FN_CHECK_RESTRICTED_DAY',
    'PR_LOG_AUDIT',
    'PR_UPDATE_AUDIT',
    'PR_ENFORCE_DML_RULE',
    'FN_SEARCH_CUSTOMERS',
    'TRG_CUSTOMER_DML_RULE',
    'TRG_INVENTORY_DML_RULE',
    'TRG_MAINTENANCE_LOG_DML_RULE',
    'TRG_SUPPORT_TICKET_DML_RULE',
    'TRG_RENTAL_ORDER_COMPOUND'
)
ORDER BY name, type, sequence;

PROMPT ===== 5. ALL INVALID OBJECTS IN THE SCHEMA =====
SELECT object_name, object_type, status
FROM user_objects
WHERE status = 'INVALID'
ORDER BY object_type, object_name;
