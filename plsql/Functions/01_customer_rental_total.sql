/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
*/

CREATE OR REPLACE FUNCTION FN_CUSTOMER_RENTAL_TOTAL
(
    p_customer_id IN CUSTOMER.CUSTOMER_ID%TYPE
)
RETURN NUMBER
AS
    v_customer_count NUMBER;
    v_total NUMBER;
BEGIN
    IF p_customer_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20041,
            'Customer ID cannot be NULL.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_customer_count
    FROM CUSTOMER
    WHERE CUSTOMER_ID = p_customer_id;

    IF v_customer_count = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20042,
            'Customer does not exist.'
        );
    END IF;

    SELECT NVL(SUM(TOTAL_AMOUNT), 0)
    INTO v_total
    FROM RENTAL_ORDER
    WHERE CUSTOMER_ID = p_customer_id;

    RETURN v_total;

EXCEPTION
    WHEN OTHERS THEN
        RAISE;
END;
/
