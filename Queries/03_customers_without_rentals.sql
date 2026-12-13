/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
    Script       : queries/03_customers_without_rentals.sql  (Phase IV test queries)
    Purpose      : Subquery (NOT EXISTS): customers who never rented anything.
*/

SELECT
    c.customer_id,
    c.full_name,
    c.email
FROM CUSTOMER c
WHERE NOT EXISTS (
    SELECT 1
    FROM RENTAL_ORDER ro
    WHERE ro.customer_id = c.customer_id
)
ORDER BY c.full_name;
