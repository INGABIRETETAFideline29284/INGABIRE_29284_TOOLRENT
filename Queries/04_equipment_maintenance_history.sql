/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
    Script       : queries/04_equipment_maintenance_history.sql  (Phase IV test queries)
    Purpose      : LEFT JOIN: maintenance history of every item (items without logs included).
*/

SELECT
    i.equipment_id,
    i.product_name,
    i.category,
    ml.maintenance_id,
    ml.maintenance_date,
    ml.notes,
    ml.maintenance_cost,
    ml.next_due_date
FROM INVENTORY i
LEFT JOIN MAINTENANCE_LOG ml
    ON i.equipment_id = ml.equipment_id
ORDER BY i.product_name, ml.maintenance_date DESC;
