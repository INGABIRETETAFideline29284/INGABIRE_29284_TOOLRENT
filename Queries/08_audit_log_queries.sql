/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SELECT audit_id,
       db_user,
       client_id,
       TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       TO_CHAR(rule_date, 'DD-Mon-YYYY')              AS rule_day,
       date_simulated,
       table_name,
       operation,
       action_result,
       rows_affected,
       reason
FROM   audit_log
ORDER  BY audit_id DESC
FETCH FIRST 30 ROWS ONLY;

SELECT db_user,
       TRUNC(action_time)          AS attempt_day,
       COUNT(*)                    AS denied_attempts
FROM   audit_log
WHERE  action_result = 'DENIED'
GROUP  BY db_user, TRUNC(action_time)
ORDER  BY attempt_day DESC, denied_attempts DESC;

SELECT table_name,
       operation,
       SUM(CASE WHEN action_result = 'ALLOWED' THEN 1 ELSE 0 END) AS allowed,
       SUM(CASE WHEN action_result = 'DENIED'  THEN 1 ELSE 0 END) AS denied
FROM   audit_log
GROUP  BY table_name, operation
ORDER  BY table_name, operation;

SELECT CASE
           WHEN reason LIKE '%weekday%'          THEN 'Weekday'
           WHEN reason LIKE '%public holiday%'   THEN 'Public holiday'
           WHEN reason LIKE '%items out at the%' THEN 'Open-rental limit'
           ELSE 'Other'
       END            AS denial_reason,
       COUNT(*)       AS attempts
FROM   audit_log
WHERE  action_result = 'DENIED'
GROUP  BY CASE
              WHEN reason LIKE '%weekday%'          THEN 'Weekday'
              WHEN reason LIKE '%public holiday%'   THEN 'Public holiday'
              WHEN reason LIKE '%items out at the%' THEN 'Open-rental limit'
              ELSE 'Other'
          END
ORDER  BY attempts DESC;

SELECT audit_id, client_id, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       table_name, operation, action_result, reason
FROM   audit_log
WHERE  db_user = 'TOOLRENT_CLERK'
ORDER  BY audit_id DESC;

SELECT action_result, COUNT(*) AS attempts
FROM   audit_log
WHERE  date_simulated = 'N'
GROUP  BY action_result;

SELECT * FROM vw_upcoming_holidays ORDER BY holiday_date;

SELECT TO_CHAR(ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 1), 'Month YYYY') AS next_month,
       COUNT(h.holiday_id)                                         AS holidays_loaded
FROM   dual
LEFT   JOIN holidays h
       ON  h.holiday_date >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 1)
       AND h.holiday_date <  ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 2);
