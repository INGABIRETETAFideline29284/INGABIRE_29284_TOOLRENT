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
    v_order_id RENTAL_ORDER.ORDER_ID%TYPE;
    v_initial_availability INVENTORY.AVAILABILITY%TYPE;
    v_final_availability INVENTORY.AVAILABILITY%TYPE;
    v_return_date RENTAL_ORDER.RETURN_DATE%TYPE;
    v_count NUMBER;
BEGIN
    SELECT MIN(CUSTOMER_ID)
    INTO v_customer_id
    FROM CUSTOMER;

    SELECT MIN(EQUIPMENT_ID)
    INTO v_equipment_id
    FROM INVENTORY
    WHERE AVAILABILITY > 0;

    IF v_customer_id IS NULL OR v_equipment_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20990,
            'Test cannot run: no customer or available equipment found.'
        );
    END IF;

    SELECT AVAILABILITY
    INTO v_initial_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    PR_CREATE_RENTAL_ORDER(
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

    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20991,
            'TEST FAILED: rental order was not inserted.'
        );
    END IF;

    SELECT AVAILABILITY
    INTO v_final_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    IF v_final_availability <> v_initial_availability - 1 THEN
        RAISE_APPLICATION_ERROR(
            -20992,
            'TEST FAILED: equipment availability was not reduced.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Rental order created and availability reduced.'
    );

    PR_RETURN_RENTAL_ORDER(
        v_order_id,
        SYSTIMESTAMP
    );

    SELECT RETURN_DATE
    INTO v_return_date
    FROM RENTAL_ORDER
    WHERE ORDER_ID = v_order_id;

    SELECT AVAILABILITY
    INTO v_final_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    IF v_return_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20993,
            'TEST FAILED: return date was not recorded.'
        );
    END IF;

    IF v_final_availability <> v_initial_availability THEN
        RAISE_APPLICATION_ERROR(
            -20994,
            'TEST FAILED: equipment availability was not restored.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Rental returned and availability restored.'
    );

    BEGIN
        PR_RETURN_RENTAL_ORDER(
            v_order_id,
            SYSTIMESTAMP
        );

        RAISE_APPLICATION_ERROR(
            -20995,
            'TEST FAILED: duplicate return was accepted.'
        );
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20012 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: Duplicate return correctly rejected.'
                );
            ELSE
                RAISE;
            END IF;
    END;

    ROLLBACK;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Rental test changes rolled back.'
    );
END;
/


DECLARE
    v_equipment_id INVENTORY.EQUIPMENT_ID%TYPE;
    v_maintenance_id MAINTENANCE_LOG.MAINTENANCE_ID%TYPE;
    v_count NUMBER;
    v_last_maintenance INVENTORY.LAST_MAINTENANCE%TYPE;
BEGIN
    SELECT MIN(EQUIPMENT_ID)
    INTO v_equipment_id
    FROM INVENTORY;

    IF v_equipment_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20996,
            'Test cannot run: no equipment record exists.'
        );
    END IF;

    PR_RECORD_MAINTENANCE(
        v_equipment_id,
        'Phase V procedure test',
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
            -20997,
            'TEST FAILED: maintenance record was not inserted.'
        );
    END IF;

    SELECT LAST_MAINTENANCE
    INTO v_last_maintenance
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    IF v_last_maintenance IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20998,
            'TEST FAILED: inventory maintenance date was not updated.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Maintenance record created and inventory updated.'
    );

    ROLLBACK;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Maintenance test changes rolled back.'
    );
END;
/


DECLARE
    v_ticket_id SUPPORT_TICKET.TICKET_ID%TYPE;
    v_old_status SUPPORT_TICKET.STATUS%TYPE;
    v_new_status SUPPORT_TICKET.STATUS%TYPE;
    v_actual_status SUPPORT_TICKET.STATUS%TYPE;
BEGIN
    SELECT MIN(TICKET_ID)
    INTO v_ticket_id
    FROM SUPPORT_TICKET;

    IF v_ticket_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20999,
            'Test cannot run: no support ticket exists.'
        );
    END IF;

    SELECT STATUS
    INTO v_old_status
    FROM SUPPORT_TICKET
    WHERE TICKET_ID = v_ticket_id;

    IF v_old_status = 'Resolved' THEN
        v_new_status := 'Open';
    ELSE
        v_new_status := 'Resolved';
    END IF;

    PR_UPDATE_TICKET_STATUS(
        v_ticket_id,
        v_new_status
    );

    SELECT STATUS
    INTO v_actual_status
    FROM SUPPORT_TICKET
    WHERE TICKET_ID = v_ticket_id;

    IF v_actual_status <> v_new_status THEN
        RAISE_APPLICATION_ERROR(
            -20989,
            'TEST FAILED: ticket status was not updated.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Support ticket status updated successfully.'
    );

    ROLLBACK;

    SELECT STATUS
    INTO v_actual_status
    FROM SUPPORT_TICKET
    WHERE TICKET_ID = v_ticket_id;

    IF v_actual_status <> v_old_status THEN
        RAISE_APPLICATION_ERROR(
            -20988,
            'TEST FAILED: ticket status was not restored by rollback.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Ticket status restored after rollback.'
    );
END;
/


DECLARE
    v_order_id RENTAL_ORDER.ORDER_ID%TYPE;
BEGIN
    PR_CREATE_RENTAL_ORDER(
        NULL,
        NULL,
        0,
        100,
        v_order_id
    );

    RAISE_APPLICATION_ERROR(
        -20987,
        'TEST FAILED: invalid rental duration was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20001 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Invalid rental duration correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


DECLARE
    v_order_id RENTAL_ORDER.ORDER_ID%TYPE;
BEGIN
    PR_CREATE_RENTAL_ORDER(
        NULL,
        NULL,
        1,
        -100,
        v_order_id
    );

    RAISE_APPLICATION_ERROR(
        -20986,
        'TEST FAILED: negative rental amount was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20002 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Negative rental amount correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


BEGIN
    PR_RETURN_RENTAL_ORDER(
        -1,
        SYSTIMESTAMP
    );

    RAISE_APPLICATION_ERROR(
        -20985,
        'TEST FAILED: nonexistent rental order was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20011 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Nonexistent rental order correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


DECLARE
    v_maintenance_id MAINTENANCE_LOG.MAINTENANCE_ID%TYPE;
BEGIN
    PR_RECORD_MAINTENANCE(
        NULL,
        'Invalid cost test',
        -50,
        TRUNC(SYSDATE) + 30,
        v_maintenance_id
    );

    RAISE_APPLICATION_ERROR(
        -20984,
        'TEST FAILED: negative maintenance cost was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20021 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Negative maintenance cost correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


BEGIN
    PR_UPDATE_TICKET_STATUS(
        NULL,
        'Invalid Status'
    );

    RAISE_APPLICATION_ERROR(
        -20983,
        'TEST FAILED: invalid ticket status was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20031 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Invalid ticket status correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


BEGIN
    PR_UPDATE_TICKET_STATUS(
        -1,
        'Resolved'
    );

    RAISE_APPLICATION_ERROR(
        -20982,
        'TEST FAILED: nonexistent ticket was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20032 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Nonexistent support ticket correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


DECLARE
    v_maintenance_id MAINTENANCE_LOG.MAINTENANCE_ID%TYPE;
BEGIN
    PR_RECORD_MAINTENANCE(
        -1,
        'Nonexistent equipment test',
        0,
        TRUNC(SYSDATE) + 30,
        v_maintenance_id
    );

    RAISE_APPLICATION_ERROR(
        -20981,
        'TEST FAILED: nonexistent equipment was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20023 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Nonexistent equipment correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


DECLARE
    v_customer_id CUSTOMER.CUSTOMER_ID%TYPE;
    v_equipment_id INVENTORY.EQUIPMENT_ID%TYPE;
    v_order_id RENTAL_ORDER.ORDER_ID%TYPE;
BEGIN
    SELECT MIN(CUSTOMER_ID)
    INTO v_customer_id
    FROM CUSTOMER;

    SELECT MIN(EQUIPMENT_ID)
    INTO v_equipment_id
    FROM INVENTORY
    WHERE AVAILABILITY IS NULL;

    IF v_equipment_id IS NULL THEN
        DBMS_OUTPUT.PUT_LINE(
            'SKIP: No equipment with NULL availability exists.'
        );
    ELSE
        BEGIN
            PR_CREATE_RENTAL_ORDER(
                v_customer_id,
                v_equipment_id,
                1,
                100,
                v_order_id
            );

            RAISE_APPLICATION_ERROR(
                -20980,
                'TEST FAILED: unknown availability was accepted.'
            );

        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE = -20005 THEN
                    DBMS_OUTPUT.PUT_LINE(
                        'PASS: Unknown equipment availability rejected.'
                    );
                ELSE
                    RAISE;
                END IF;
        END;
    END IF;
END;
/


DECLARE
    v_customer_id CUSTOMER.CUSTOMER_ID%TYPE;
    v_equipment_id INVENTORY.EQUIPMENT_ID%TYPE;
    v_order_id RENTAL_ORDER.ORDER_ID%TYPE;
BEGIN
    SELECT MIN(CUSTOMER_ID)
    INTO v_customer_id
    FROM CUSTOMER;

    SELECT MIN(EQUIPMENT_ID)
    INTO v_equipment_id
    FROM INVENTORY
    WHERE AVAILABILITY = 0;

    IF v_equipment_id IS NULL THEN
        DBMS_OUTPUT.PUT_LINE(
            'SKIP: No equipment with zero availability exists.'
        );
    ELSE
        BEGIN
            PR_CREATE_RENTAL_ORDER(
                v_customer_id,
                v_equipment_id,
                1,
                100,
                v_order_id
            );

            RAISE_APPLICATION_ERROR(
                -20979,
                'TEST FAILED: unavailable equipment was accepted.'
            );

        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE = -20006 THEN
                    DBMS_OUTPUT.PUT_LINE(
                        'PASS: Zero equipment availability rejected.'
                    );
                ELSE
                    RAISE;
                END IF;
        END;
    END IF;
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
