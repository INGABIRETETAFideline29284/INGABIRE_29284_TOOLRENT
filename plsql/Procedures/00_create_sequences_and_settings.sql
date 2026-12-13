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
    v_start NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM user_sequences
    WHERE  sequence_name = 'SEQ_RENTAL_ORDER_ID';
    IF v_count = 0 THEN
        SELECT NVL(MAX(order_id), 0) + 1 INTO v_start FROM rental_order;
        EXECUTE IMMEDIATE 'CREATE SEQUENCE seq_rental_order_id START WITH '
                          || v_start || ' INCREMENT BY 1 NOCACHE NOCYCLE';
        DBMS_OUTPUT.PUT_LINE('SEQ_RENTAL_ORDER_ID created, starts at ' || v_start);
    ELSE
        DBMS_OUTPUT.PUT_LINE('SEQ_RENTAL_ORDER_ID already exists - kept.');
    END IF;

    SELECT COUNT(*) INTO v_count FROM user_sequences
    WHERE  sequence_name = 'SEQ_MAINTENANCE_ID';
    IF v_count = 0 THEN
        SELECT NVL(MAX(maintenance_id), 0) + 1 INTO v_start FROM maintenance_log;
        EXECUTE IMMEDIATE 'CREATE SEQUENCE seq_maintenance_id START WITH '
                          || v_start || ' INCREMENT BY 1 NOCACHE NOCYCLE';
        DBMS_OUTPUT.PUT_LINE('SEQ_MAINTENANCE_ID created, starts at ' || v_start);
    ELSE
        DBMS_OUTPUT.PUT_LINE('SEQ_MAINTENANCE_ID already exists - kept.');
    END IF;

    SELECT COUNT(*) INTO v_count FROM user_tables
    WHERE  table_name = 'TOOLRENT_SETTINGS';
    IF v_count = 0 THEN
        EXECUTE IMMEDIATE q'[
            CREATE TABLE toolrent_settings (
                setting_name   VARCHAR2(40)  CONSTRAINT pk_toolrent_settings PRIMARY KEY
                                             USING INDEX TABLESPACE toolrent_idx,
                setting_value  NUMBER        CONSTRAINT nn_toolrent_settings_value NOT NULL,
                description    VARCHAR2(200)
            ) TABLESPACE toolrent_data]';
        DBMS_OUTPUT.PUT_LINE('TOOLRENT_SETTINGS created.');
    END IF;
END;
/

MERGE INTO toolrent_settings s
USING (SELECT 'MAX_RENTAL_DAYS' AS setting_name, 30 AS setting_value,
              'Longest rental a customer may book, extensions included' AS description
       FROM dual
       UNION ALL
       SELECT 'MAX_OPEN_RENTALS', 5,
              'Most items one customer may have out at the same time'
       FROM dual
       UNION ALL
       SELECT 'BULK_BATCH_SIZE', 50,
              'Rows fetched per BULK COLLECT batch'
       FROM dual) n
ON (s.setting_name = n.setting_name)
WHEN NOT MATCHED THEN
    INSERT (setting_name, setting_value, description)
    VALUES (n.setting_name, n.setting_value, n.description);

COMMIT;

CREATE OR REPLACE FUNCTION fn_get_setting (
    p_setting_name IN toolrent_settings.setting_name%TYPE,
    p_default      IN toolrent_settings.setting_value%TYPE
) RETURN toolrent_settings.setting_value%TYPE
IS
    v_value toolrent_settings.setting_value%TYPE;
BEGIN
    SELECT setting_value
    INTO   v_value
    FROM   toolrent_settings
    WHERE  setting_name = UPPER(p_setting_name);

    RETURN v_value;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN p_default;
END fn_get_setting;
/

SELECT sequence_name, last_number, increment_by, cache_size
FROM   user_sequences
WHERE  sequence_name IN ('SEQ_RENTAL_ORDER_ID', 'SEQ_MAINTENANCE_ID');

SELECT setting_name, setting_value, description
FROM   toolrent_settings
ORDER  BY setting_name;

SELECT fn_get_setting('MAX_RENTAL_DAYS', 30) AS max_rental_days FROM dual;
