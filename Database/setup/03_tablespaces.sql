/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SET SERVEROUTPUT ON;

SHOW CON_NAME;

DECLARE
    v_existing_file VARCHAR2(4000);
    v_directory     VARCHAR2(4000);
    v_separator     PLS_INTEGER;
    v_count         NUMBER;

BEGIN
    SELECT file_name
    INTO v_existing_file
    FROM (
        SELECT file_name
        FROM dba_data_files
        ORDER BY file_id
    )
    WHERE ROWNUM = 1;

    v_separator := GREATEST(
        INSTR(v_existing_file, '/', -1),
        INSTR(v_existing_file, CHR(92), -1)
    );

    IF v_separator = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Could not identify the existing datafile directory.'
        );
    END IF;

    v_directory := SUBSTR(v_existing_file, 1, v_separator);

    DBMS_OUTPUT.PUT_LINE('Datafile directory: ' || v_directory);

    SELECT COUNT(*)
    INTO v_count
    FROM dba_tablespaces
    WHERE tablespace_name = 'TOOLRENT_DATA';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE TABLESPACE toolrent_data ' ||
            'DATAFILE ''' || REPLACE(v_directory ||
            'toolrent_data01.dbf', '''', '''''') || ''' ' ||
            'SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G';

        DBMS_OUTPUT.PUT_LINE('TOOLRENT_DATA created.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('TOOLRENT_DATA already exists; skipped.');
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM dba_tablespaces
    WHERE tablespace_name = 'TOOLRENT_IDX';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE TABLESPACE toolrent_idx ' ||
            'DATAFILE ''' || REPLACE(v_directory ||
            'toolrent_idx01.dbf', '''', '''''') || ''' ' ||
            'SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M';

        DBMS_OUTPUT.PUT_LINE('TOOLRENT_IDX created.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('TOOLRENT_IDX already exists; skipped.');
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM dba_tablespaces
    WHERE tablespace_name = 'TOOLRENT_TEMP';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE TEMPORARY TABLESPACE toolrent_temp ' ||
            'TEMPFILE ''' || REPLACE(v_directory ||
            'toolrent_temp01.dbf', '''', '''''') || ''' ' ||
            'SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M';

        DBMS_OUTPUT.PUT_LINE('TOOLRENT_TEMP created.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('TOOLRENT_TEMP already exists; skipped.');
    END IF;

    EXECUTE IMMEDIATE
        'ALTER USER fideline_admin ' ||
        'DEFAULT TABLESPACE toolrent_data ' ||
        'TEMPORARY TABLESPACE toolrent_temp';

    EXECUTE IMMEDIATE
        'ALTER USER fideline_admin QUOTA UNLIMITED ON toolrent_data';

    EXECUTE IMMEDIATE
        'ALTER USER fideline_admin QUOTA UNLIMITED ON toolrent_idx';

    DBMS_OUTPUT.PUT_LINE('Administrator tablespace settings configured.');

END;
/

-- Proof
SELECT username, default_tablespace, temporary_tablespace
FROM   dba_users
WHERE  username = 'FIDELINE_ADMIN';

SELECT tablespace_name,
       DECODE(max_bytes, -1, 'UNLIMITED', TO_CHAR(max_bytes)) AS quota
FROM   dba_ts_quotas
WHERE  username = 'FIDELINE_ADMIN';
