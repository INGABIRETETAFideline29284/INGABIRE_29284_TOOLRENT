/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

CREATE OR REPLACE PROCEDURE pr_log_audit (
    p_table_name    IN  audit_log.table_name%TYPE,
    p_operation     IN  audit_log.operation%TYPE,
    p_result        IN  audit_log.action_result%TYPE,
    p_reason        IN  audit_log.reason%TYPE,
    p_audit_id      OUT audit_log.audit_id%TYPE
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO audit_log (db_user, client_id, os_user, host_name, module,
                           rule_date, date_simulated, table_name, operation,
                           action_result, reason)
    VALUES (SYS_CONTEXT('USERENV', 'SESSION_USER'),
            SYS_CONTEXT('USERENV', 'CLIENT_IDENTIFIER'),
            SYS_CONTEXT('USERENV', 'OS_USER'),
            SYS_CONTEXT('USERENV', 'HOST'),
            SUBSTR(SYS_CONTEXT('USERENV', 'MODULE'), 1, 64),
            pkg_rule_clock.current_day,
            pkg_rule_clock.is_simulated,
            p_table_name,
            p_operation,
            p_result,
            SUBSTR(p_reason, 1, 400))
    RETURNING audit_id INTO p_audit_id;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END pr_log_audit;
/

CREATE OR REPLACE PROCEDURE pr_update_audit (
    p_audit_id      IN audit_log.audit_id%TYPE,
    p_result        IN audit_log.action_result%TYPE,
    p_reason        IN audit_log.reason%TYPE,
    p_rows_affected IN audit_log.rows_affected%TYPE
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    UPDATE audit_log
    SET    action_result = p_result,
           reason        = NVL(SUBSTR(p_reason, 1, 400), reason),
           rows_affected = p_rows_affected
    WHERE  audit_id = p_audit_id;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END pr_update_audit;
/

CREATE OR REPLACE PROCEDURE pr_enforce_dml_rule (
    p_table_name IN  audit_log.table_name%TYPE,
    p_operation  IN  audit_log.operation%TYPE,
    p_audit_id   OUT audit_log.audit_id%TYPE
)
IS
    v_day       DATE := pkg_rule_clock.current_day;
    v_status    VARCHAR2(10);
    v_day_text  VARCHAR2(40);
    v_holiday   holidays.holiday_name%TYPE;
    v_message   VARCHAR2(400);
BEGIN
    v_status   := fn_check_restricted_day(v_day);
    v_day_text := TO_CHAR(v_day, 'FMDay DD-Mon-YYYY', 'NLS_DATE_LANGUAGE=ENGLISH');

    IF v_status = 'ALLOWED' THEN
        pr_log_audit(p_table_name, p_operation, 'ALLOWED',
                     'Weekend day that is not a public holiday (' || v_day_text || ')',
                     p_audit_id);
        RETURN;
    END IF;

    IF v_status = 'HOLIDAY' THEN
        SELECT holiday_name INTO v_holiday
        FROM   holidays
        WHERE  holiday_date = v_day;

        v_message := 'Action denied: ' || p_operation || ' on ' || p_table_name
                  || ' is not allowed on a public holiday (' || v_day_text
                  || ', ' || v_holiday || '). Data can only be changed on a '
                  || 'weekend day that is not a holiday.';
        pr_log_audit(p_table_name, p_operation, 'DENIED', v_message, p_audit_id);
        RAISE_APPLICATION_ERROR(-20101, v_message);
    END IF;

    v_message := 'Action denied: ' || p_operation || ' on ' || p_table_name
              || ' is not allowed on a weekday (' || v_day_text
              || '). Data can only be changed on Saturday or Sunday, '
              || 'when it is not a public holiday.';
    pr_log_audit(p_table_name, p_operation, 'DENIED', v_message, p_audit_id);
    RAISE_APPLICATION_ERROR(-20100, v_message);
END pr_enforce_dml_rule;
/

SHOW ERRORS PROCEDURE pr_log_audit;
SHOW ERRORS PROCEDURE pr_update_audit;
SHOW ERRORS PROCEDURE pr_enforce_dml_rule;
