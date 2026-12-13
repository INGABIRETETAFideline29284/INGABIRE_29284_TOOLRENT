/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
CREATE OR REPLACE PROCEDURE PR_UPDATE_TICKET_STATUS
(
    p_ticket_id IN SUPPORT_TICKET.TICKET_ID%TYPE,
    p_new_status IN SUPPORT_TICKET.STATUS%TYPE
)
AS
    v_status SUPPORT_TICKET.STATUS%TYPE;
BEGIN
    SAVEPOINT sp_update_ticket_status;

    v_status :=
        CASE UPPER(TRIM(p_new_status))
            WHEN 'OPEN' THEN 'Open'
            WHEN 'IN PROGRESS' THEN 'In Progress'
            WHEN 'RESOLVED' THEN 'Resolved'
            ELSE NULL
        END;

    IF v_status IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20031,
            'Invalid status. Use Open, In Progress, or Resolved.'
        );
    END IF;

    UPDATE SUPPORT_TICKET
    SET STATUS = v_status
    WHERE TICKET_ID = p_ticket_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20032,
            'Support ticket does not exist.'
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_update_ticket_status;
        RAISE;
END;
/
