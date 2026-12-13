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
    v_customer_id CUSTOMER.CUSTOMER_ID%TYPE;
    v_equipment_id INVENTORY.EQUIPMENT_ID%TYPE;
    v_ticket_id SUPPORT_TICKET.TICKET_ID%TYPE;

    v_order_id RENTAL_ORDER.ORDER_ID%TYPE;
    v_maintenance_id MAINTENANCE_LOG.MAINTENANCE_ID%TYPE;

    v_initial_availability INVENTORY.AVAILABILITY%TYPE;
    v_current_availability INVENTORY.AVAILABILITY%TYPE;

    v_old_status SUPPORT_TICKET.STATUS%TYPE;
    v_new_status SUPPORT_TICKET.STATUS%TYPE;
    v_actual_status SUPPORT_TICKET.STATUS%TYPE;

    v_rental_total NUMBER;
    v_expected_total NUMBER;

    v_ticket_count NUMBER;
    v_expected_ticket_count NUMBER;

    v_average_hours NUMBER;
    v_return_date RENTAL_ORDER.RETURN_DATE%TYPE;

    v_count NUMBER;
BEGIN
    SAVEPOINT sp_package_test;


    SELECT MIN(CUSTOMER_ID)
    INTO v_customer_id
    FROM CUSTOMER;

    SELECT MIN(EQUIPMENT_ID)
    INTO v_equipment_id
    FROM INVENTORY
    WHERE AVAILABILITY > 0;

    SELECT MIN(TICKET_ID)
    INTO v_ticket_id
    FROM SUPPORT_TICKET;

    IF v_customer_id IS NULL
       OR v_equipment_id IS NULL
       OR v_ticket_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20801,
            'Package test requires a customer, available equipment, and a ticket.'
        );
    END IF;

    SELECT AVAILABILITY
    INTO v_initial_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;


    PKG_TOOLRENT_OPS.CREATE_RENTAL_ORDER(
        v_customer_id,
        v_equipment_id,
        1,
        100,
        v_order_id
    );

    SELECT COUNT(*)
    INTO v_count
    FROM RENTAL_ORDER
    WHERE ORDER_ID = v_order_id;

    SELECT AVAILABILITY
    INTO v_current_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    IF v_count <> 1
       OR v_current_availability <> v_initial_availability - 1 THEN
        RAISE_APPLICATION_ERROR(
            -20802,
            'Package rental creation test failed.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Package CREATE_RENTAL_ORDER.'
    );


    PKG_TOOLRENT_OPS.RETURN_RENTAL_ORDER(
        v_order_id,
        SYSTIMESTAMP
    );

    SELECT RETURN_DATE
    INTO v_return_date
    FROM RENTAL_ORDER
    WHERE ORDER_ID = v_order_id;

    SELECT AVAILABILITY
    INTO v_current_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    IF v_return_date IS NULL
       OR v_current_availability <> v_initial_availability THEN
        RAISE_APPLICATION_ERROR(
            -20803,
            'Package rental return test failed.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Package RETURN_RENTAL_ORDER.'
    );


    PKG_TOOLRENT_OPS.RECORD_MAINTENANCE(
        v_equipment_id,
        'Package maintenance test',
        0,
        TRUNC(SYSDATE) + 30,
        v_maintenance_id
    );

    SELECT COUNT(*)
    INTO v_count
    FROM MAINTENANCE_LOG
    WHERE MAINTENANCE_ID = v_maintenance_id;

    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20804,
            'Package maintenance test failed.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Package RECORD_MAINTENANCE.'
    );


    SELECT STATUS
    INTO v_old_status
    FROM SUPPORT_TICKET
    WHERE TICKET_ID = v_ticket_id;

    IF v_old_status = 'Resolved' THEN
        v_new_status := 'Open';
    ELSE
        v_new_status := 'Resolved';
    END IF;

    PKG_TOOLRENT_OPS.UPDATE_TICKET_STATUS(
        v_ticket_id,
        v_new_status
    );

    SELECT STATUS
    INTO v_actual_status
    FROM SUPPORT_TICKET
    WHERE TICKET_ID = v_ticket_id;

    IF v_actual_status <> v_new_status THEN
        RAISE_APPLICATION_ERROR(
            -20805,
            'Package ticket status update test failed.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Package UPDATE_TICKET_STATUS.'
    );


    v_rental_total :=
        PKG_TOOLRENT_OPS.CUSTOMER_RENTAL_TOTAL(v_customer_id);

    SELECT NVL(SUM(TOTAL_AMOUNT), 0)
    INTO v_expected_total
    FROM RENTAL_ORDER
    WHERE CUSTOMER_ID = v_customer_id;

    IF v_rental_total <> v_expected_total THEN
        RAISE_APPLICATION_ERROR(
            -20806,
            'Package customer rental total test failed.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Package CUSTOMER_RENTAL_TOTAL.'
    );


    v_current_availability :=
        PKG_TOOLRENT_OPS.EQUIPMENT_AVAILABILITY(v_equipment_id);

    SELECT AVAILABILITY
    INTO v_initial_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    IF v_current_availability <> v_initial_availability THEN
        RAISE_APPLICATION_ERROR(
            -20807,
            'Package equipment availability test failed.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Package EQUIPMENT_AVAILABILITY.'
    );


    v_ticket_count :=
        PKG_TOOLRENT_OPS.OPEN_TICKET_COUNT(v_customer_id);

    SELECT COUNT(*)
    INTO v_expected_ticket_count
    FROM SUPPORT_TICKET
    WHERE CUSTOMER_ID = v_customer_id
      AND STATUS IN ('Open', 'In Progress');

    IF v_ticket_count <> v_expected_ticket_count THEN
        RAISE_APPLICATION_ERROR(
            -20808,
            'Package open ticket count test failed.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Package OPEN_TICKET_COUNT.'
    );


    v_average_hours :=
        PKG_TOOLRENT_OPS.AVERAGE_RESOLUTION();

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Package AVERAGE_RESOLUTION executed.'
    );

    IF v_average_hours IS NULL THEN
        DBMS_OUTPUT.PUT_LINE(
            'INFO: No resolved-ticket average is available.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'Average resolved-ticket hours: ' ||
            TO_CHAR(v_average_hours)
        );
    END IF;


    BEGIN
        PKG_TOOLRENT_OPS.UPDATE_TICKET_STATUS(
            v_ticket_id,
            'Invalid Status'
        );

        RAISE_APPLICATION_ERROR(
            -20809,
            'TEST FAILED: package accepted an invalid status.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20031 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: Package rejected an invalid ticket status.'
                );
            ELSE
                RAISE;
            END IF;
    END;


    ROLLBACK TO sp_package_test;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: All package test changes rolled back.'
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_package_test;

        DBMS_OUTPUT.PUT_LINE(
            'PACKAGE TEST FAILED: ' || SQLERRM
        );

        RAISE;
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
