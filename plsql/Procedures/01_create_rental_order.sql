/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

CREATE OR REPLACE PROCEDURE PR_CREATE_RENTAL_ORDER
(
    p_customer_id IN CUSTOMER.CUSTOMER_ID%TYPE,
    p_equipment_id IN INVENTORY.EQUIPMENT_ID%TYPE,
    p_rental_duration_days IN RENTAL_ORDER.RENTAL_DURATION_DAYS%TYPE,
    p_total_amount IN RENTAL_ORDER.TOTAL_AMOUNT%TYPE,
    p_order_id OUT RENTAL_ORDER.ORDER_ID%TYPE
)
AS
    v_count NUMBER;
    v_availability INVENTORY.AVAILABILITY%TYPE;
BEGIN
    SAVEPOINT sp_create_rental_order;

    p_order_id := NULL;

    IF p_rental_duration_days IS NULL
       OR p_rental_duration_days <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Rental duration must be greater than zero.'
        );
    END IF;

    IF p_total_amount IS NULL
       OR p_total_amount < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'Rental amount cannot be negative or NULL.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM CUSTOMER
    WHERE CUSTOMER_ID = p_customer_id;

    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'Customer does not exist.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM INVENTORY
    WHERE EQUIPMENT_ID = p_equipment_id;

    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'Equipment does not exist.'
        );
    END IF;

    SELECT AVAILABILITY
    INTO v_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = p_equipment_id;

    IF v_availability IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'Equipment availability is unknown. Rental cannot proceed.'
        );
    END IF;

    IF v_availability <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'Equipment is currently unavailable.'
        );
    END IF;

    UPDATE INVENTORY
    SET AVAILABILITY = AVAILABILITY - 1
    WHERE EQUIPMENT_ID = p_equipment_id
      AND AVAILABILITY > 0;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'Equipment is no longer available.'
        );
    END IF;

    p_order_id := SEQ_RENTAL_ORDER_ID.NEXTVAL;

    INSERT INTO RENTAL_ORDER
    (
        ORDER_ID,
        CUSTOMER_ID,
        EQUIPMENT_ID,
        ORDER_DATE,
        RETURN_DATE,
        TOTAL_AMOUNT,
        RENTAL_DURATION_DAYS
    )
    VALUES
    (
        p_order_id,
        p_customer_id,
        p_equipment_id,
        SYSTIMESTAMP,
        NULL,
        p_total_amount,
        p_rental_duration_days
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_create_rental_order;
        p_order_id := NULL;
        RAISE;
END;
/
