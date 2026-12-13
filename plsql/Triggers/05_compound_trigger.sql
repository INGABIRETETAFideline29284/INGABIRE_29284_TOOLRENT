/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

CREATE OR REPLACE TRIGGER trg_rental_order_compound
FOR INSERT OR UPDATE OR DELETE ON rental_order
COMPOUND TRIGGER

    TYPE t_customer_set IS TABLE OF rental_order.customer_id%TYPE INDEX BY VARCHAR2(40);

    g_customers  t_customer_set;
    g_audit_id   audit_log.audit_id%TYPE;
    g_operation  audit_log.operation%TYPE;
    g_rows       PLS_INTEGER := 0;

    BEFORE STATEMENT IS
    BEGIN
        g_customers.DELETE;
        g_rows     := 0;
        g_audit_id := NULL;

        IF INSERTING THEN
            g_operation := 'INSERT';
        ELSIF UPDATING THEN
            g_operation := 'UPDATE';
        ELSE
            g_operation := 'DELETE';
        END IF;

        -- Raises -20100 / -20101 (after logging DENIED) on a restricted day.
        pr_enforce_dml_rule('RENTAL_ORDER', g_operation, g_audit_id);
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        g_rows := g_rows + 1;

        IF (INSERTING OR UPDATING)
           AND :NEW.return_date IS NULL
           AND :NEW.customer_id IS NOT NULL THEN
            g_customers(TO_CHAR(:NEW.customer_id)) := :NEW.customer_id;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_customer_key VARCHAR2(40);
        v_customer_id  rental_order.customer_id%TYPE;
        v_open         NUMBER;
        v_max_open     NUMBER;
        v_message      VARCHAR2(400);
    BEGIN
        v_max_open    := fn_get_setting('MAX_OPEN_RENTALS', 5);
        v_customer_key := g_customers.FIRST;

        WHILE v_customer_key IS NOT NULL LOOP
            v_customer_id := g_customers(v_customer_key);
            SELECT COUNT(*)
            INTO   v_open
            FROM   rental_order
            WHERE  customer_id = v_customer_id
            AND    return_date IS NULL;

            IF v_open > v_max_open THEN
                v_message := 'Action denied: customer ' || v_customer_id
                          || ' would have ' || v_open || ' items out at the same time. '
                          || 'The limit is ' || v_max_open || '. Return an item first.';
                pr_update_audit(g_audit_id, 'DENIED', v_message, g_rows);
                RAISE_APPLICATION_ERROR(-20102, v_message);
            END IF;

            v_customer_key := g_customers.NEXT(v_customer_key);
        END LOOP;

        pr_update_audit(g_audit_id, 'ALLOWED', NULL, g_rows);
    END AFTER STATEMENT;

END trg_rental_order_compound;
/

SHOW ERRORS TRIGGER trg_rental_order_compound;

SELECT trigger_name, trigger_type, triggering_event, table_name, status
FROM   user_triggers
ORDER  BY table_name;
