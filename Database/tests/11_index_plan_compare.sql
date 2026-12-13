/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(ownname => USER, tabname => 'CUSTOMER',
                                  cascade => TRUE);
END;
/

ALTER INDEX idx_customer_upper_email INVISIBLE;

EXPLAIN PLAN SET STATEMENT_ID = 'BEFORE_IDX' FOR
SELECT customer_id, full_name, email
FROM   customer
WHERE  UPPER(email) = 'AMIR.SATO@EXAMPLE.ORG';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'BEFORE_IDX', 'TYPICAL'));

ALTER INDEX idx_customer_upper_email VISIBLE;

EXPLAIN PLAN SET STATEMENT_ID = 'AFTER_IDX' FOR
SELECT customer_id, full_name, email
FROM   customer
WHERE  UPPER(email) = 'AMIR.SATO@EXAMPLE.ORG';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'AFTER_IDX', 'TYPICAL'));

SELECT statement_id, id, operation, options, object_name, cost, cardinality
FROM   plan_table
WHERE  statement_id IN ('BEFORE_IDX', 'AFTER_IDX')
ORDER  BY statement_id DESC, id;

DELETE FROM plan_table WHERE statement_id IN ('BEFORE_IDX', 'AFTER_IDX');
COMMIT;
