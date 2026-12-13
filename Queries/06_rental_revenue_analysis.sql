/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
    Script       : queries/06_rental_revenue_analysis.sql  (Phase IV test queries)
    Purpose      : GROUP BY on month: monthly rental revenue and average order value.
*/

SELECT
    TO_CHAR(order_date, 'YYYY-MM') AS rental_month,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS monthly_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM RENTAL_ORDER
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY rental_month;
