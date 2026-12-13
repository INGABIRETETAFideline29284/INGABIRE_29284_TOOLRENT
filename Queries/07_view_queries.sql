/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
    Script       : queries/07_view_queries.sql  (Phase IV test queries)
    Purpose      : Queries on the Phase IV views.
*/

SELECT *
FROM VW_RENTAL_REPORT
ORDER BY ORDER_DATE DESC;



SELECT *
FROM VW_RENTAL_CATEGORY_SUMMARY
ORDER BY CATEGORY;



SELECT *
FROM VW_RENTAL_ORDER_READONLY
ORDER BY ORDER_DATE DESC;



SELECT *
FROM VW_RENTAL_REPORT
WHERE CATEGORY = 'Camping'
ORDER BY TOTAL_AMOUNT DESC;


SELECT
    CATEGORY,
    COUNT(*) AS TOTAL_RENTALS,
    SUM(TOTAL_AMOUNT) AS TOTAL_REVENUE,
    ROUND(AVG(TOTAL_AMOUNT), 2) AS AVERAGE_RENTAL_AMOUNT
FROM VW_RENTAL_REPORT
GROUP BY CATEGORY
ORDER BY TOTAL_REVENUE DESC;



SELECT 'VW_RENTAL_REPORT' AS VIEW_NAME,
       COUNT(*) AS TOTAL_ROWS
FROM VW_RENTAL_REPORT

UNION ALL

SELECT 'VW_RENTAL_CATEGORY_SUMMARY',
       COUNT(*)
FROM VW_RENTAL_CATEGORY_SUMMARY

UNION ALL

SELECT 'VW_RENTAL_ORDER_READONLY',
       COUNT(*)
FROM VW_RENTAL_ORDER_READONLY;


-- Protected views in action (each block prints the Oracle error it gets)
SET SERVEROUTPUT ON;

BEGIN
    -- dynamic SQL: a static UPDATE on a read-only view would not even compile
    EXECUTE IMMEDIATE
        'UPDATE vw_rental_order_readonly SET total_amount = 0 WHERE order_id = 1';
    DBMS_OUTPUT.PUT_LINE('READ ONLY test FAILED: update went through.');
    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        -- expected: ORA-42399 cannot perform a DML operation on a read-only view
        DBMS_OUTPUT.PUT_LINE('READ ONLY test : ' || SQLERRM);
        ROLLBACK;
END;
/

BEGIN
    UPDATE vw_open_support_tickets
    SET    status = 'Resolved'
    WHERE  ticket_id = (SELECT MIN(ticket_id) FROM vw_open_support_tickets);
    DBMS_OUTPUT.PUT_LINE('CHECK OPTION test FAILED: row moved out of the view.');
    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        -- expected: ORA-01402 view WITH CHECK OPTION where-clause violation
        -- (on a weekday with Phase VI installed you get ORA-20100 first)
        DBMS_OUTPUT.PUT_LINE('CHECK OPTION test : ' || SQLERRM);
        ROLLBACK;
END;
/

SELECT * FROM vw_open_support_tickets ORDER BY priority_level, ticket_date;
