/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SELECT i.category,
       i.equipment_id,
       i.product_name,
       i.availability,
       COUNT(r.order_id) AS rental_count,
       RANK() OVER (PARTITION BY i.category
                    ORDER BY COUNT(r.order_id) DESC) AS rank_in_category,
       RANK() OVER (ORDER BY COUNT(r.order_id) DESC) AS overall_rank
FROM   inventory i
LEFT   JOIN rental_order r ON r.equipment_id = i.equipment_id
GROUP  BY i.category, i.equipment_id, i.product_name, i.availability
ORDER  BY i.category, rank_in_category, i.equipment_id;
