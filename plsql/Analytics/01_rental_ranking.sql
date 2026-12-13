/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SELECT r.customer_id,
       c.full_name,
       r.order_id,
       r.order_date,
       r.total_amount,
       ROW_NUMBER() OVER (PARTITION BY r.customer_id
                          ORDER BY r.order_date, r.order_id) AS rental_number,
       COUNT(*)     OVER (PARTITION BY r.customer_id)        AS rentals_of_customer
FROM   rental_order r
JOIN   customer c ON c.customer_id = r.customer_id
ORDER  BY r.customer_id, rental_number;
