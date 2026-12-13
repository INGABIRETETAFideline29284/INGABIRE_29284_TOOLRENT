/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
CREATE OR REPLACE PROCEDURE PR_RECORD_MAINTENANCE
(
    p_equipment_id IN INVENTORY.EQUIPMENT_ID%TYPE,
    p_notes IN MAINTENANCE_LOG.NOTES%TYPE,
    p_maintenance_cost IN MAINTENANCE_LOG.MAINTENANCE_COST%TYPE,
    p_next_due_date IN MAINTENANCE_LOG.NEXT_DUE_DATE%TYPE,
    p_maintenance_id OUT MAINTENANCE_LOG.MAINTENANCE_ID%TYPE
)
AS
    v_count NUMBER;
BEGIN
    SAVEPOINT sp_record_maintenance;

    p_maintenance_id := NULL;

    IF p_maintenance_cost IS NULL
       OR p_maintenance_cost < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20021,
            'Maintenance cost cannot be negative or NULL.'
        );
    END IF;

    IF p_next_due_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20022,
            'Next maintenance due date cannot be NULL.'
        );
    END IF;

    IF p_notes IS NOT NULL AND LENGTH(p_notes) > 500 THEN
        RAISE_APPLICATION_ERROR(
            -20024,
            'Maintenance notes cannot exceed 500 characters.'
        );
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM INVENTORY
    WHERE EQUIPMENT_ID = p_equipment_id;

    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20023,
            'Equipment does not exist.'
        );
    END IF;

    p_maintenance_id := SEQ_MAINTENANCE_ID.NEXTVAL;

    INSERT INTO MAINTENANCE_LOG
    (
        MAINTENANCE_ID,
        EQUIPMENT_ID,
        MAINTENANCE_DATE,
        NOTES,
        MAINTENANCE_COST,
        NEXT_DUE_DATE
    )
    VALUES
    (
        p_maintenance_id,
        p_equipment_id,
        SYSTIMESTAMP,
        p_notes,
        p_maintenance_cost,
        p_next_due_date
    );

    UPDATE INVENTORY
    SET LAST_MAINTENANCE = SYSTIMESTAMP
    WHERE EQUIPMENT_ID = p_equipment_id;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_record_maintenance;
        p_maintenance_id := NULL;
        RAISE;
END;
/
