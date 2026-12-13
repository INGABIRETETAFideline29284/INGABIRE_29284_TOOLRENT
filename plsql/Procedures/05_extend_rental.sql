/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

CREATE OR REPLACE PROCEDURE pr_extend_rental (
    p_order_id    IN     rental_order.order_id%TYPE,
    p_extra_days  IN OUT rental_order.rental_duration_days%TYPE,
    p_new_total   OUT    rental_order.total_amount%TYPE
)
AS
    e_invalid_days      EXCEPTION;
    e_already_returned  EXCEPTION;
    e_limit_reached     EXCEPTION;

    v_duration     rental_order.rental_duration_days%TYPE;
    v_total        rental_order.total_amount%TYPE;
    v_return_date  rental_order.return_date%TYPE;
    v_max_days     toolrent_settings.setting_value%TYPE;
    v_daily_rate   NUMBER;
BEGIN
    SAVEPOINT sp_extend_rental;
    p_new_total := NULL;

    IF p_extra_days IS NULL OR p_extra_days <= 0
       OR p_extra_days <> TRUNC(p_extra_days) THEN
        RAISE e_invalid_days;
    END IF;

    SELECT rental_duration_days, total_amount, return_date
    INTO   v_duration, v_total, v_return_date
    FROM   rental_order
    WHERE  order_id = p_order_id
    FOR UPDATE;

    IF v_return_date IS NOT NULL THEN
        RAISE e_already_returned;
    END IF;

    v_max_days := fn_get_setting('MAX_RENTAL_DAYS', 30);

    IF v_duration >= v_max_days THEN
        RAISE e_limit_reached;
    END IF;

    IF v_duration + p_extra_days > v_max_days THEN
        p_extra_days := v_max_days - v_duration;
    END IF;

    v_daily_rate := v_total / v_duration;
    p_new_total  := ROUND(v_total + v_daily_rate * p_extra_days, 2);

    UPDATE rental_order
    SET    rental_duration_days = v_duration + p_extra_days,
           total_amount         = p_new_total
    WHERE  order_id = p_order_id;

EXCEPTION
    WHEN e_invalid_days THEN
        ROLLBACK TO sp_extend_rental;
        RAISE_APPLICATION_ERROR(-20081,
            'Extra days must be a whole number greater than zero.');
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_extend_rental;
        RAISE_APPLICATION_ERROR(-20082,
            'Rental order ' || p_order_id || ' does not exist.');
    WHEN e_already_returned THEN
        ROLLBACK TO sp_extend_rental;
        RAISE_APPLICATION_ERROR(-20083,
            'Rental order ' || p_order_id || ' was already returned and cannot be extended.');
    WHEN e_limit_reached THEN
        ROLLBACK TO sp_extend_rental;
        RAISE_APPLICATION_ERROR(-20084,
            'Rental order ' || p_order_id || ' is already at the maximum of '
            || v_max_days || ' days.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_extend_rental;
        p_new_total := NULL;
        RAISE;
END pr_extend_rental;
/

SHOW ERRORS PROCEDURE pr_extend_rental;
