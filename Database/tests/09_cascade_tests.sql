/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SET SERVEROUTPUT ON;


INSERT INTO inventory (equipment_id, product_name, category, availability)
VALUES (900001, 'Cascade Test Tent', 'Camping', 1);

INSERT INTO maintenance_log (maintenance_id, equipment_id, notes,
                             maintenance_cost, next_due_date)
VALUES (900001, 900001, 'Test log 1', 10, TRUNC(SYSDATE) + 30);

INSERT INTO maintenance_log (maintenance_id, equipment_id, notes,
                             maintenance_cost, next_due_date)
VALUES (900002, 900001, 'Test log 2', 15, TRUNC(SYSDATE) + 60);

PROMPT Before delete (expect 2 logs):
SELECT maintenance_id, equipment_id, notes
FROM   maintenance_log
WHERE  equipment_id = 900001;

DELETE FROM inventory WHERE equipment_id = 900001;

PROMPT After deleting the item (expect 0 logs - they were deleted with it):
SELECT COUNT(*) AS logs_left_for_900001
FROM   maintenance_log
WHERE  maintenance_id IN (900001, 900002);


INSERT INTO customer (customer_id, full_name, email)
VALUES (900001, 'SetNull Test', 'setnull.test@example.org');

INSERT INTO support_ticket (ticket_id, customer_id, status, priority_level,
                            resolution_time_hours)
VALUES (900001, 900001, 'Open', 'Low', 0);

INSERT INTO support_ticket (ticket_id, customer_id, status, priority_level,
                            resolution_time_hours)
VALUES (900002, 900001, 'Resolved', 'High', 12);

SELECT ticket_id, customer_id, status
FROM   support_ticket
WHERE  ticket_id IN (900001, 900002);

DELETE FROM customer WHERE customer_id = 900001;

SELECT ticket_id, NVL(TO_CHAR(customer_id), 'NULL') AS customer_id, status
FROM   support_ticket
WHERE  ticket_id IN (900001, 900002);


DECLARE
    e_child_found EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_child_found, -2292);
    v_orders NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_orders FROM rental_order WHERE customer_id = 1;
    DBMS_OUTPUT.PUT_LINE('Customer 1 has ' || v_orders || ' rental orders.');

    DELETE FROM customer WHERE customer_id = 1;
    DBMS_OUTPUT.PUT_LINE('TEST FAILED: customer with rentals was deleted.');
EXCEPTION
    WHEN e_child_found THEN
        DBMS_OUTPUT.PUT_LINE('TEST PASSED: delete rejected -> ' || SQLERRM);
END;
/

SELECT c.customer_id, c.full_name, COUNT(r.order_id) AS rental_orders
FROM   customer c
JOIN   rental_order r ON r.customer_id = c.customer_id
WHERE  c.customer_id = 1
GROUP  BY c.customer_id, c.full_name;

ROLLBACK;

SELECT (SELECT COUNT(*) FROM inventory       WHERE equipment_id   = 900001) AS inventory_rows,
       (SELECT COUNT(*) FROM customer        WHERE customer_id    = 900001) AS customer_rows,
       (SELECT COUNT(*) FROM support_ticket  WHERE ticket_id IN (900001, 900002)) AS ticket_rows
FROM   dual;

SELECT constraint_name, table_name, delete_rule, status, validated
FROM   user_constraints
WHERE  constraint_type = 'R'
ORDER  BY table_name;
