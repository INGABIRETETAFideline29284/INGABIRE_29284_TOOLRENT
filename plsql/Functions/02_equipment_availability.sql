/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
*/

CREATE OR REPLACE FUNCTION FN_EQUIPMENT_AVAILABILITY
(
    p_equipment_id IN INVENTORY.EQUIPMENT_ID%TYPE
)
RETURN INVENTORY.AVAILABILITY%TYPE
AS
    v_availability INVENTORY.AVAILABILITY%TYPE;
BEGIN
    IF p_equipment_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20051,
            'Equipment ID cannot be NULL.'
        );
    END IF;

    SELECT AVAILABILITY
    INTO v_availability
    FROM INVENTORY
    WHERE EQUIPMENT_ID = p_equipment_id;

    RETURN v_availability;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20052,
            'Equipment does not exist.'
        );

    WHEN OTHERS THEN
        RAISE;
END;
/
