/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS check_time,
       SYS_CONTEXT('USERENV', 'CON_NAME')         AS current_pdb,
       USER                                      AS connected_user
FROM   dual;

-- 1. The PDB exists and is open
SELECT name, open_mode, restricted
FROM   v$pdbs
WHERE  name = 'TUE_29284_FIDELINE_TOOLRENT_DB';

SELECT username, default_tablespace, temporary_tablespace
FROM   dba_users
WHERE  username = 'FIDELINE_ADMIN';

SELECT tablespace_name,
       file_name,
       ROUND(bytes / 1024 / 1024, 2)    AS size_mb,
       autoextensible,
       ROUND(increment_by * (SELECT TO_NUMBER(value) FROM v$parameter
                             WHERE name = 'db_block_size') / 1024 / 1024, 2)
                                        AS next_mb,
       ROUND(maxbytes / 1024 / 1024, 2) AS max_size_mb
FROM   dba_data_files
WHERE  tablespace_name IN ('TOOLRENT_DATA', 'TOOLRENT_IDX')
UNION ALL
SELECT tablespace_name,
       file_name,
       ROUND(bytes / 1024 / 1024, 2),
       autoextensible,
       ROUND(increment_by * (SELECT TO_NUMBER(value) FROM v$parameter
                             WHERE name = 'db_block_size') / 1024 / 1024, 2),
       ROUND(maxbytes / 1024 / 1024, 2)
FROM   dba_temp_files
WHERE  tablespace_name = 'TOOLRENT_TEMP'
ORDER  BY 1;

SELECT name, log_mode
FROM   v$database;
