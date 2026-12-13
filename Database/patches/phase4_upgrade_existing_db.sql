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
    PROCEDURE run (p_sql IN VARCHAR2, p_ignore IN VARCHAR2 DEFAULT NULL) IS
    BEGIN
        EXECUTE IMMEDIATE p_sql;
        DBMS_OUTPUT.PUT_LINE('done    : ' || p_sql);
    EXCEPTION
        WHEN OTHERS THEN
            IF INSTR(',' || p_ignore || ',', ',' || SQLCODE || ',') > 0 THEN
                DBMS_OUTPUT.PUT_LINE('skipped : ' || p_sql || '  (' || SQLCODE || ')');
            ELSE
                DBMS_OUTPUT.PUT_LINE('ERROR   : ' || p_sql);
                RAISE;
            END IF;
    END run;

    PROCEDURE ren_con (p_table VARCHAR2, p_old VARCHAR2, p_new VARCHAR2) IS
    BEGIN
        run('ALTER TABLE ' || p_table || ' RENAME CONSTRAINT ' || p_old
            || ' TO ' || p_new, '-23292,-2264');
    END ren_con;

    PROCEDURE ren_idx (p_old VARCHAR2, p_new VARCHAR2) IS
    BEGIN
        run('ALTER INDEX ' || p_old || ' RENAME TO ' || p_new, '-1418,-955');
    END ren_idx;
BEGIN
    ren_con('customer', 'nn_customer_id',    'nn_customer_customer_id');
    ren_con('customer', 'nn_customer_name',  'nn_customer_full_name');
    ren_con('inventory', 'nn_inventory_id',   'nn_inventory_equipment_id');
    ren_con('inventory', 'nn_inventory_name', 'nn_inventory_product_name');
    ren_con('rental_order', 'nn_order_id',        'nn_rental_order_order_id');
    ren_con('rental_order', 'nn_order_customer',  'nn_rental_order_customer_id');
    ren_con('rental_order', 'nn_order_equipment', 'nn_rental_order_equipment_id');
    ren_con('rental_order', 'nn_order_date',      'nn_rental_order_order_date');
    ren_con('rental_order', 'nn_order_amount',    'nn_rental_order_total_amount');
    ren_con('rental_order', 'nn_order_duration',  'nn_rental_order_duration');
    ren_con('rental_order', 'ck_order_amount',      'ck_rental_order_total_amount');
    ren_con('rental_order', 'ck_order_duration',    'ck_rental_order_duration');
    ren_con('rental_order', 'ck_order_return_date', 'ck_rental_order_return_date');
    ren_con('rental_order', 'fk_order_customer',    'fk_rental_order_customer');
    ren_con('rental_order', 'fk_order_inventory',   'fk_rental_order_inventory');
    ren_con('maintenance_log', 'nn_maintenance_id',        'nn_maintenance_log_id');
    ren_con('maintenance_log', 'nn_maintenance_equipment', 'nn_maintenance_log_equipment');
    ren_con('maintenance_log', 'nn_maintenance_date',      'nn_maintenance_log_date');
    ren_con('maintenance_log', 'nn_maintenance_cost',      'nn_maintenance_log_cost');
    ren_con('maintenance_log', 'nn_maintenance_next_due',  'nn_maintenance_log_next_due');
    ren_con('maintenance_log', 'ck_maintenance_cost',      'ck_maintenance_log_cost');
    ren_con('support_ticket', 'nn_ticket_id',         'nn_support_ticket_ticket_id');
    ren_con('support_ticket', 'nn_ticket_status',     'nn_support_ticket_status');
    ren_con('support_ticket', 'nn_ticket_priority',   'nn_support_ticket_priority');
    ren_con('support_ticket', 'nn_ticket_resolution', 'nn_support_ticket_resolution');
    ren_con('support_ticket', 'ck_ticket_status',     'ck_support_ticket_status');
    ren_con('support_ticket', 'ck_ticket_priority',   'ck_support_ticket_priority');
    ren_con('support_ticket', 'ck_ticket_resolution', 'ck_support_ticket_resolution');

    run('ALTER TABLE maintenance_log DROP CONSTRAINT fk_maintenance_inventory', '-2443');
    run('ALTER TABLE maintenance_log ADD CONSTRAINT fk_maintenance_log_inventory '
        || 'FOREIGN KEY (equipment_id) REFERENCES inventory (equipment_id) '
        || 'ON DELETE CASCADE ENABLE VALIDATE', '-2275,-2264');

    run('ALTER TABLE support_ticket DROP CONSTRAINT nn_ticket_customer', '-2443');
    run('ALTER TABLE support_ticket DROP CONSTRAINT fk_ticket_customer', '-2443');
    run('ALTER TABLE support_ticket ADD CONSTRAINT fk_support_ticket_customer '
        || 'FOREIGN KEY (customer_id) REFERENCES customer (customer_id) '
        || 'ON DELETE SET NULL ENABLE VALIDATE', '-2275,-2264');

    run('ALTER TABLE rental_order ADD CONSTRAINT uq_rental_order_cust_equip_date '
        || 'UNIQUE (customer_id, equipment_id, order_date) '
        || 'USING INDEX TABLESPACE toolrent_idx ENABLE VALIDATE', '-2261,-2264');
    run('ALTER TABLE customer ADD CONSTRAINT ck_customer_email '
        || 'CHECK (REGEXP_LIKE(email, ''^[^@ ]+@[^@ ]+\.[^@ ]+$'')) ENABLE VALIDATE',
        '-2264');
    run('ALTER TABLE customer        MODIFY (join_date DEFAULT TRUNC(SYSDATE))');
    run('ALTER TABLE inventory       MODIFY (availability DEFAULT 0)');
    run('ALTER TABLE rental_order    MODIFY (order_date DEFAULT SYSTIMESTAMP)');
    run('ALTER TABLE maintenance_log MODIFY (maintenance_date DEFAULT SYSTIMESTAMP)');
    run('ALTER TABLE support_ticket  MODIFY (ticket_date DEFAULT SYSTIMESTAMP, '
        || 'status DEFAULT ''Open'', priority_level DEFAULT ''Medium'', '
        || 'resolution_time_hours DEFAULT 0)');

    ren_idx('idx_order_customer',         'idx_rental_order_customer_id');
    ren_idx('idx_order_equipment',        'idx_rental_order_equipment_id');
    ren_idx('idx_order_date_status',      'idx_rental_order_order_date_customer');
    ren_idx('idx_maint_equipment',        'idx_maintenance_log_equipment_id');
    ren_idx('idx_ticket_customer',        'idx_support_ticket_customer_id');
    ren_idx('idx_ticket_status_priority', 'idx_support_ticket_status_priority');
    ren_idx('idx_customer_email_upper',   'idx_customer_upper_email');

    run('ALTER INDEX pk_customer        REBUILD TABLESPACE toolrent_idx');
    run('ALTER INDEX pk_inventory       REBUILD TABLESPACE toolrent_idx');
    run('ALTER INDEX pk_rental_order    REBUILD TABLESPACE toolrent_idx');
    run('ALTER INDEX pk_maintenance_log REBUILD TABLESPACE toolrent_idx');
    run('ALTER INDEX pk_support_ticket  REBUILD TABLESPACE toolrent_idx');

    run('DROP TABLE test_child_cascade PURGE',   '-942');
    run('DROP TABLE test_parent_cascade PURGE',  '-942');
    run('DROP TABLE test_child_setnull PURGE',   '-942');
    run('DROP TABLE test_parent_setnull PURGE',  '-942');
    run('DROP TABLE test_child_noaction PURGE',  '-942');
    run('DROP TABLE test_parent_noaction PURGE', '-942');

    DBMS_UTILITY.COMPILE_SCHEMA(schema => USER, compile_all => FALSE);
    DBMS_OUTPUT.PUT_LINE('Patch finished.');
END;
/

SELECT constraint_name, constraint_type, table_name, delete_rule,
       status, validated
FROM   user_constraints
WHERE  table_name IN ('CUSTOMER', 'INVENTORY', 'RENTAL_ORDER',
                      'MAINTENANCE_LOG', 'SUPPORT_TICKET')
ORDER  BY table_name, constraint_type, constraint_name;

SELECT index_name, table_name, tablespace_name, status
FROM   user_indexes
WHERE  table_name IN ('CUSTOMER', 'INVENTORY', 'RENTAL_ORDER',
                      'MAINTENANCE_LOG', 'SUPPORT_TICKET')
ORDER  BY table_name, index_name;
