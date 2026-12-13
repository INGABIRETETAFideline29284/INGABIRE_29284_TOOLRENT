/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SET DEFINE ON;
SET VERIFY OFF;
SET SERVEROUTPUT ON;

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM dba_roles WHERE role = 'TOOLRENT_CLERK_ROLE';
    IF v_count = 0 THEN
        EXECUTE IMMEDIATE 'CREATE ROLE toolrent_clerk_role';
    END IF;

    SELECT COUNT(*) INTO v_count FROM dba_roles WHERE role = 'TOOLRENT_VIEWER_ROLE';
    IF v_count = 0 THEN
        EXECUTE IMMEDIATE 'CREATE ROLE toolrent_viewer_role';
    END IF;
END;
/

GRANT EXECUTE ON pkg_toolrent_ops          TO toolrent_clerk_role;
GRANT EXECUTE ON fn_search_customers       TO toolrent_clerk_role;
GRANT SELECT  ON vw_rental_report          TO toolrent_clerk_role;
GRANT SELECT  ON vw_rental_order_readonly  TO toolrent_clerk_role;
GRANT SELECT  ON vw_open_support_tickets   TO toolrent_clerk_role;
GRANT SELECT  ON vw_upcoming_holidays      TO toolrent_clerk_role;

GRANT SELECT  ON vw_rental_category_summary TO toolrent_viewer_role;
GRANT SELECT  ON vw_upcoming_holidays       TO toolrent_viewer_role;

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM dba_users WHERE username = 'TOOLRENT_CLERK';
    IF v_count = 0 THEN
        EXECUTE IMMEDIATE 'CREATE USER toolrent_clerk IDENTIFIED BY "&&clerk_password" '
                       || 'DEFAULT TABLESPACE toolrent_data TEMPORARY TABLESPACE toolrent_temp '
                       || 'QUOTA 0 ON toolrent_data';
        DBMS_OUTPUT.PUT_LINE('TOOLRENT_CLERK created.');
    END IF;

    SELECT COUNT(*) INTO v_count FROM dba_users WHERE username = 'TOOLRENT_VIEWER';
    IF v_count = 0 THEN
        EXECUTE IMMEDIATE 'CREATE USER toolrent_viewer IDENTIFIED BY "&&viewer_password" '
                       || 'DEFAULT TABLESPACE toolrent_data TEMPORARY TABLESPACE toolrent_temp '
                       || 'QUOTA 0 ON toolrent_data';
        DBMS_OUTPUT.PUT_LINE('TOOLRENT_VIEWER created.');
    END IF;
END;
/

GRANT CREATE SESSION       TO toolrent_clerk;
GRANT CREATE SESSION       TO toolrent_viewer;
GRANT toolrent_clerk_role  TO toolrent_clerk;
GRANT toolrent_viewer_role TO toolrent_viewer;

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM dba_profiles WHERE profile = 'TOOLRENT_APP_PROFILE';
    IF v_count = 0 THEN
        EXECUTE IMMEDIATE 'CREATE PROFILE toolrent_app_profile LIMIT '
                       || 'FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 0.0416667';
    END IF;
END;
/

ALTER USER toolrent_clerk  PROFILE toolrent_app_profile;
ALTER USER toolrent_viewer PROFILE toolrent_app_profile;

SELECT grantee, owner, table_name AS object_name, privilege
FROM   dba_tab_privs
WHERE  grantee IN ('TOOLRENT_CLERK_ROLE', 'TOOLRENT_VIEWER_ROLE')
ORDER  BY grantee, object_name;

SELECT grantee, granted_role
FROM   dba_role_privs
WHERE  grantee IN ('TOOLRENT_CLERK', 'TOOLRENT_VIEWER');

SELECT username, account_status, profile, default_tablespace
FROM   dba_users
WHERE  username IN ('TOOLRENT_CLERK', 'TOOLRENT_VIEWER');
