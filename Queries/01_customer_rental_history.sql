/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
    Script       : queries/01_customer_rental_history.sql  (Phase IV test queries)
    Purpose      : Join: full rental history of each customer, newest first.
*/

SELECT
    c.customer_id,
    c.full_name,
    c.email,
    ro.order_id,
    ro.order_date,
    ro.return_date,
    i.product_name,
    i.category,
    ro.rental_duration_days,
    ro.total_amount
FROM CUSTOMER c
JOIN RENTAL_ORDER ro
    ON c.customer_id = ro.customer_id
JOIN INVENTORY i
    ON ro.equipment_id = i.equipment_id
ORDER BY ro.order_date DESC;
