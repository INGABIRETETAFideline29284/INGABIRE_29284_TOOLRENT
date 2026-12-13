/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SET SERVEROUTPUT ON;

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'TOOLRENT_TX2';
ALTER SESSION SET TIMED_STATISTICS = TRUE;

EXEC pkg_rule_clock.set_test_date(DATE '2026-12-12');

EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE);

EXEC pr_bulk_rental_review(50);

SELECT TO_CHAR(r.order_date, 'YYYY-MM') AS rental_month,
       i.category,
       COUNT(*)                         AS rentals,
       SUM(r.total_amount)              AS revenue
FROM   rental_order r
JOIN   inventory i ON i.equipment_id = r.equipment_id
GROUP  BY TO_CHAR(r.order_date, 'YYYY-MM'), i.category
ORDER  BY rental_month, i.category;

UPDATE support_ticket
SET    priority_level = priority_level
WHERE  ticket_id IS NOT NULL;

ROLLBACK;

EXEC DBMS_SESSION.SESSION_TRACE_DISABLE;
EXEC pkg_rule_clock.clear_test_date;

SELECT value AS trace_file
FROM   v$diag_info
WHERE  name = 'Default Trace File';
