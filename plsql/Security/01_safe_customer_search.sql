/*
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear

    FN_SEARCH_CUSTOMERS - the customer search used by the front desk and
    the Phase VII app. It is the one place where text typed by a user ends
    up in dynamic SQL, so it is where SQL injection could happen.

    How it is protected:
      1. The search text is passed as a BIND VARIABLE (:name_pattern).
         Oracle treats it only as a value, never as SQL, so input such as
         x' OR '1'='1  is just a strange name that matches nobody.
      2. The ORDER BY column cannot be a bind variable, so the caller only
         chooses a KEY ('NAME', 'ID', 'JOINED') and the code maps it to a
         fixed column name (whitelist). Anything else -> error -20110.
      3. % and _ typed by the user are escaped, so they cannot turn the
         search into "match everything".
      4. Input longer than 100 characters is refused (-20111).
*/

CREATE OR REPLACE FUNCTION fn_search_customers (
    p_name_part IN VARCHAR2,
    p_sort_by   IN VARCHAR2 DEFAULT 'NAME'
) RETURN SYS_REFCURSOR
IS
    v_cursor   SYS_REFCURSOR;
    v_order_by VARCHAR2(30);
    v_pattern  VARCHAR2(220);
BEGIN
    IF LENGTH(p_name_part) > 100 THEN
        RAISE_APPLICATION_ERROR(-20111, 'Search text is too long (100 characters maximum).');
    END IF;

    v_order_by := CASE UPPER(TRIM(NVL(p_sort_by, 'NAME')))
                      WHEN 'NAME'   THEN 'full_name'
                      WHEN 'ID'     THEN 'customer_id'
                      WHEN 'JOINED' THEN 'join_date'
                  END;

    IF v_order_by IS NULL THEN
        RAISE_APPLICATION_ERROR(-20110,
            'Sort option not allowed. Use NAME, ID or JOINED.');
    END IF;

    v_pattern := '%'
              || REPLACE(REPLACE(REPLACE(UPPER(NVL(p_name_part, '')),
                                         '\', '\\'), '%', '\%'), '_', '\_')
              || '%';

    OPEN v_cursor FOR
        'SELECT customer_id, full_name, email, phone, join_date '
     || 'FROM   customer '
     || 'WHERE  UPPER(full_name) LIKE :name_pattern ESCAPE ''\'' '
     || 'ORDER  BY ' || v_order_by
        USING v_pattern;

    RETURN v_cursor;
END fn_search_customers;
/

SHOW ERRORS FUNCTION fn_search_customers;
