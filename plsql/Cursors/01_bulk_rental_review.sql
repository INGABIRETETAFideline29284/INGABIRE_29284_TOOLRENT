/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
CREATE OR REPLACE PROCEDURE PR_BULK_RENTAL_REVIEW (
    p_batch_size IN PLS_INTEGER DEFAULT NULL   -- NULL = use BULK_BATCH_SIZE setting
)
AS
    CURSOR c_rental_review IS
        SELECT
            r.ORDER_ID,
            c.FULL_NAME,
            i.PRODUCT_NAME,
            r.ORDER_DATE,
            r.TOTAL_AMOUNT,
            r.RENTAL_DURATION_DAYS
        FROM RENTAL_ORDER r
        JOIN CUSTOMER c
            ON r.CUSTOMER_ID = c.CUSTOMER_ID
        JOIN INVENTORY i
            ON r.EQUIPMENT_ID = i.EQUIPMENT_ID
        ORDER BY r.ORDER_ID;

    TYPE t_rental_batch IS TABLE OF c_rental_review%ROWTYPE;

    v_batch t_rental_batch;

    v_batch_number  PLS_INTEGER := 0;
    v_total_rows    PLS_INTEGER := 0;
    v_batch_total   NUMBER(14,2);
    v_grand_total   NUMBER(14,2) := 0;

    v_batch_size    PLS_INTEGER;

BEGIN
    v_batch_size := NVL(p_batch_size, fn_get_setting('BULK_BATCH_SIZE', 50));

    IF v_batch_size <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20071,
            'Batch size must be greater than zero.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('======================================');
    DBMS_OUTPUT.PUT_LINE(' TOOLRENT BULK RENTAL REVIEW');
    DBMS_OUTPUT.PUT_LINE(' Batch size: ' || v_batch_size);
    DBMS_OUTPUT.PUT_LINE('======================================');

    OPEN c_rental_review;

    LOOP
        FETCH c_rental_review
        BULK COLLECT INTO v_batch
        LIMIT v_batch_size;

        EXIT WHEN v_batch.COUNT = 0;

        v_batch_number := v_batch_number + 1;
        v_batch_total := 0;

        FOR i IN 1 .. v_batch.COUNT LOOP

            v_batch_total :=
                v_batch_total + v_batch(i).TOTAL_AMOUNT;

            v_total_rows := v_total_rows + 1;

            IF v_total_rows <= 3 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'Sample order: ' ||
                    v_batch(i).ORDER_ID ||
                    ' | Customer: ' ||
                    v_batch(i).FULL_NAME ||
                    ' | Equipment: ' ||
                    v_batch(i).PRODUCT_NAME
                );
            END IF;

        END LOOP;

        v_grand_total := v_grand_total + v_batch_total;

        DBMS_OUTPUT.PUT_LINE(
            'Batch ' || v_batch_number ||
            ' | Records: ' || v_batch.COUNT ||
            ' | Batch amount: ' ||
            TO_CHAR(v_batch_total, 'FM999999999990.00')
        );

    END LOOP;

    CLOSE c_rental_review;

    DBMS_OUTPUT.PUT_LINE('--------------------------------------');
    DBMS_OUTPUT.PUT_LINE(
        'Total batches processed: ' || v_batch_number
    );
    DBMS_OUTPUT.PUT_LINE(
        'Total rental records: ' || v_total_rows
    );
    DBMS_OUTPUT.PUT_LINE(
        'Grand rental amount: ' ||
        TO_CHAR(v_grand_total, 'FM999999999990.00')
    );
    DBMS_OUTPUT.PUT_LINE('======================================');

EXCEPTION
    WHEN OTHERS THEN
        IF c_rental_review%ISOPEN THEN
            CLOSE c_rental_review;
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            'Rental review failed: ' || SQLERRM
        );

        RAISE;
END PR_BULK_RENTAL_REVIEW;
/
