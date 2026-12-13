/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
    v_start_id audit_log.audit_id%TYPE;

    PROCEDURE try_dml (p_label IN VARCHAR2, p_sql IN VARCHAR2, p_expected IN NUMBER) IS
    BEGIN
        EXECUTE IMMEDIATE p_sql;
        IF p_expected = 0 THEN
            DBMS_OUTPUT.PUT_LINE('PASS  ' || p_label || ' -> allowed (' || SQL%ROWCOUNT || ' row)');
        ELSE
            DBMS_OUTPUT.PUT_LINE('FAIL  ' || p_label || ' -> was allowed, expected ' || p_expected);
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = p_expected THEN
                DBMS_OUTPUT.PUT_LINE('PASS  ' || p_label);
                DBMS_OUTPUT.PUT_LINE('      message: ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('FAIL  ' || p_label || ' -> ' || SQLERRM);
            END IF;
    END try_dml;
BEGIN
    SELECT NVL(MAX(audit_id), 0) INTO v_start_id FROM audit_log;

    DBMS_OUTPUT.PUT_LINE('===== 1. WEEKDAY (Tuesday 15-Dec-2026) =====');
    pkg_rule_clock.set_test_date(DATE '2026-12-15');
    try_dml('T1 INSERT on CUSTOMER denied on a weekday',
            q'[INSERT INTO customer (customer_id, full_name, email)
               VALUES (990001, 'Rule Test', 'rule.test@example.org')]', -20100);
    try_dml('T2 UPDATE on INVENTORY denied on a weekday',
            'UPDATE inventory SET availability = availability WHERE equipment_id = 1', -20100);
    try_dml('T3 DELETE on SUPPORT_TICKET denied on a weekday',
            'DELETE FROM support_ticket WHERE ticket_id = -1', -20100);
    try_dml('T4 INSERT on RENTAL_ORDER denied on a weekday (compound trigger)',
            q'[INSERT INTO rental_order (order_id, customer_id, equipment_id,
                                         total_amount, rental_duration_days)
               VALUES (990001, 1, 1, 10, 5)]', -20100);
    try_dml('T5 UPDATE on MAINTENANCE_LOG denied on a weekday',
            'UPDATE maintenance_log SET notes = notes WHERE maintenance_id = 1', -20100);

    DBMS_OUTPUT.PUT_LINE('===== 2. WEEKEND (Saturday 12-Dec-2026) =====');
    pkg_rule_clock.set_test_date(DATE '2026-12-12');
    try_dml('T6 INSERT on CUSTOMER allowed on a weekend',
            q'[INSERT INTO customer (customer_id, full_name, email)
               VALUES (990001, 'Rule Test', 'rule.test@example.org')]', 0);
    try_dml('T7 INSERT on RENTAL_ORDER allowed on a weekend (compound trigger)',
            q'[INSERT INTO rental_order (order_id, customer_id, equipment_id,
                                         total_amount, rental_duration_days)
               VALUES (990001, 990001, 1, 10, 5)]', 0);
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('      (weekend test rows rolled back)');

    DBMS_OUTPUT.PUT_LINE('===== 3. PUBLIC HOLIDAYS =====');
    pkg_rule_clock.set_test_date(DATE '2026-12-26');
    try_dml('T8 INSERT on CUSTOMER denied on Boxing Day (a Saturday)',
            q'[INSERT INTO customer (customer_id, full_name, email)
               VALUES (990001, 'Rule Test', 'rule.test@example.org')]', -20101);
    pkg_rule_clock.set_test_date(DATE '2026-12-25');
    try_dml('T9 UPDATE on SUPPORT_TICKET denied on Christmas Day',
            q'[UPDATE support_ticket SET status = status WHERE ticket_id = 1]', -20101);
    pkg_rule_clock.set_test_date(DATE '2027-01-02');
    try_dml('T10 DELETE on INVENTORY denied on 2 Jan 2027 (year change)',
            'DELETE FROM inventory WHERE equipment_id = -1', -20101);

    pkg_rule_clock.clear_test_date;
    ROLLBACK;

    DBMS_OUTPUT.PUT_LINE('===== Audit rows written by this test =====');
    FOR r IN (SELECT audit_id, db_user, TO_CHAR(rule_date, 'DD-Mon-YYYY') AS rule_day,
                     table_name, operation, action_result
              FROM   audit_log
              WHERE  audit_id > v_start_id
              ORDER  BY audit_id)
    LOOP
        DBMS_OUTPUT.PUT_LINE(RPAD(r.audit_id, 6) || RPAD(r.db_user, 16)
            || RPAD(r.rule_day, 13) || RPAD(r.table_name, 17)
            || RPAD(r.operation, 8) || r.action_result);
    END LOOP;
END;
/

DECLARE
    v_customer_id   customer.customer_id%TYPE := -990001;
    v_order_id      rental_order.order_id%TYPE;
    v_max_open      PLS_INTEGER;
    v_created       PLS_INTEGER := 0;
    v_limit_hit     BOOLEAN := FALSE;
    v_available     PLS_INTEGER;
BEGIN
    pkg_rule_clock.set_test_date(DATE '2026-12-12');

    LOOP
        SELECT COUNT(*) INTO v_available
        FROM customer
        WHERE customer_id = v_customer_id;
        EXIT WHEN v_available = 0;
        v_customer_id := v_customer_id - 1;
    END LOOP;

    v_max_open := fn_get_setting('MAX_OPEN_RENTALS', 5);

    SELECT COUNT(*) INTO v_available
    FROM (
        SELECT equipment_id
        FROM inventory
        WHERE availability > 0
        ORDER BY equipment_id
        FETCH FIRST 100 ROWS ONLY
    );

    IF v_available < v_max_open + 1 THEN
        DBMS_OUTPUT.PUT_LINE('SKIP T11: not enough equipment with positive availability.');
    ELSE
        INSERT INTO customer (customer_id, full_name, email)
        VALUES (v_customer_id, 'Phase VI Limit Test',
                'phase6.limit.' || ABS(v_customer_id) || '@example.org');

        FOR item IN (
            SELECT equipment_id
            FROM (
                SELECT equipment_id
                FROM inventory
                WHERE availability > 0
                ORDER BY equipment_id
            )
            WHERE ROWNUM <= v_max_open + 1
        )
        LOOP
            BEGIN
                pkg_toolrent_ops.create_rental_order(
                    v_customer_id, item.equipment_id, 5, 20, v_order_id
                );
                v_created := v_created + 1;
                DBMS_OUTPUT.PUT_LINE('T11 created open rental ' || v_created
                                     || ' of ' || (v_max_open + 1));
            EXCEPTION
                WHEN OTHERS THEN
                    IF SQLCODE = -20102 AND v_created = v_max_open THEN
                        v_limit_hit := TRUE;
                        DBMS_OUTPUT.PUT_LINE('PASS T11: ' || SQLERRM);
                    ELSE
                        DBMS_OUTPUT.PUT_LINE('FAIL T11: unexpected error '
                                             || SQLERRM);
                    END IF;
                    EXIT;
            END;
        END LOOP;

        IF NOT v_limit_hit THEN
            DBMS_OUTPUT.PUT_LINE('FAIL T11: open-rental limit was not enforced.');
        END IF;
    END IF;

    ROLLBACK;
    pkg_rule_clock.clear_test_date;
    DBMS_OUTPUT.PUT_LINE('T11 test data rolled back; audit records retained.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        pkg_rule_clock.clear_test_date;
        RAISE;
END;
/

SELECT audit_id,
       db_user,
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
FETCH FIRST 25 ROWS ONLY;

SELECT action_result, COUNT(*) AS attempts
FROM   audit_log
WHERE  action_time > SYSTIMESTAMP - INTERVAL '15' MINUTE
GROUP  BY action_result;
