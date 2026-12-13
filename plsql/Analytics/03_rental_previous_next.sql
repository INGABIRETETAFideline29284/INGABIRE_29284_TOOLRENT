/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SELECT customer_id,
       order_id,
       order_date,
       total_amount,
       LAG(total_amount)  OVER (PARTITION BY customer_id
                                ORDER BY order_date, order_id) AS previous_amount,
       total_amount
         - LAG(total_amount) OVER (PARTITION BY customer_id
                                   ORDER BY order_date, order_id) AS change_vs_previous,
       LEAD(order_date)   OVER (PARTITION BY customer_id
                                ORDER BY order_date, order_id) AS next_order_date,
       ROUND(CAST(LEAD(order_date) OVER (PARTITION BY customer_id
                                         ORDER BY order_date, order_id) AS DATE)
             - CAST(order_date AS DATE), 1)                    AS days_until_next
FROM   rental_order
ORDER  BY customer_id, order_date, order_id;
