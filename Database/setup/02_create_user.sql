/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
ALTER SESSION SET CONTAINER = tue_29284_fideline_toolrent_db;

SHOW CON_NAME;

GRANT DBA TO fideline_admin;
GRANT CREATE SESSION TO fideline_admin;

SELECT username, account_status, created
FROM   dba_users
WHERE  username = 'FIDELINE_ADMIN';

SELECT grantee, granted_role
FROM   dba_role_privs
WHERE  grantee = 'FIDELINE_ADMIN'
ORDER  BY granted_role;
