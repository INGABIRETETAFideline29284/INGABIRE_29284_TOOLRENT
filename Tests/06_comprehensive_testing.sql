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



SELECT 'CUSTOMER' AS TABLE_NAME, COUNT(*) AS TOTAL_ROWS
FROM CUSTOMER
UNION ALL
SELECT 'INVENTORY', COUNT(*) FROM INVENTORY
UNION ALL
SELECT 'RENTAL_ORDER', COUNT(*) FROM RENTAL_ORDER
UNION ALL
SELECT 'MAINTENANCE_LOG', COUNT(*) FROM MAINTENANCE_LOG
UNION ALL
SELECT 'SUPPORT_TICKET', COUNT(*) FROM SUPPORT_TICKET;


DECLARE
    v_customer_id CUSTOMER.CUSTOMER_ID%TYPE;
    v_equipment_id INVENTORY.EQUIPMENT_ID%TYPE;

    v_function_total NUMBER;
    v_sql_total NUMBER;

    v_function_availability INVENTORY.AVAILABILITY%TYPE;
    v_sql_availability INVENTORY.AVAILABILITY%TYPE;

    v_function_tickets NUMBER;
    v_sql_tickets NUMBER;

    v_function_average NUMBER;
    v_sql_average NUMBER;
BEGIN
    SELECT CUSTOMER_ID
    INTO v_customer_id
    FROM CUSTOMER
    WHERE ROWNUM = 1;

    SELECT EQUIPMENT_ID
    INTO v_equipment_id
    FROM INVENTORY
    WHERE ROWNUM = 1;

    v_function_total :=
        FN_CUSTOMER_RENTAL_TOTAL(v_customer_id);

    SELECT NVL(SUM(TOTAL_AMOUNT), 0)
    INTO v_sql_total
    FROM RENTAL_ORDER
    WHERE CUSTOMER_ID = v_customer_id;

    IF v_function_total = v_sql_total THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Customer rental total matches SQL.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Customer rental total does not match.'
        );
    END IF;

    v_function_availability :=
        FN_EQUIPMENT_AVAILABILITY(v_equipment_id);

    SELECT AVAILABILITY
    INTO v_sql_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    IF (v_function_availability = v_sql_availability)
       OR (v_function_availability IS NULL
           AND v_sql_availability IS NULL) THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Equipment availability matches SQL.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Equipment availability does not match.'
        );
    END IF;

    v_function_tickets :=
        FN_OPEN_TICKET_COUNT(v_customer_id);

    SELECT COUNT(*)
    INTO v_sql_tickets
    FROM SUPPORT_TICKET
    WHERE CUSTOMER_ID = v_customer_id
      AND STATUS IN ('Open', 'In Progress');

    IF v_function_tickets = v_sql_tickets THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Open ticket count matches SQL.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Open ticket count does not match.'
        );
    END IF;

    v_function_average := FN_AVERAGE_RESOLUTION();

    SELECT AVG(RESOLUTION_TIME_HOURS)
    INTO v_sql_average
    FROM SUPPORT_TICKET
    WHERE STATUS = 'Resolved';

    IF (v_function_average = v_sql_average)
       OR (v_function_average IS NULL
           AND v_sql_average IS NULL) THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Average resolution matches SQL.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Average resolution does not match.'
        );
    END IF;
END;
/


DECLARE
    v_customer_id CUSTOMER.CUSTOMER_ID%TYPE;
    v_equipment_id INVENTORY.EQUIPMENT_ID%TYPE;
    v_order_id RENTAL_ORDER.ORDER_ID%TYPE;

    v_before INVENTORY.AVAILABILITY%TYPE;
    v_after INVENTORY.AVAILABILITY%TYPE;
    v_order_count NUMBER;
BEGIN
    SELECT CUSTOMER_ID
    INTO v_customer_id
    FROM CUSTOMER
    WHERE ROWNUM = 1;

    SELECT EQUIPMENT_ID, AVAILABILITY
    INTO v_equipment_id, v_before
    FROM INVENTORY
    WHERE AVAILABILITY > 0
      AND ROWNUM = 1;

    SAVEPOINT test_rental_start;

    PKG_TOOLRENT_OPS.CREATE_RENTAL_ORDER(
        v_customer_id,
        v_equipment_id,
        2,
        100,
        v_order_id
    );

    SELECT AVAILABILITY
    INTO v_after
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    SELECT COUNT(*)
    INTO v_order_count
    FROM RENTAL_ORDER
    WHERE ORDER_ID = v_order_id;

    IF v_order_count = 1 AND v_after = v_before - 1 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Rental created and availability decreased.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Rental creation result is incorrect.'
        );
    END IF;

    ROLLBACK TO test_rental_start;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Test rental changes rolled back.'
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO test_rental_start;
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Rental creation test: ' || SQLERRM
        );
END;
/


DECLARE
    v_customer_id CUSTOMER.CUSTOMER_ID%TYPE;
    v_equipment_id INVENTORY.EQUIPMENT_ID%TYPE;
    v_order_id RENTAL_ORDER.ORDER_ID%TYPE;
BEGIN
    SELECT CUSTOMER_ID
    INTO v_customer_id
    FROM CUSTOMER
    WHERE ROWNUM = 1;

    SELECT EQUIPMENT_ID
    INTO v_equipment_id
    FROM INVENTORY
    WHERE AVAILABILITY > 0
      AND ROWNUM = 1;

    BEGIN
        PKG_TOOLRENT_OPS.CREATE_RENTAL_ORDER(
            v_customer_id,
            v_equipment_id,
            0,
            100,
            v_order_id
        );

        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Invalid duration was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Invalid duration rejected.'
            );
    END;
END;
/


PROMPT TEST 5: MAINTENANCE RECORDING

DECLARE
    v_equipment_id INVENTORY.EQUIPMENT_ID%TYPE;
    v_maintenance_id MAINTENANCE_LOG.MAINTENANCE_ID%TYPE;
BEGIN
    SELECT EQUIPMENT_ID
    INTO v_equipment_id
    FROM INVENTORY
    WHERE ROWNUM = 1;

    SAVEPOINT test_maintenance_start;

    PKG_TOOLRENT_OPS.RECORD_MAINTENANCE(
        v_equipment_id,
        'Comprehensive testing maintenance record',
        50,
        TRUNC(SYSDATE) + 30,
        v_maintenance_id
    );

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Maintenance record created. ID: ' ||
        v_maintenance_id
    );

    ROLLBACK TO test_maintenance_start;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Maintenance test changes rolled back.'
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO test_maintenance_start;
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Maintenance test: ' || SQLERRM
        );
END;
/


DECLARE
    v_ticket_id SUPPORT_TICKET.TICKET_ID%TYPE;
BEGIN
    SELECT TICKET_ID
    INTO v_ticket_id
    FROM SUPPORT_TICKET
    WHERE ROWNUM = 1;

    BEGIN
        PKG_TOOLRENT_OPS.UPDATE_TICKET_STATUS(
            v_ticket_id,
            'Invalid Status'
        );

        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Invalid ticket status was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Invalid ticket status rejected.'
            );
    END;
END;
/


BEGIN
    PR_BULK_RENTAL_REVIEW(50);

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Explicit cursor completed.'
    );
END;
/


DECLARE
    v_customer_id CUSTOMER.CUSTOMER_ID%TYPE;
    v_equipment_id INVENTORY.EQUIPMENT_ID%TYPE;
    v_order_id RENTAL_ORDER.ORDER_ID%TYPE;

    v_before INVENTORY.AVAILABILITY%TYPE;
    v_after INVENTORY.AVAILABILITY%TYPE;
    v_order_count NUMBER;
BEGIN
    SELECT CUSTOMER_ID
    INTO v_customer_id
    FROM CUSTOMER
    WHERE ROWNUM = 1;

    SELECT EQUIPMENT_ID, AVAILABILITY
    INTO v_equipment_id, v_before
    FROM INVENTORY
    WHERE AVAILABILITY > 0
      AND ROWNUM = 1;

    SAVEPOINT workflow_start;

    BEGIN
        PKG_TOOLRENT_OPS.CREATE_RENTAL_ORDER(
            v_customer_id,
            v_equipment_id,
            2,
            100,
            v_order_id
        );

        RAISE_APPLICATION_ERROR(
            -20991,
            'Simulated workflow failure.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20991 THEN
                ROLLBACK TO workflow_start;
            ELSE
                RAISE;
            END IF;
    END;

    SELECT AVAILABILITY
    INTO v_after
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    SELECT COUNT(*)
    INTO v_order_count
    FROM RENTAL_ORDER
    WHERE ORDER_ID = v_order_id;

    IF v_after = v_before AND v_order_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Failed workflow left no partial changes.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Transaction rollback verification failed.'
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO workflow_start;
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Rollback test: ' || SQLERRM
        );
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
