/*
    Student Name : INGABIRE Teta Fideline
    Student ID   : 29284
    Group        : Group B
    Project Name : ToolRent: Equipment tool rental & travel gear
    Script       : plsql/packages/01_pkg_toolrent_ops_spec.sql  (Phase V)
    Run as       : FIDELINE_ADMIN in tue_29284_fideline_toolrent_db

    PKG_TOOLRENT_OPS = the one door the front desk (and the Phase VII app)
    uses. Everything listed here is PUBLIC. The helpers ORDER_STATUS and
    REQUIRE_VALUE exist only in the body, so they are PRIVATE: no user can
    call them, they only serve the public subprograms.

    The package never COMMITs; the caller decides (see plsql/README.md, Q5).
*/

CREATE OR REPLACE PACKAGE pkg_toolrent_ops
AS
    /* User-defined exceptions mapped to the application error numbers,
       so a caller can write  WHEN pkg_toolrent_ops.e_equipment_unavailable  */
    e_missing_value           EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_missing_value, -20090);

    e_equipment_unavailable   EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_equipment_unavailable, -20006);

    e_rental_already_returned EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_rental_already_returned, -20012);

    /* ---------- procedures (change data) ---------- */
    PROCEDURE create_rental_order (
        p_customer_id          IN  customer.customer_id%TYPE,
        p_equipment_id         IN  inventory.equipment_id%TYPE,
        p_rental_duration_days IN  rental_order.rental_duration_days%TYPE,
        p_total_amount         IN  rental_order.total_amount%TYPE,
        p_order_id             OUT rental_order.order_id%TYPE
    );

    PROCEDURE return_rental_order (
        p_order_id    IN rental_order.order_id%TYPE,
        p_return_date IN rental_order.return_date%TYPE
    );

    PROCEDURE extend_rental (
        p_order_id   IN     rental_order.order_id%TYPE,
        p_extra_days IN OUT rental_order.rental_duration_days%TYPE,
        p_new_total  OUT    rental_order.total_amount%TYPE
    );

    PROCEDURE record_maintenance (
        p_equipment_id     IN  inventory.equipment_id%TYPE,
        p_notes            IN  maintenance_log.notes%TYPE,
        p_maintenance_cost IN  maintenance_log.maintenance_cost%TYPE,
        p_next_due_date    IN  maintenance_log.next_due_date%TYPE,
        p_maintenance_id   OUT maintenance_log.maintenance_id%TYPE
    );

    PROCEDURE update_ticket_status (
        p_ticket_id  IN support_ticket.ticket_id%TYPE,
        p_new_status IN support_ticket.status%TYPE
    );

    PROCEDURE bulk_rental_review (
        p_batch_size IN PLS_INTEGER DEFAULT NULL
    );

    /* ---------- functions (calculate / look up) ---------- */
    FUNCTION customer_rental_total (
        p_customer_id IN customer.customer_id%TYPE
    ) RETURN NUMBER;

    FUNCTION equipment_availability (
        p_equipment_id IN inventory.equipment_id%TYPE
    ) RETURN inventory.availability%TYPE;

    FUNCTION open_ticket_count (
        p_customer_id IN customer.customer_id%TYPE
    ) RETURN NUMBER;

    FUNCTION average_resolution RETURN NUMBER;

END pkg_toolrent_ops;
/

SHOW ERRORS PACKAGE pkg_toolrent_ops;
