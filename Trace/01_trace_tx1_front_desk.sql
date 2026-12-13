/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SET SERVEROUTPUT ON;

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'TOOLRENT_TX1';
ALTER SESSION SET TIMED_STATISTICS = TRUE;

EXEC pkg_rule_clock.set_test_date(DATE '2026-12-12');

EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE);

DECLARE
    v_order_id   rental_order.order_id%TYPE;
    v_first      rental_order.order_id%TYPE;
    v_extra      rental_order.rental_duration_days%TYPE := 2;
    v_new_total  rental_order.total_amount%TYPE;
    v_customer   customer.customer_id%TYPE;
    v_available  PLS_INTEGER;
BEGIN
    SELECT customer_id
    INTO   v_customer
    FROM (
        SELECT c.customer_id
        FROM   customer c
        LEFT   JOIN rental_order r
               ON r.customer_id = c.customer_id
              AND r.return_date IS NULL
        GROUP  BY c.customer_id
        HAVING COUNT(r.order_id) = 0
        ORDER  BY c.customer_id
    )
    WHERE ROWNUM = 1;

    SELECT COUNT(*) INTO v_available
    FROM (
        SELECT equipment_id
        FROM inventory
        WHERE availability > 0
        ORDER BY equipment_id
        FETCH FIRST 5 ROWS ONLY
    );

    IF v_available < 5 THEN
        RAISE_APPLICATION_ERROR(-20981,
            'TX1 requires five inventory items with positive availability.');
    END IF;

    FOR item IN (SELECT equipment_id
                 FROM   inventory
                 WHERE  availability > 0
                 ORDER  BY equipment_id
                 FETCH FIRST 5 ROWS ONLY)
    LOOP
        pkg_toolrent_ops.create_rental_order(v_customer, item.equipment_id,
                                             3, 45, v_order_id);
        v_first := NVL(v_first, v_order_id);
    END LOOP;

    pkg_toolrent_ops.extend_rental(v_first, v_extra, v_new_total);
    pkg_toolrent_ops.return_rental_order(v_first, SYSTIMESTAMP);

    DBMS_OUTPUT.PUT_LINE('TX1 done: 5 rentals, 1 extension, 1 return for customer '
                         || v_customer || '. Last order ' || v_order_id
                         || ' (rolled back next).');
END;
/

ROLLBACK;

EXEC DBMS_SESSION.SESSION_TRACE_DISABLE;
EXEC pkg_rule_clock.clear_test_date;

SELECT value AS trace_file
FROM   v$diag_info
WHERE  name = 'Default Trace File';
