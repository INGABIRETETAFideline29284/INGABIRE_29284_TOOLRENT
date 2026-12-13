/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

CREATE OR REPLACE VIEW vw_rental_report AS
SELECT ro.order_id,
       ro.customer_id,
       c.full_name,
       c.email,
       ro.equipment_id,
       i.product_name,
       i.category,
       ro.order_date,
       ro.return_date,
       CASE WHEN ro.return_date IS NULL THEN 'OUT' ELSE 'RETURNED' END
           AS rental_status,
       ro.total_amount,
       ro.rental_duration_days
FROM   rental_order ro
JOIN   customer  c ON c.customer_id  = ro.customer_id
JOIN   inventory i ON i.equipment_id = ro.equipment_id;

CREATE OR REPLACE VIEW vw_rental_category_summary AS
SELECT i.category,
       COUNT(ro.order_id)                      AS total_rentals,
       NVL(SUM(ro.total_amount), 0)            AS total_revenue,
       ROUND(AVG(ro.rental_duration_days), 2)  AS average_duration
FROM   inventory i
LEFT   JOIN rental_order ro ON ro.equipment_id = i.equipment_id
GROUP  BY i.category;

CREATE OR REPLACE VIEW vw_rental_order_readonly AS
SELECT order_id,
       customer_id,
       equipment_id,
       order_date,
       return_date,
       total_amount,
       rental_duration_days
FROM   rental_order
WITH READ ONLY;

CREATE OR REPLACE VIEW vw_open_support_tickets AS
SELECT ticket_id,
       customer_id,
       ticket_date,
       status,
       priority_level,
       resolution_time_hours
FROM   support_ticket
WHERE  status IN ('Open', 'In Progress')
WITH CHECK OPTION CONSTRAINT ck_vw_open_support_tickets;

SELECT view_name, read_only
FROM   user_views
WHERE  view_name LIKE 'VW\_%' ESCAPE '\'
ORDER  BY view_name;
