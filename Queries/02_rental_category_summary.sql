/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
    Script       : queries/02_rental_category_summary.sql  (Phase IV test queries)
    Purpose      : LEFT JOIN + GROUP BY: rentals and revenue per equipment category.
*/

SELECT
    i.category,
    COUNT(ro.order_id) AS total_rentals,
    SUM(ro.total_amount) AS total_revenue,
    ROUND(AVG(ro.total_amount), 2) AS average_rental_amount
FROM INVENTORY i
LEFT JOIN RENTAL_ORDER ro
    ON i.equipment_id = ro.equipment_id
GROUP BY i.category
ORDER BY total_revenue DESC;
