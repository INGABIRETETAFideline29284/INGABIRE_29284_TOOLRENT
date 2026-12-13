/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/

SET SERVEROUTPUT ON;

DECLARE
    c_attack   CONSTANT VARCHAR2(50) := q'[x' OR '1'='1]';
    v_unsafe_sql VARCHAR2(400);
    v_count      NUMBER;
    v_cursor     SYS_REFCURSOR;
    v_row        customer%ROWTYPE;
    v_found      PLS_INTEGER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Attack text: ' || c_attack);

    v_unsafe_sql := 'SELECT COUNT(*) FROM customer WHERE full_name = '''
                 || c_attack || '''';
    DBMS_OUTPUT.PUT_LINE('Unsafe SQL becomes: ' || v_unsafe_sql);
    EXECUTE IMMEDIATE v_unsafe_sql INTO v_count;
    DBMS_OUTPUT.PUT_LINE('1. UNSAFE concatenation returned ' || v_count
                         || ' customers  <- the attack worked');

    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM customer WHERE full_name = :b'
        INTO v_count USING c_attack;
    DBMS_OUTPUT.PUT_LINE('   Same query with a bind variable returned ' || v_count
                         || '  <- attack failed');

    v_cursor := fn_search_customers(c_attack, 'NAME');
    v_found  := 0;
    LOOP
        FETCH v_cursor INTO v_row;
        EXIT WHEN v_cursor%NOTFOUND;
        v_found := v_found + 1;
    END LOOP;
    CLOSE v_cursor;
    DBMS_OUTPUT.PUT_LINE('2. fn_search_customers(attack) returned ' || v_found
                         || ' rows  ' || CASE WHEN v_found = 0 THEN 'PASS' ELSE 'FAIL' END);

    v_cursor := fn_search_customers('sato', 'NAME');
    v_found  := 0;
    LOOP
        FETCH v_cursor INTO v_row;
        EXIT WHEN v_cursor%NOTFOUND;
        v_found := v_found + 1;
        IF v_found = 1 THEN
            DBMS_OUTPUT.PUT_LINE('   first match for "sato": ' || v_row.full_name);
        END IF;
    END LOOP;
    CLOSE v_cursor;
    DBMS_OUTPUT.PUT_LINE('   normal search "sato" returned ' || v_found || ' rows  '
                         || CASE WHEN v_found > 0 THEN 'PASS' ELSE 'FAIL' END);

    v_cursor := fn_search_customers('%', 'NAME');
    v_found  := 0;
    LOOP
        FETCH v_cursor INTO v_row;
        EXIT WHEN v_cursor%NOTFOUND;
        v_found := v_found + 1;
    END LOOP;
    CLOSE v_cursor;
    DBMS_OUTPUT.PUT_LINE('   search "%" returned ' || v_found || ' rows  '
                         || CASE WHEN v_found = 0 THEN 'PASS' ELSE 'FAIL' END);

    BEGIN
        v_cursor := fn_search_customers('a', 'full_name; DROP TABLE customer');
        DBMS_OUTPUT.PUT_LINE('3. FAIL: bad sort option accepted');
        CLOSE v_cursor;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('3. ' || CASE WHEN SQLCODE = -20110 THEN 'PASS ' ELSE 'FAIL ' END
                                 || SQLERRM);
    END;

    BEGIN
        v_cursor := fn_search_customers(RPAD('a', 150, 'a'), 'NAME');
        DBMS_OUTPUT.PUT_LINE('3b. FAIL: 150-character input accepted');
        CLOSE v_cursor;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('3b. ' || CASE WHEN SQLCODE = -20111 THEN 'PASS ' ELSE 'FAIL ' END
                                 || SQLERRM);
    END;
END;
/

SELECT COUNT(*) AS customers_still_there FROM customer;
