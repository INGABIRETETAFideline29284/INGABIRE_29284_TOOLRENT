/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SET SERVEROUTPUT ON;

BEGIN
    INSERT INTO customer (customer_id, full_name, email)
    VALUES (1, 'Duplicate Customer', 'duplicate@example.org');
    DBMS_OUTPUT.PUT_LINE('TEST 1 FAILED: duplicate primary key accepted.');
    ROLLBACK;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('TEST 1 PASSED (PK)      : ' || SQLERRM);
        ROLLBACK;
END;
/

DECLARE
    e_parent_missing EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_parent_missing, -2291);
BEGIN
    INSERT INTO rental_order (order_id, customer_id, equipment_id,
                              order_date, total_amount, rental_duration_days)
    VALUES (999901, 999999, 1, SYSTIMESTAMP, 100, 5);
    DBMS_OUTPUT.PUT_LINE('TEST 2 FAILED: orphan order accepted.');
    ROLLBACK;
EXCEPTION
    WHEN e_parent_missing THEN
        DBMS_OUTPUT.PUT_LINE('TEST 2 PASSED (FK)      : ' || SQLERRM);
        ROLLBACK;
END;
/

DECLARE
    e_null_value EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_null_value, -1400);
BEGIN
    INSERT INTO customer (customer_id, full_name, email)
    VALUES (999901, NULL, 'noname@example.org');
    DBMS_OUTPUT.PUT_LINE('TEST 3 FAILED: NULL name accepted.');
    ROLLBACK;
EXCEPTION
    WHEN e_null_value THEN
        DBMS_OUTPUT.PUT_LINE('TEST 3 PASSED (NOT NULL): ' || SQLERRM);
        ROLLBACK;
END;
/

DECLARE
    e_check_failed EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_check_failed, -2290);
BEGIN
    INSERT INTO inventory (equipment_id, product_name, category, availability)
    VALUES (999901, 'Test Equipment', 'Skiing', 5);
    DBMS_OUTPUT.PUT_LINE('TEST 4 FAILED: invalid category accepted.');
    ROLLBACK;
EXCEPTION
    WHEN e_check_failed THEN
        DBMS_OUTPUT.PUT_LINE('TEST 4 PASSED (CHECK)   : ' || SQLERRM);
        ROLLBACK;
END;
/

DECLARE
    e_check_failed EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_check_failed, -2290);
BEGIN
    UPDATE rental_order
    SET    return_date = order_date - INTERVAL '1' DAY
    WHERE  order_id = 1;
    DBMS_OUTPUT.PUT_LINE('TEST 5 FAILED: return before order accepted.');
    ROLLBACK;
EXCEPTION
    WHEN e_check_failed THEN
        DBMS_OUTPUT.PUT_LINE('TEST 5 PASSED (CHECK dt): ' || SQLERRM);
        ROLLBACK;
END;
/

DECLARE
    v_order rental_order%ROWTYPE;
BEGIN
    SELECT * INTO v_order FROM rental_order WHERE order_id = 1;

    INSERT INTO rental_order (order_id, customer_id, equipment_id, order_date,
                              total_amount, rental_duration_days)
    VALUES (999901, v_order.customer_id, v_order.equipment_id,
            v_order.order_date, v_order.total_amount,
            v_order.rental_duration_days);
    DBMS_OUTPUT.PUT_LINE('TEST 6 FAILED: duplicate booking accepted.');
    ROLLBACK;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('TEST 6 PASSED (UNIQUE)  : ' || SQLERRM);
        ROLLBACK;
END;
/

DECLARE
    v_status   support_ticket.status%TYPE;
    v_priority support_ticket.priority_level%TYPE;
    v_date     support_ticket.ticket_date%TYPE;
BEGIN
    INSERT INTO support_ticket (ticket_id, customer_id)
    VALUES (999901, 1);

    SELECT status, priority_level, ticket_date
    INTO   v_status, v_priority, v_date
    FROM   support_ticket
    WHERE  ticket_id = 999901;

    IF v_status = 'Open' AND v_priority = 'Medium' AND v_date IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('TEST 7 PASSED (DEFAULT) : status=' || v_status
            || ', priority=' || v_priority || ', ticket_date filled');
    ELSE
        DBMS_OUTPUT.PUT_LINE('TEST 7 FAILED: defaults not applied.');
    END IF;
    ROLLBACK;
END;
/

DECLARE
    e_check_failed EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_check_failed, -2290);
BEGIN
    INSERT INTO customer (customer_id, full_name, email)
    VALUES (999901, 'Bad Email', 'not-an-email');
    DBMS_OUTPUT.PUT_LINE('TEST 8 FAILED: bad e-mail accepted.');
    ROLLBACK;
EXCEPTION
    WHEN e_check_failed THEN
        DBMS_OUTPUT.PUT_LINE('TEST 8 PASSED (CHECK em): ' || SQLERRM);
        ROLLBACK;
END;
/

SELECT constraint_name,
       constraint_type,
       table_name,
       status,
       validated,
       delete_rule
FROM   user_constraints
WHERE  table_name IN ('CUSTOMER', 'INVENTORY', 'RENTAL_ORDER',
                      'MAINTENANCE_LOG', 'SUPPORT_TICKET')
ORDER  BY table_name, constraint_type, constraint_name;

SELECT constraint_name, table_name
FROM   user_constraints
WHERE  table_name IN ('CUSTOMER', 'INVENTORY', 'RENTAL_ORDER',
                      'MAINTENANCE_LOG', 'SUPPORT_TICKET')
AND    generated = 'GENERATED NAME';
