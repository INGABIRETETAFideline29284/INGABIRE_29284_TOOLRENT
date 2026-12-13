/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SELECT rental_month,
       monthly_revenue,
       SUM(monthly_revenue) OVER (PARTITION BY SUBSTR(rental_month, 1, 4)
                                  ORDER BY rental_month
                                  ROWS BETWEEN UNBOUNDED PRECEDING
                                       AND CURRENT ROW)  AS running_revenue_in_year,
       SUM(monthly_revenue) OVER (ORDER BY rental_month
                                  ROWS BETWEEN UNBOUNDED PRECEDING
                                       AND CURRENT ROW)  AS running_revenue_all_time
FROM  (SELECT TO_CHAR(order_date, 'YYYY-MM') AS rental_month,
              SUM(total_amount)               AS monthly_revenue
       FROM   rental_order
       GROUP  BY TO_CHAR(order_date, 'YYYY-MM'))
ORDER  BY rental_month;
