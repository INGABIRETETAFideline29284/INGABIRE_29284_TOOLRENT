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
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM user_tables WHERE table_name = 'HOLIDAYS';
    IF v_count = 0 THEN
        EXECUTE IMMEDIATE q'[
            CREATE TABLE holidays (
                holiday_id    NUMBER GENERATED ALWAYS AS IDENTITY
                              CONSTRAINT pk_holidays PRIMARY KEY
                              USING INDEX TABLESPACE toolrent_idx,
                holiday_date  DATE          CONSTRAINT nn_holidays_date NOT NULL,
                holiday_name  VARCHAR2(80)  CONSTRAINT nn_holidays_name NOT NULL,
                CONSTRAINT uq_holidays_holiday_date UNIQUE (holiday_date)
                    USING INDEX TABLESPACE toolrent_idx,
                CONSTRAINT ck_holidays_holiday_date
                    CHECK (holiday_date = TRUNC(holiday_date))
            ) TABLESPACE toolrent_data]';
        DBMS_OUTPUT.PUT_LINE('HOLIDAYS created.');
    END IF;

    SELECT COUNT(*) INTO v_count FROM user_tables WHERE table_name = 'AUDIT_LOG';
    IF v_count = 0 THEN
        EXECUTE IMMEDIATE q'[
            CREATE TABLE audit_log (
                audit_id       NUMBER GENERATED ALWAYS AS IDENTITY
                               CONSTRAINT pk_audit_log PRIMARY KEY
                               USING INDEX TABLESPACE toolrent_idx,
                db_user        VARCHAR2(128) CONSTRAINT nn_audit_log_db_user NOT NULL,
                client_id      VARCHAR2(128),
                os_user        VARCHAR2(128),
                host_name      VARCHAR2(128),
                module         VARCHAR2(64),
                action_time    TIMESTAMP DEFAULT SYSTIMESTAMP
                               CONSTRAINT nn_audit_log_action_time NOT NULL,
                rule_date      DATE,
                date_simulated CHAR(1) DEFAULT 'N'
                               CONSTRAINT ck_audit_log_date_simulated
                               CHECK (date_simulated IN ('Y', 'N')),
                table_name     VARCHAR2(30) CONSTRAINT nn_audit_log_table NOT NULL,
                operation      VARCHAR2(6)  CONSTRAINT nn_audit_log_operation NOT NULL
                               CONSTRAINT ck_audit_log_operation
                               CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
                action_result  VARCHAR2(7)  CONSTRAINT nn_audit_log_result NOT NULL
                               CONSTRAINT ck_audit_log_result
                               CHECK (action_result IN ('ALLOWED', 'DENIED')),
                reason         VARCHAR2(400),
                rows_affected  NUMBER
            ) TABLESPACE toolrent_data]';

        DBMS_OUTPUT.PUT_LINE('AUDIT_LOG created.');
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM user_indexes
    WHERE index_name = 'IDX_AUDIT_LOG_ACTION_TIME';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE INDEX idx_audit_log_action_time ON audit_log (action_time) '
            || 'TABLESPACE toolrent_idx';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM user_indexes
    WHERE index_name = 'IDX_AUDIT_LOG_USER_RESULT';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE INDEX idx_audit_log_user_result ON audit_log (db_user, action_result) '
            || 'TABLESPACE toolrent_idx';
    END IF;
END;
/

MERGE INTO holidays h
USING (
    SELECT DATE '2026-12-25' AS d, 'Christmas Day'                 AS n FROM dual UNION ALL
    SELECT DATE '2026-12-26',      'Boxing Day'                         FROM dual UNION ALL
    SELECT DATE '2026-12-28',      'Boxing Day (observed)'              FROM dual UNION ALL
    SELECT DATE '2027-01-01',      'New Year''s Day'                    FROM dual UNION ALL
    SELECT DATE '2027-01-02',      'Day after New Year'                 FROM dual UNION ALL
    SELECT DATE '2027-02-01',      'National Heroes'' Day'              FROM dual
) x
ON (h.holiday_date = x.d)
WHEN NOT MATCHED THEN
    INSERT (holiday_date, holiday_name) VALUES (x.d, x.n);

COMMIT;

CREATE OR REPLACE VIEW vw_upcoming_holidays AS
SELECT holiday_date,
       TO_CHAR(holiday_date, 'FMDay', 'NLS_DATE_LANGUAGE=ENGLISH') AS day_name,
       holiday_name
FROM   holidays
WHERE  holiday_date BETWEEN TRUNC(SYSDATE)
                        AND LAST_DAY(ADD_MONTHS(TRUNC(SYSDATE), 1));

-- Proof
SELECT holiday_id, holiday_date,
       TO_CHAR(holiday_date, 'FMDay', 'NLS_DATE_LANGUAGE=ENGLISH') AS day_name,
       holiday_name
FROM   holidays
ORDER  BY holiday_date;

SELECT * FROM vw_upcoming_holidays ORDER BY holiday_date;

SELECT column_name, data_type, nullable
FROM   user_tab_columns
WHERE  table_name = 'AUDIT_LOG'
ORDER  BY column_id;
