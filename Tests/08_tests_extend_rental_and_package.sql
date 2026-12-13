/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SET SERVEROUTPUT ON;

DECLARE
    v_clock_exists PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_clock_exists
    FROM user_objects
    WHERE object_name = 'PKG_RULE_CLOCK'
      AND object_type = 'PACKAGE';

    IF v_clock_exists > 0 THEN
        EXECUTE IMMEDIATE
            'BEGIN pkg_rule_clock.set_test_date(DATE ''2026-12-12''); END;';
    END IF;
END;
/


DECLARE
    v_order_id   rental_order.order_id%TYPE;
    v_days_before rental_order.rental_duration_days%TYPE;
    v_total_before rental_order.total_amount%TYPE;
    v_extra      rental_order.rental_duration_days%TYPE := 2;
    v_new_total  rental_order.total_amount%TYPE;
BEGIN
    SELECT order_id, rental_duration_days, total_amount
    INTO   v_order_id, v_days_before, v_total_before
    FROM   rental_order
    WHERE  return_date IS NULL
    AND    rental_duration_days <= 20
    ORDER  BY order_id
    FETCH FIRST 1 ROW ONLY;

    pr_extend_rental(v_order_id, v_extra, v_new_total);

    DBMS_OUTPUT.PUT_LINE('E1 order ' || v_order_id || ': asked 2, granted ' || v_extra
        || ', total ' || v_total_before || ' -> ' || v_new_total
        || CASE WHEN v_extra = 2 AND v_new_total > v_total_before
                THEN '  PASS' ELSE '  FAIL' END);
    ROLLBACK;
END;
/

DECLARE
    v_order_id    rental_order.order_id%TYPE;
    v_days_before rental_order.rental_duration_days%TYPE;
    v_extra       rental_order.rental_duration_days%TYPE := 100;
    v_new_total   rental_order.total_amount%TYPE;
    v_max         NUMBER := fn_get_setting('MAX_RENTAL_DAYS', 30);
BEGIN
    SELECT order_id, rental_duration_days
    INTO   v_order_id, v_days_before
    FROM   rental_order
    WHERE  return_date IS NULL
    AND    rental_duration_days < v_max
    ORDER  BY order_id
    FETCH FIRST 1 ROW ONLY;

    pr_extend_rental(v_order_id, v_extra, v_new_total);

    DBMS_OUTPUT.PUT_LINE('E2 order ' || v_order_id || ' had ' || v_days_before
        || ' days: asked 100, granted ' || v_extra
        || CASE WHEN v_days_before + v_extra = v_max
                THEN '  PASS (capped at ' || v_max || ')' ELSE '  FAIL' END);
    ROLLBACK;
END;
/

DECLARE
    v_order_id  rental_order.order_id%TYPE;
    v_extra     rental_order.rental_duration_days%TYPE := 1;
    v_new_total rental_order.total_amount%TYPE;
BEGIN
    SELECT order_id INTO v_order_id
    FROM   rental_order
    WHERE  return_date IS NULL
    ORDER  BY order_id
    FETCH FIRST 1 ROW ONLY;

    UPDATE rental_order
    SET    rental_duration_days = fn_get_setting('MAX_RENTAL_DAYS', 30)
    WHERE  order_id = v_order_id;

    BEGIN
        pr_extend_rental(v_order_id, v_extra, v_new_total);
        DBMS_OUTPUT.PUT_LINE('E3 FAIL: extension above the limit accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('E3 ' || CASE WHEN SQLCODE = -20084
                THEN 'PASS: ' ELSE 'FAIL: ' END || SQLERRM);
    END;
    ROLLBACK;
END;
/

DECLARE
    TYPE t_list IS TABLE OF NUMBER;
    v_inputs    t_list := t_list(0, -3, 1.5);
    v_order_id  rental_order.order_id%TYPE;
    v_extra     NUMBER;
    v_new_total rental_order.total_amount%TYPE;
BEGIN
    SELECT MIN(order_id) INTO v_order_id
    FROM   rental_order WHERE return_date IS NULL;

    FOR i IN 1 .. v_inputs.COUNT LOOP
        v_extra := v_inputs(i);
        BEGIN
            pr_extend_rental(v_order_id, v_extra, v_new_total);
            DBMS_OUTPUT.PUT_LINE('E4 FAIL: ' || v_inputs(i) || ' extra days accepted.');
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('E4 input ' || v_inputs(i) || ': '
                    || CASE WHEN SQLCODE = -20081 THEN 'PASS ' ELSE 'FAIL ' END
                    || SQLERRM);
        END;
    END LOOP;
    ROLLBACK;
END;
/

-- E5 invalid: returned order (-20083) and order that does not exist (-20082)
DECLARE
    v_returned  rental_order.order_id%TYPE;
    v_extra     rental_order.rental_duration_days%TYPE;
    v_new_total rental_order.total_amount%TYPE;
BEGIN
    SELECT MIN(order_id) INTO v_returned
    FROM   rental_order WHERE return_date IS NOT NULL;

    BEGIN
        v_extra := 1;
        pkg_toolrent_ops.extend_rental(v_returned, v_extra, v_new_total);
        DBMS_OUTPUT.PUT_LINE('E5a FAIL: returned order extended.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('E5a ' || CASE WHEN SQLCODE = -20083
                THEN 'PASS: ' ELSE 'FAIL: ' END || SQLERRM);
    END;

    BEGIN
        v_extra := 1;
        pkg_toolrent_ops.extend_rental(-1, v_extra, v_new_total);
        DBMS_OUTPUT.PUT_LINE('E5b FAIL: missing order extended.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('E5b ' || CASE WHEN SQLCODE = -20082
                THEN 'PASS: ' ELSE 'FAIL: ' END || SQLERRM);
    END;
    ROLLBACK;
END;
/

-- P1 user-defined exception caught BY NAME by a caller
DECLARE
    v_equipment inventory.equipment_id%TYPE;
    v_order_id  rental_order.order_id%TYPE;
BEGIN
    SELECT MIN(equipment_id) INTO v_equipment
    FROM   inventory WHERE availability = 0;

    pkg_toolrent_ops.create_rental_order(1, v_equipment, 3, 30, v_order_id);
    DBMS_OUTPUT.PUT_LINE('P1 FAIL: rental of an item with no stock accepted.');
    ROLLBACK;
EXCEPTION
    WHEN pkg_toolrent_ops.e_equipment_unavailable THEN
        DBMS_OUTPUT.PUT_LINE('P1 PASS (caught e_equipment_unavailable): ' || SQLERRM);
        ROLLBACK;
END;
/

-- P2 private helper REQUIRE_VALUE reached through the public procedure
BEGIN
    pkg_toolrent_ops.update_ticket_status(NULL, 'Resolved');
    DBMS_OUTPUT.PUT_LINE('P2 FAIL: NULL ticket id accepted.');
EXCEPTION
    WHEN pkg_toolrent_ops.e_missing_value THEN
        DBMS_OUTPUT.PUT_LINE('P2 PASS (caught e_missing_value): ' || SQLERRM);
END;
/

BEGIN
    EXECUTE IMMEDIATE
        'BEGIN DBMS_OUTPUT.PUT_LINE(pkg_toolrent_ops.order_status(1)); END;';
    DBMS_OUTPUT.PUT_LINE('P3 FAIL: private function was callable.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('P3 PASS (private): ' || SQLERRM);
END;
/

DECLARE
    v_order_id  rental_order.order_id%TYPE;
    v_extra     rental_order.rental_duration_days%TYPE := 3;
    v_new_total rental_order.total_amount%TYPE;
BEGIN
    SELECT MIN(order_id) INTO v_order_id
    FROM   rental_order
    WHERE  return_date IS NULL AND rental_duration_days <= 20;

    pkg_toolrent_ops.extend_rental(v_order_id, v_extra, v_new_total);
    DBMS_OUTPUT.PUT_LINE('P4 PASS: order ' || v_order_id || ' extended by '
        || v_extra || ' days, new total ' || v_new_total);
    ROLLBACK;
END;
/


DECLARE
    v_clock_exists PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_clock_exists
    FROM user_objects
    WHERE object_name = 'PKG_RULE_CLOCK'
      AND object_type = 'PACKAGE';

    IF v_clock_exists > 0 THEN
        EXECUTE IMMEDIATE 'BEGIN pkg_rule_clock.clear_test_date; END;';
    END IF;
END;
/
