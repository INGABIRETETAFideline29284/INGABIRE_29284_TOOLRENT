/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SELECT c.customer_id,
       c.full_name,
       COUNT(r.order_id)              AS rentals,
       NVL(SUM(r.total_amount), 0)    AS total_spending,
       RANK()       OVER (ORDER BY NVL(SUM(r.total_amount), 0) DESC) AS customer_rank,
       DENSE_RANK() OVER (ORDER BY NVL(SUM(r.total_amount), 0) DESC) AS dense_customer_rank
FROM   customer c
LEFT   JOIN rental_order r ON r.customer_id = c.customer_id
GROUP  BY c.customer_id, c.full_name
ORDER  BY customer_rank, c.customer_id;
