/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
*/

CREATE OR REPLACE FUNCTION FN_AVERAGE_RESOLUTION
RETURN NUMBER
AS
    v_average_hours NUMBER;
BEGIN
    SELECT AVG(RESOLUTION_TIME_HOURS)
    INTO v_average_hours
    FROM SUPPORT_TICKET
    WHERE STATUS = 'Resolved';

    RETURN v_average_hours;

EXCEPTION
    WHEN OTHERS THEN
        RAISE;
END;
/
