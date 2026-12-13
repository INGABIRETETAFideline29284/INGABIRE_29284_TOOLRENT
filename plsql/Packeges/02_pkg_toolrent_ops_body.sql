/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
    Script       : plsql/packages/02_pkg_toolrent_ops_body.sql  (Phase V)
    Run as       : FIDELINE_ADMIN in tue_29284_fideline_toolrent_db

    The public subprograms call the standalone PR_ / FN_ objects, so each
    business rule is written once. The body adds:
      - two PRIVATE helpers (ORDER_STATUS, REQUIRE_VALUE),
      - clearer messages for the user-defined exceptions in the spec.
*/

CREATE OR REPLACE PACKAGE BODY pkg_toolrent_ops
AS
    /* ===================== PRIVATE (not in the spec) ===================== */

    -- Raises e_missing_value (-20090) with the field name when a required
    -- input is NULL, before any table is touched.
    PROCEDURE require_value (p_value IN NUMBER, p_label IN VARCHAR2) IS
    BEGIN
        IF p_value IS NULL THEN
            RAISE_APPLICATION_ERROR(-20090, p_label || ' is required.');
        END IF;
    END require_value;

    -- 'OPEN', 'RETURNED' or 'MISSING' for a rental order.
    FUNCTION order_status (p_order_id IN rental_order.order_id%TYPE)
        RETURN VARCHAR2
    IS
        v_return_date rental_order.return_date%TYPE;
    BEGIN
        SELECT return_date INTO v_return_date
        FROM   rental_order
        WHERE  order_id = p_order_id;

        RETURN CASE WHEN v_return_date IS NULL THEN 'OPEN' ELSE 'RETURNED' END;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 'MISSING';
    END order_status;

    /* ============================== PUBLIC =============================== */

    PROCEDURE create_rental_order (
        p_customer_id          IN  customer.customer_id%TYPE,
        p_equipment_id         IN  inventory.equipment_id%TYPE,
        p_rental_duration_days IN  rental_order.rental_duration_days%TYPE,
        p_total_amount         IN  rental_order.total_amount%TYPE,
        p_order_id             OUT rental_order.order_id%TYPE
    ) IS
    BEGIN
        require_value(p_customer_id,  'Customer ID');
        require_value(p_equipment_id, 'Equipment ID');

        pr_create_rental_order(p_customer_id, p_equipment_id,
                               p_rental_duration_days, p_total_amount,
                               p_order_id);
    EXCEPTION
        WHEN e_equipment_unavailable THEN
            RAISE_APPLICATION_ERROR(-20006,
                'Item ' || p_equipment_id || ' has no free unit right now. '
                || 'Choose another item or wait for a return.');
    END create_rental_order;


    PROCEDURE return_rental_order (
        p_order_id    IN rental_order.order_id%TYPE,
        p_return_date IN rental_order.return_date%TYPE
    ) IS
    BEGIN
        require_value(p_order_id, 'Order ID');

        IF order_status(p_order_id) = 'RETURNED' THEN
            RAISE e_rental_already_returned;
        END IF;

        pr_return_rental_order(p_order_id, p_return_date);
    EXCEPTION
        WHEN e_rental_already_returned THEN
            RAISE_APPLICATION_ERROR(-20012,
                'Rental order ' || p_order_id
                || ' is already returned. Nothing was changed.');
    END return_rental_order;


    PROCEDURE extend_rental (
        p_order_id   IN     rental_order.order_id%TYPE,
        p_extra_days IN OUT rental_order.rental_duration_days%TYPE,
        p_new_total  OUT    rental_order.total_amount%TYPE
    ) IS
    BEGIN
        require_value(p_order_id, 'Order ID');

        IF order_status(p_order_id) = 'RETURNED' THEN
            RAISE e_rental_already_returned;
        END IF;

        pr_extend_rental(p_order_id, p_extra_days, p_new_total);
    EXCEPTION
        WHEN e_rental_already_returned THEN
            RAISE_APPLICATION_ERROR(-20083,
                'Rental order ' || p_order_id
                || ' is already returned, so it cannot be extended.');
    END extend_rental;


    PROCEDURE record_maintenance (
        p_equipment_id     IN  inventory.equipment_id%TYPE,
        p_notes            IN  maintenance_log.notes%TYPE,
        p_maintenance_cost IN  maintenance_log.maintenance_cost%TYPE,
        p_next_due_date    IN  maintenance_log.next_due_date%TYPE,
        p_maintenance_id   OUT maintenance_log.maintenance_id%TYPE
    ) IS
    BEGIN
        require_value(p_equipment_id, 'Equipment ID');

        pr_record_maintenance(p_equipment_id, p_notes, p_maintenance_cost,
                              p_next_due_date, p_maintenance_id);
    END record_maintenance;


    PROCEDURE update_ticket_status (
        p_ticket_id  IN support_ticket.ticket_id%TYPE,
        p_new_status IN support_ticket.status%TYPE
    ) IS
    BEGIN
        require_value(p_ticket_id, 'Ticket ID');
        pr_update_ticket_status(p_ticket_id, p_new_status);
    END update_ticket_status;


    PROCEDURE bulk_rental_review (
        p_batch_size IN PLS_INTEGER DEFAULT NULL
    ) IS
    BEGIN
        pr_bulk_rental_review(p_batch_size);
    END bulk_rental_review;


    FUNCTION customer_rental_total (
        p_customer_id IN customer.customer_id%TYPE
    ) RETURN NUMBER IS
    BEGIN
        RETURN fn_customer_rental_total(p_customer_id);
    END customer_rental_total;


    FUNCTION equipment_availability (
        p_equipment_id IN inventory.equipment_id%TYPE
    ) RETURN inventory.availability%TYPE IS
    BEGIN
        RETURN fn_equipment_availability(p_equipment_id);
    END equipment_availability;


    FUNCTION open_ticket_count (
        p_customer_id IN customer.customer_id%TYPE
    ) RETURN NUMBER IS
    BEGIN
        RETURN fn_open_ticket_count(p_customer_id);
    END open_ticket_count;


    FUNCTION average_resolution RETURN NUMBER IS
    BEGIN
        RETURN fn_average_resolution;
    END average_resolution;

END pkg_toolrent_ops;
/

SHOW ERRORS PACKAGE BODY pkg_toolrent_ops;

-- Proof: spec and body are VALID; the private helpers do not appear as
-- public procedures (USER_PROCEDURES lists only what is in the spec).
SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'PKG_TOOLRENT_OPS';

SELECT procedure_name
FROM   user_procedures
WHERE  object_name = 'PKG_TOOLRENT_OPS'
AND    procedure_name IS NOT NULL
ORDER  BY procedure_name;
