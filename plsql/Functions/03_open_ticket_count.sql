/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
*/

CREATE OR REPLACE FUNCTION FN_OPEN_TICKET_COUNT
(
    p_customer_id IN CUSTOMER.CUSTOMER_ID%TYPE
)
RETURN NUMBER
AS
    v_customer_count NUMBER;
    v_ticket_count NUMBER;
BEGIN
    IF p_customer_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20061,
            'Customer ID cannot be NULL.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_customer_count
    FROM CUSTOMER
    WHERE CUSTOMER_ID = p_customer_id;

    IF v_customer_count = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20062,
            'Customer does not exist.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_ticket_count
    FROM SUPPORT_TICKET
    WHERE CUSTOMER_ID = p_customer_id
      AND STATUS IN ('Open', 'In Progress');

    RETURN v_ticket_count;

EXCEPTION
    WHEN OTHERS THEN
        RAISE;
END;
/
