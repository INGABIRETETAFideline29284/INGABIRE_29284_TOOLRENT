/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

CREATE OR REPLACE PACKAGE pkg_rule_clock
AS
    PROCEDURE set_test_date (p_date IN DATE);
    PROCEDURE clear_test_date;
    FUNCTION  current_day  RETURN DATE;
    FUNCTION  is_simulated RETURN VARCHAR2;
END pkg_rule_clock;
/

CREATE OR REPLACE PACKAGE BODY pkg_rule_clock
AS
    g_test_date DATE;

    PROCEDURE set_test_date (p_date IN DATE) IS
    BEGIN
        g_test_date := TRUNC(p_date);
        DBMS_OUTPUT.PUT_LINE('Rule clock set to '
            || TO_CHAR(g_test_date, 'FMDay DD-MON-YYYY', 'NLS_DATE_LANGUAGE=ENGLISH')
            || ' for this session only.');
    END set_test_date;

    PROCEDURE clear_test_date IS
    BEGIN
        g_test_date := NULL;
        DBMS_OUTPUT.PUT_LINE('Rule clock back to the real date.');
    END clear_test_date;

    FUNCTION current_day RETURN DATE IS
    BEGIN
        RETURN TRUNC(NVL(g_test_date, SYSDATE));
    END current_day;

    FUNCTION is_simulated RETURN VARCHAR2 IS
    BEGIN
        RETURN CASE WHEN g_test_date IS NULL THEN 'N' ELSE 'Y' END;
    END is_simulated;
END pkg_rule_clock;
/

CREATE OR REPLACE FUNCTION fn_check_restricted_day (
    p_date IN DATE DEFAULT NULL
) RETURN VARCHAR2
IS
    v_day       DATE;
    v_holidays  NUMBER;
BEGIN
    v_day := TRUNC(NVL(p_date, pkg_rule_clock.current_day));

    SELECT COUNT(*)
    INTO   v_holidays
    FROM   holidays
    WHERE  holiday_date = v_day;

    IF v_holidays > 0 THEN
        RETURN 'HOLIDAY';
    END IF;

    IF TO_CHAR(v_day, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') IN ('SAT', 'SUN') THEN
        RETURN 'ALLOWED';
    END IF;

    RETURN 'WEEKDAY';
END fn_check_restricted_day;
/

SHOW ERRORS FUNCTION fn_check_restricted_day;

SELECT d                                                      AS check_date,
       TO_CHAR(d, 'FMDay', 'NLS_DATE_LANGUAGE=ENGLISH')        AS day_name,
       fn_check_restricted_day(d)                             AS rule_result
FROM  (SELECT DATE '2026-12-12' AS d FROM dual UNION ALL   -- Saturday
       SELECT DATE '2026-12-13'      FROM dual UNION ALL   -- Sunday
       SELECT DATE '2026-12-15'      FROM dual UNION ALL   -- Tuesday
       SELECT DATE '2026-12-25'      FROM dual UNION ALL   -- Friday, Christmas
       SELECT DATE '2026-12-26'      FROM dual UNION ALL   -- Saturday, Boxing Day
       SELECT DATE '2027-01-02'      FROM dual UNION ALL   -- Saturday, holiday
       SELECT DATE '2027-01-09'      FROM dual)            -- Saturday
ORDER  BY d;

SELECT fn_check_restricted_day(NULL) AS today_result,
       TO_CHAR(SYSDATE, 'FMDay DD-MON-YYYY', 'NLS_DATE_LANGUAGE=ENGLISH') AS today
FROM   dual;
