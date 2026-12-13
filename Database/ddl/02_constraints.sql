/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
ALTER TABLE customer MODIFY (
    customer_id CONSTRAINT nn_customer_customer_id NOT NULL,
    full_name   CONSTRAINT nn_customer_full_name   NOT NULL,
    email       CONSTRAINT nn_customer_email       NOT NULL
);

ALTER TABLE customer ADD CONSTRAINT pk_customer
    PRIMARY KEY (customer_id)
    USING INDEX TABLESPACE toolrent_idx
    ENABLE VALIDATE;

ALTER TABLE customer ADD CONSTRAINT ck_customer_email
    CHECK (REGEXP_LIKE(email, '^[^@ ]+@[^@ ]+\.[^@ ]+$'))
    ENABLE VALIDATE;

ALTER TABLE inventory MODIFY (
    equipment_id CONSTRAINT nn_inventory_equipment_id NOT NULL,
    product_name CONSTRAINT nn_inventory_product_name NOT NULL,
    category     CONSTRAINT nn_inventory_category     NOT NULL
);

ALTER TABLE inventory ADD CONSTRAINT pk_inventory
    PRIMARY KEY (equipment_id)
    USING INDEX TABLESPACE toolrent_idx
    ENABLE VALIDATE;

ALTER TABLE inventory ADD CONSTRAINT ck_inventory_category
    CHECK (category IN ('Camping', 'Climbing', 'Water Sports'))
    ENABLE VALIDATE;

ALTER TABLE inventory ADD CONSTRAINT ck_inventory_availability
    CHECK (availability >= 0)
    ENABLE VALIDATE;

ALTER TABLE rental_order MODIFY (
    order_id             CONSTRAINT nn_rental_order_order_id     NOT NULL,
    customer_id          CONSTRAINT nn_rental_order_customer_id  NOT NULL,
    equipment_id         CONSTRAINT nn_rental_order_equipment_id NOT NULL,
    order_date           CONSTRAINT nn_rental_order_order_date   NOT NULL,
    total_amount         CONSTRAINT nn_rental_order_total_amount NOT NULL,
    rental_duration_days CONSTRAINT nn_rental_order_duration     NOT NULL
);

ALTER TABLE rental_order ADD CONSTRAINT pk_rental_order
    PRIMARY KEY (order_id)
    USING INDEX TABLESPACE toolrent_idx
    ENABLE VALIDATE;

ALTER TABLE rental_order ADD CONSTRAINT fk_rental_order_customer
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
    ENABLE VALIDATE;

ALTER TABLE rental_order ADD CONSTRAINT fk_rental_order_inventory
    FOREIGN KEY (equipment_id) REFERENCES inventory (equipment_id)
    ENABLE VALIDATE;

ALTER TABLE rental_order ADD CONSTRAINT uq_rental_order_cust_equip_date
    UNIQUE (customer_id, equipment_id, order_date)
    USING INDEX TABLESPACE toolrent_idx
    ENABLE VALIDATE;

ALTER TABLE rental_order ADD CONSTRAINT ck_rental_order_total_amount
    CHECK (total_amount >= 0)
    ENABLE VALIDATE;

ALTER TABLE rental_order ADD CONSTRAINT ck_rental_order_duration
    CHECK (rental_duration_days > 0)
    ENABLE VALIDATE;

ALTER TABLE rental_order ADD CONSTRAINT ck_rental_order_return_date
    CHECK (return_date IS NULL OR return_date >= order_date)
    ENABLE VALIDATE;

ALTER TABLE maintenance_log MODIFY (
    maintenance_id   CONSTRAINT nn_maintenance_log_id        NOT NULL,
    equipment_id     CONSTRAINT nn_maintenance_log_equipment NOT NULL,
    maintenance_date CONSTRAINT nn_maintenance_log_date      NOT NULL,
    maintenance_cost CONSTRAINT nn_maintenance_log_cost      NOT NULL,
    next_due_date    CONSTRAINT nn_maintenance_log_next_due  NOT NULL
);

ALTER TABLE maintenance_log ADD CONSTRAINT pk_maintenance_log
    PRIMARY KEY (maintenance_id)
    USING INDEX TABLESPACE toolrent_idx
    ENABLE VALIDATE;

ALTER TABLE maintenance_log ADD CONSTRAINT fk_maintenance_log_inventory
    FOREIGN KEY (equipment_id) REFERENCES inventory (equipment_id)
    ON DELETE CASCADE
    ENABLE VALIDATE;

ALTER TABLE maintenance_log ADD CONSTRAINT ck_maintenance_log_cost
    CHECK (maintenance_cost >= 0)
    ENABLE VALIDATE;

ALTER TABLE support_ticket MODIFY (
    ticket_id             CONSTRAINT nn_support_ticket_ticket_id  NOT NULL,
    status                CONSTRAINT nn_support_ticket_status     NOT NULL,
    priority_level        CONSTRAINT nn_support_ticket_priority   NOT NULL,
    resolution_time_hours CONSTRAINT nn_support_ticket_resolution NOT NULL
);

ALTER TABLE support_ticket ADD CONSTRAINT pk_support_ticket
    PRIMARY KEY (ticket_id)
    USING INDEX TABLESPACE toolrent_idx
    ENABLE VALIDATE;

ALTER TABLE support_ticket ADD CONSTRAINT fk_support_ticket_customer
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
    ON DELETE SET NULL
    ENABLE VALIDATE;

ALTER TABLE support_ticket ADD CONSTRAINT ck_support_ticket_status
    CHECK (status IN ('Open', 'In Progress', 'Resolved'))
    ENABLE VALIDATE;

ALTER TABLE support_ticket ADD CONSTRAINT ck_support_ticket_priority
    CHECK (priority_level IN ('Low', 'Medium', 'High'))
    ENABLE VALIDATE;

ALTER TABLE support_ticket ADD CONSTRAINT ck_support_ticket_resolution
    CHECK (resolution_time_hours >= 0)
    ENABLE VALIDATE;

SELECT c.constraint_name,
       c.constraint_type,
       c.table_name,
       c.status,
       c.validated,
       c.delete_rule,
       r.table_name AS parent_table
FROM   user_constraints c
LEFT   JOIN user_constraints r
       ON r.constraint_name = c.r_constraint_name
WHERE  c.table_name IN ('CUSTOMER', 'INVENTORY', 'RENTAL_ORDER',
                        'MAINTENANCE_LOG', 'SUPPORT_TICKET')
ORDER  BY c.table_name, c.constraint_type, c.constraint_name;
