/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
CREATE OR REPLACE PROCEDURE PR_RETURN_RENTAL_ORDER
(
    p_order_id IN RENTAL_ORDER.ORDER_ID%TYPE,
    p_return_date IN RENTAL_ORDER.RETURN_DATE%TYPE
)
AS
    v_equipment_id RENTAL_ORDER.EQUIPMENT_ID%TYPE;
    v_order_date RENTAL_ORDER.ORDER_DATE%TYPE;
    v_existing_return_date RENTAL_ORDER.RETURN_DATE%TYPE;
BEGIN
    SAVEPOINT sp_return_rental_order;

    IF p_return_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20013,
            'Return date cannot be NULL.'
        );
    END IF;

    SELECT EQUIPMENT_ID, ORDER_DATE, RETURN_DATE
    INTO v_equipment_id, v_order_date, v_existing_return_date
    FROM RENTAL_ORDER
    WHERE ORDER_ID = p_order_id
    FOR UPDATE;

    IF v_existing_return_date IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(
            -20012,
            'This rental order has already been returned.'
        );
    END IF;

    IF p_return_date < v_order_date THEN
        RAISE_APPLICATION_ERROR(
            -20014,
            'Return date cannot be earlier than the rental date.'
        );
    END IF;

    UPDATE INVENTORY
    SET AVAILABILITY = AVAILABILITY + 1
    WHERE EQUIPMENT_ID = v_equipment_id
      AND AVAILABILITY IS NOT NULL;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20015,
            'Equipment availability is unknown. Return could not be completed.'
        );
    END IF;

    UPDATE RENTAL_ORDER
    SET RETURN_DATE = p_return_date
    WHERE ORDER_ID = p_order_id;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_return_rental_order;

        RAISE_APPLICATION_ERROR(
            -20011,
            'Rental order does not exist.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO sp_return_rental_order;
        RAISE;
END;
/
