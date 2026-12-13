/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SET SERVEROUTPUT ON SIZE UNLIMITED;

SELECT USER AS connected_as,
       SYS_CONTEXT('USERENV','CON_NAME') AS pdb,
       TO_CHAR(SYSDATE,'FMDay DD-Mon-YYYY',
               'NLS_DATE_LANGUAGE=ENGLISH') AS actual_date
FROM dual;

SELECT order_id,
       full_name,
       product_name,
       return_date
FROM fideline_admin.vw_rental_report
ORDER BY order_id DESC
FETCH FIRST 5 ROWS ONLY;

DECLARE
    v_ticket_id  NUMBER;
    v_day_result VARCHAR2(12);

    PROCEDURE expect_blocked(
        p_label IN VARCHAR2,
        p_sql   IN VARCHAR2
    ) IS
    BEGIN
        EXECUTE IMMEDIATE p_sql;

        DBMS_OUTPUT.PUT_LINE(
            'FAIL: ' || p_label || ' unexpectedly succeeded.'
        );

        ROLLBACK;

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE IN (-1031, -942, -6550) THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: ' || p_label || ' blocked -> ' || SQLERRM
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'FAIL: ' || p_label ||
                    ' raised an unexpected error -> ' || SQLERRM
                );
            END IF;

            ROLLBACK;
    END expect_blocked;

BEGIN
    expect_blocked(
        'direct INSERT into RENTAL_ORDER',
        'INSERT INTO fideline_admin.rental_order ' ||
        '(order_id, customer_id, equipment_id, total_amount, rental_duration_days) ' ||
        'VALUES (990003, 1, 1, 10, 5)'
    );

    expect_blocked(
        'direct UPDATE of INVENTORY',
        'UPDATE fideline_admin.inventory ' ||
        'SET availability = availability'
    );

    expect_blocked(
        'DELETE from AUDIT_LOG',
        'DELETE FROM fideline_admin.audit_log'
    );

    expect_blocked(
        'INSERT a fake holiday',
        q'[INSERT INTO fideline_admin.holidays
           (holiday_date, holiday_name)
           VALUES (DATE '2027-03-01', 'Fake')]'
    );

    expect_blocked(
        'change the owner-only rule clock',
        q'[BEGIN
               fideline_admin.pkg_rule_clock.set_test_date(
                   DATE '2026-12-12'
               );
           END;]'
    );

    SELECT MIN(ticket_id)
    INTO v_ticket_id
    FROM fideline_admin.vw_open_support_tickets;

    SELECT CASE
             WHEN EXISTS (
                 SELECT 1
                 FROM fideline_admin.vw_upcoming_holidays
                 WHERE holiday_date = TRUNC(SYSDATE)
             ) THEN 'HOLIDAY'

             WHEN TO_CHAR(
                      SYSDATE,
                      'DY',
                      'NLS_DATE_LANGUAGE=ENGLISH'
                  ) IN ('SAT', 'SUN') THEN 'ALLOWED'

             ELSE 'WEEKDAY'
           END
    INTO v_day_result
    FROM dual;

    IF v_ticket_id IS NULL THEN

        DBMS_OUTPUT.PUT_LINE(
            'SKIP package rule test: no unresolved support ticket exists.'
        );

    ELSE

        BEGIN
            fideline_admin.pkg_toolrent_ops.update_ticket_status(
                v_ticket_id,
                'In Progress'
            );

            IF v_day_result = 'ALLOWED' THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: package update allowed on a non-holiday weekend.'
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'FAIL: package update succeeded on ' || v_day_result
                );
            END IF;

            ROLLBACK;

        EXCEPTION
            WHEN OTHERS THEN
                IF (v_day_result = 'WEEKDAY' AND SQLCODE = -20100)
                   OR
                   (v_day_result = 'HOLIDAY' AND SQLCODE = -20101)
                THEN
                    DBMS_OUTPUT.PUT_LINE(
                        'PASS: package update blocked by date rule -> ' ||
                        SQLERRM
                    );
                ELSE
                    DBMS_OUTPUT.PUT_LINE(
                        'FAIL: unexpected package error -> ' || SQLERRM
                    );
                END IF;

                ROLLBACK;
        END;

    END IF;

END;
/

