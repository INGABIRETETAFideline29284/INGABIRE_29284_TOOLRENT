/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

CREATE OR REPLACE TRIGGER trg_customer_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON customer
DECLARE
    v_operation audit_log.operation%TYPE;
    v_audit_id  audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    pr_enforce_dml_rule('CUSTOMER', v_operation, v_audit_id);
END trg_customer_dml_rule;
/

CREATE OR REPLACE TRIGGER trg_inventory_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON inventory
DECLARE
    v_operation audit_log.operation%TYPE;
    v_audit_id  audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    pr_enforce_dml_rule('INVENTORY', v_operation, v_audit_id);
END trg_inventory_dml_rule;
/

CREATE OR REPLACE TRIGGER trg_maintenance_log_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON maintenance_log
DECLARE
    v_operation audit_log.operation%TYPE;
    v_audit_id  audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    pr_enforce_dml_rule('MAINTENANCE_LOG', v_operation, v_audit_id);
END trg_maintenance_log_dml_rule;
/

CREATE OR REPLACE TRIGGER trg_support_ticket_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON support_ticket
DECLARE
    v_operation audit_log.operation%TYPE;
    v_audit_id  audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    pr_enforce_dml_rule('SUPPORT_TICKET', v_operation, v_audit_id);
END trg_support_ticket_dml_rule;
/

SELECT trigger_name, trigger_type, triggering_event, table_name, status
FROM   user_triggers
ORDER  BY table_name;
