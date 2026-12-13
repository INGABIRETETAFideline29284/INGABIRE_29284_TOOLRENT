/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SET SERVEROUTPUT ON SIZE UNLIMITED;

BEGIN
    PR_BULK_RENTAL_REVIEW(50);
END;
/

SELECT
    COUNT(*) AS DATABASE_RENTAL_COUNT
FROM RENTAL_ORDER;

SELECT
    COUNT(*) AS JOINED_RENTAL_COUNT
FROM RENTAL_ORDER r
JOIN CUSTOMER c
    ON r.CUSTOMER_ID = c.CUSTOMER_ID
JOIN INVENTORY i
    ON r.EQUIPMENT_ID = i.EQUIPMENT_ID;

SELECT
    NVL(SUM(TOTAL_AMOUNT), 0) AS DATABASE_RENTAL_TOTAL
FROM RENTAL_ORDER;

BEGIN
    PR_BULK_RENTAL_REVIEW(0);

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: Invalid batch size was accepted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20071 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Invalid batch size rejected.'
            );
        ELSE
            RAISE;
        END IF;
END;
/

SELECT
    OBJECT_NAME,
    OBJECT_TYPE,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME = 'PR_BULK_RENTAL_REVIEW';

SELECT
    NAME,
    TYPE,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
WHERE NAME = 'PR_BULK_RENTAL_REVIEW'
ORDER BY SEQUENCE;
