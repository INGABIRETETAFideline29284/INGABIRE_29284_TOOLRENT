/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SHOW CON_NAME;

BEGIN
    DBMS_XDB_CONFIG.SETHTTPSPORT(5584);
END;
/

SELECT DBMS_XDB_CONFIG.GETHTTPSPORT AS em_express_https_port
FROM   dual;
