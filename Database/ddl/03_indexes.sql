/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
CREATE INDEX idx_rental_order_customer_id
    ON rental_order (customer_id)
    TABLESPACE toolrent_idx;

CREATE INDEX idx_rental_order_equipment_id
    ON rental_order (equipment_id)
    TABLESPACE toolrent_idx;

CREATE INDEX idx_rental_order_order_date_customer
    ON rental_order (order_date, customer_id)
    TABLESPACE toolrent_idx;

CREATE INDEX idx_maintenance_log_equipment_id
    ON maintenance_log (equipment_id)
    TABLESPACE toolrent_idx;

CREATE INDEX idx_support_ticket_customer_id
    ON support_ticket (customer_id)
    TABLESPACE toolrent_idx;

CREATE INDEX idx_support_ticket_status_priority
    ON support_ticket (status, priority_level)
    TABLESPACE toolrent_idx;

CREATE INDEX idx_customer_upper_email
    ON customer (UPPER(email))
    TABLESPACE toolrent_idx;

SELECT i.index_name,
       i.table_name,
       i.index_type,
       i.uniqueness,
       i.tablespace_name,
       i.status,
       LISTAGG(c.column_name, ', ') WITHIN GROUP (ORDER BY c.column_position)
           AS indexed_columns
FROM   user_indexes i
JOIN   user_ind_columns c
       ON c.index_name = i.index_name
WHERE  i.table_name IN ('CUSTOMER', 'INVENTORY', 'RENTAL_ORDER',
                        'MAINTENANCE_LOG', 'SUPPORT_TICKET')
GROUP  BY i.index_name, i.table_name, i.index_type, i.uniqueness,
          i.tablespace_name, i.status
ORDER  BY i.table_name, i.index_name;
