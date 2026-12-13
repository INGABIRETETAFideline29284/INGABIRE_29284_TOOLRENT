/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SET SERVEROUTPUT ON;

SELECT USER AS connected_as, SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb FROM dual;

SELECT * FROM fideline_admin.vw_rental_category_summary ORDER BY category;

DECLARE
    PROCEDURE try_it (p_label IN VARCHAR2, p_sql IN VARCHAR2) IS
    BEGIN
        EXECUTE IMMEDIATE p_sql;
        DBMS_OUTPUT.PUT_LINE('FAIL    ' || p_label || ' was allowed');
        ROLLBACK;
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE IN (-1031, -942, -6550) THEN
                DBMS_OUTPUT.PUT_LINE('PASS: BLOCKED ' || p_label || ' -> ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('FAIL: unexpected error for ' || p_label || ' -> '
                                     || SQLERRM);
            END IF;
            ROLLBACK;
    END try_it;
BEGIN
    try_it('read the CUSTOMER table',
           'DECLARE n NUMBER; BEGIN SELECT COUNT(*) INTO n FROM fideline_admin.customer; END;');
    try_it('INSERT into RENTAL_ORDER',
           'INSERT INTO fideline_admin.rental_order (order_id, customer_id, equipment_id, '
        || 'total_amount, rental_duration_days) VALUES (990002, 1, 1, 10, 5)');
    try_it('DELETE from AUDIT_LOG',
           'DELETE FROM fideline_admin.audit_log');
    try_it('run PKG_TOOLRENT_OPS',
           'DECLARE v NUMBER; BEGIN fideline_admin.pkg_toolrent_ops.create_rental_order(1, 1, 5, 10, v); END;');
    try_it('UPDATE through the read-only view',
           'UPDATE fideline_admin.vw_rental_order_readonly SET total_amount = 0');
END;
/
