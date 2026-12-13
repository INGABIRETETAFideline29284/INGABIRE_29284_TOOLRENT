/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
    Script       : queries/05_support_ticket_analysis.sql  (Phase IV test queries)
    Purpose      : GROUP BY: support tickets per status and priority with average resolution time.
*/

SELECT
    status,
    priority_level,
    COUNT(*) AS total_tickets,
    ROUND(AVG(resolution_time_hours), 2)
        AS average_resolution_hours
FROM SUPPORT_TICKET
GROUP BY status, priority_level
ORDER BY status, priority_level;
