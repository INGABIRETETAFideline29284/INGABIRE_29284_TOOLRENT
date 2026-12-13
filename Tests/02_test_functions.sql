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
    v_customer_id CUSTOMER.CUSTOMER_ID%TYPE;
    v_function_total NUMBER;
    v_expected_total NUMBER;
BEGIN
    SELECT MIN(CUSTOMER_ID)
    INTO v_customer_id
    FROM CUSTOMER;

    IF v_customer_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20950,
            'Test cannot run: no customer exists.'
        );
    END IF;

    v_function_total :=
        FN_CUSTOMER_RENTAL_TOTAL(v_customer_id);

    SELECT NVL(SUM(TOTAL_AMOUNT), 0)
    INTO v_expected_total
    FROM RENTAL_ORDER
    WHERE CUSTOMER_ID = v_customer_id;

    IF v_function_total <> v_expected_total THEN
        RAISE_APPLICATION_ERROR(
            -20951,
            'TEST FAILED: customer rental total is incorrect.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Customer rental total matches SQL calculation.'
    );
END;
/


DECLARE
    v_equipment_id INVENTORY.EQUIPMENT_ID%TYPE;
    v_function_availability INVENTORY.AVAILABILITY%TYPE;
    v_expected_availability INVENTORY.AVAILABILITY%TYPE;
BEGIN
    SELECT MIN(EQUIPMENT_ID)
    INTO v_equipment_id
    FROM INVENTORY;

    IF v_equipment_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20952,
            'Test cannot run: no equipment exists.'
        );
    END IF;

    v_function_availability :=
        FN_EQUIPMENT_AVAILABILITY(v_equipment_id);

    SELECT AVAILABILITY
    INTO v_expected_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = v_equipment_id;

    IF v_function_availability IS NULL
       AND v_expected_availability IS NULL THEN
        NULL;
    ELSIF v_function_availability IS NULL
       OR v_expected_availability IS NULL
       OR v_function_availability <> v_expected_availability THEN
        RAISE_APPLICATION_ERROR(
            -20953,
            'TEST FAILED: equipment availability is incorrect.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Equipment availability matches inventory.'
    );
END;
/


DECLARE
    v_customer_id CUSTOMER.CUSTOMER_ID%TYPE;
    v_function_count NUMBER;
    v_expected_count NUMBER;
BEGIN
    SELECT MIN(CUSTOMER_ID)
    INTO v_customer_id
    FROM CUSTOMER;

    IF v_customer_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20954,
            'Test cannot run: no customer exists.'
        );
    END IF;

    v_function_count :=
        FN_OPEN_TICKET_COUNT(v_customer_id);

    SELECT COUNT(*)
    INTO v_expected_count
    FROM SUPPORT_TICKET
    WHERE CUSTOMER_ID = v_customer_id
      AND STATUS IN ('Open', 'In Progress');

    IF v_function_count <> v_expected_count THEN
        RAISE_APPLICATION_ERROR(
            -20955,
            'TEST FAILED: open ticket count is incorrect.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Open ticket count matches SQL calculation.'
    );
END;
/


DECLARE
    v_function_average NUMBER;
    v_expected_average NUMBER;
BEGIN
    v_function_average := FN_AVERAGE_RESOLUTION();

    SELECT AVG(RESOLUTION_TIME_HOURS)
    INTO v_expected_average
    FROM SUPPORT_TICKET
    WHERE STATUS = 'Resolved';

    IF v_function_average IS NULL
       AND v_expected_average IS NULL THEN
        NULL;
    ELSIF v_function_average IS NULL
       OR v_expected_average IS NULL
       OR ABS(v_function_average - v_expected_average) > 0.000001 THEN
        RAISE_APPLICATION_ERROR(
            -20956,
            'TEST FAILED: average resolution time is incorrect.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Average resolution time matches SQL calculation.'
    );
END;
/


DECLARE
    v_result NUMBER;
BEGIN
    v_result := FN_CUSTOMER_RENTAL_TOTAL(NULL);

    RAISE_APPLICATION_ERROR(
        -20957,
        'TEST FAILED: NULL customer ID was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20041 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: NULL customer ID correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


DECLARE
    v_result NUMBER;
BEGIN
    v_result := FN_CUSTOMER_RENTAL_TOTAL(-1);

    RAISE_APPLICATION_ERROR(
        -20958,
        'TEST FAILED: nonexistent customer was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20042 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Nonexistent customer correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


DECLARE
    v_result INVENTORY.AVAILABILITY%TYPE;
BEGIN
    v_result := FN_EQUIPMENT_AVAILABILITY(NULL);

    RAISE_APPLICATION_ERROR(
        -20959,
        'TEST FAILED: NULL equipment ID was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20051 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: NULL equipment ID correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


DECLARE
    v_result INVENTORY.AVAILABILITY%TYPE;
BEGIN
    v_result := FN_EQUIPMENT_AVAILABILITY(-1);

    RAISE_APPLICATION_ERROR(
        -20960,
        'TEST FAILED: nonexistent equipment was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20052 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Nonexistent equipment correctly rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


DECLARE
    v_result NUMBER;
BEGIN
    v_result := FN_OPEN_TICKET_COUNT(NULL);

    RAISE_APPLICATION_ERROR(
        -20961,
        'TEST FAILED: NULL customer ID was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20061 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: NULL ticket-count customer ID rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


DECLARE
    v_result NUMBER;
BEGIN
    v_result := FN_OPEN_TICKET_COUNT(-1);

    RAISE_APPLICATION_ERROR(
        -20962,
        'TEST FAILED: nonexistent customer was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20062 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Nonexistent ticket-count customer rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/


DECLARE
    v_customer_id CUSTOMER.CUSTOMER_ID%TYPE;
    v_total NUMBER;
BEGIN
    SELECT MIN(c.CUSTOMER_ID)
    INTO v_customer_id
    FROM CUSTOMER c
    WHERE NOT EXISTS (
        SELECT 1
        FROM RENTAL_ORDER r
        WHERE r.CUSTOMER_ID = c.CUSTOMER_ID
    );

    IF v_customer_id IS NULL THEN
        DBMS_OUTPUT.PUT_LINE(
            'SKIP: Every customer already has a rental order.'
        );
    ELSE
        v_total := FN_CUSTOMER_RENTAL_TOTAL(v_customer_id);

        IF v_total <> 0 THEN
            RAISE_APPLICATION_ERROR(
                -20963,
                'TEST FAILED: customer without rentals did not return zero.'
            );
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            'PASS: Customer without rental orders returns zero.'
        );
    END IF;
END;
/


SELECT
    FN_CUSTOMER_RENTAL_TOTAL(
        (SELECT MIN(CUSTOMER_ID) FROM CUSTOMER)
    ) AS CUSTOMER_RENTAL_TOTAL
FROM DUAL;

SELECT
    FN_EQUIPMENT_AVAILABILITY(
        (SELECT MIN(EQUIPMENT_ID) FROM INVENTORY)
    ) AS EQUIPMENT_AVAILABILITY
FROM DUAL;

SELECT
    FN_OPEN_TICKET_COUNT(
        (SELECT MIN(CUSTOMER_ID) FROM CUSTOMER)
    ) AS OPEN_TICKET_COUNT
FROM DUAL;

SELECT
    FN_AVERAGE_RESOLUTION() AS AVERAGE_RESOLUTION_HOURS
FROM DUAL;
