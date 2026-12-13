\# ToolRent: Equipment tool rental \& travel gear

\## Phase IV — Physical Data Dictionary



\### 1. Physical design overview



The database contains five normalized tables based on the Phase II logical design:



1\. `CUSTOMER`

2\. `INVENTORY`

3\. `RENTAL\_ORDER`

4\. `MAINTENANCE\_LOG`

5\. `SUPPORT\_TICKET`



The five source CSV files contain 1,308 records in total:



| Source file | Records |

|---|---:|

| customers.csv | 200 |

| inventory.csv | 100 |

| orders.csv | 470 |

| maintenance\_logs.csv | 153 |

| support\_tickets.csv | 385 |

| \*\*Total\*\* | \*\*1,308\*\* |



The physical design uses Oracle data types. All identifiers use `NUMBER(10,0)`. Text columns use `VARCHAR2` with character semantics. Date-only fields use `DATE`, while fields containing date and time use `TIMESTAMP`.



\### 2. CUSTOMER



| Column | Oracle data type | Null allowed? | Description |

|---|---|---|---|

| customer\_id | NUMBER(10,0) | No | Primary key; source customer ID. |

| full\_name | VARCHAR2(100 CHAR) | No | Customer's full name. |

| email | VARCHAR2(254 CHAR) | No | Customer email address; not unique. |

| phone | VARCHAR2(30 CHAR) | Yes | Customer telephone number. |

| join\_date | DATE | Yes | Date the customer joined. |



\*\*Constraints\*\*

\- Primary key: `PK\_CUSTOMER`

\- Required fields: `customer\_id`, `full\_name`, `email`

\- No unique constraint on email because duplicate email values occur in the source data.



\### 3. INVENTORY



| Column | Oracle data type | Null allowed? | Description |

|---|---|---|---|

| equipment\_id | NUMBER(10,0) | No | Primary key; source inventory ID. |

| product\_name | VARCHAR2(100 CHAR) | No | Equipment or product name. |

| category | VARCHAR2(30 CHAR) | No | Equipment category. |

| availability | NUMBER(6,0) | Yes | Available quantity. |

| last\_maintenance | TIMESTAMP | Yes | Date and time of the last maintenance. |



\*\*Constraints\*\*

\- Primary key: `PK\_INVENTORY`

\- Required fields: `equipment\_id`, `product\_name`, `category`

\- Category check: `Camping`, `Climbing`, or `Water Sports`.

\- Availability check: value must be zero or greater when supplied.



\### 4. RENTAL\_ORDER



| Column | Oracle data type | Null allowed? | Description |

|---|---|---|---|

| order\_id | NUMBER(10,0) | No | Primary key; source order ID. |

| customer\_id | NUMBER(10,0) | No | Foreign key referencing CUSTOMER. |

| equipment\_id | NUMBER(10,0) | No | Foreign key referencing INVENTORY. |

| order\_date | TIMESTAMP | No | Date and time of the order. |

| return\_date | TIMESTAMP | Yes | Date and time of return; may be missing for unreturned orders. |

| total\_amount | NUMBER(12,2) | No | Total rental amount. |

| rental\_duration\_days | NUMBER(5,0) | No | Rental duration in days. |



\*\*Constraints\*\*

\- Primary key: `PK\_RENTAL\_ORDER`

\- Foreign keys: `FK\_ORDER\_CUSTOMER`, `FK\_ORDER\_INVENTORY`

\- `return\_date` must not be earlier than `order\_date` when supplied.

\- `total\_amount` must be zero or greater.

\- `rental\_duration\_days` must be greater than zero.



\### 5. MAINTENANCE\_LOG



| Column | Oracle data type | Null allowed? | Description |

|---|---|---|---|

| maintenance\_id | NUMBER(10,0) | No | Primary key; source maintenance ID. |

| equipment\_id | NUMBER(10,0) | No | Foreign key referencing INVENTORY. |

| maintenance\_date | TIMESTAMP | No | Date and time of maintenance. |

| notes | VARCHAR2(500 CHAR) | Yes | Maintenance notes. |

| maintenance\_cost | NUMBER(12,2) | No | Cost of maintenance. |

| next\_due\_date | DATE | No | Scheduled next maintenance date. |



\*\*Constraints\*\*

\- Primary key: `PK\_MAINTENANCE\_LOG`

\- Foreign key: `FK\_MAINTENANCE\_INVENTORY`

\- `maintenance\_cost` must be zero or greater.



\*\*Source-data note:\*\* Three records have a `next\_due\_date` earlier than the maintenance date. These records will be reviewed and documented during the cleaning and validation stage. The design will not silently change their dates.



\### 6. SUPPORT\_TICKET



| Column | Oracle data type | Null allowed? | Description |

|---|---|---|---|

| ticket\_id | NUMBER(10,0) | No | Primary key; source support ticket ID. |

| customer\_id | NUMBER(10,0) | No | Foreign key referencing CUSTOMER. |

| ticket\_date | TIMESTAMP | Yes | Date and time the ticket was created. |

| status | VARCHAR2(20 CHAR) | No | Current ticket status. |

| priority\_level | VARCHAR2(10 CHAR) | No | Ticket priority. |

| resolution\_time\_hours | NUMBER(6,0) | No | Time taken to resolve the ticket, in hours. |



\*\*Constraints\*\*

\- Primary key: `PK\_SUPPORT\_TICKET`

\- Foreign key: `FK\_TICKET\_CUSTOMER`

\- Status check: `Open`, `In Progress`, or `Resolved`.

\- Priority check: `Low`, `Medium`, or `High`.

\- `resolution\_time\_hours` must be zero or greater.



\### 7. Relationship and foreign-key rules



| Parent table | Child table | Foreign-key column | Relationship | Delete rule |

|---|---|---|---|---|

| CUSTOMER | RENTAL\_ORDER | customer\_id | One customer can have zero or many orders; each order has one customer. | NO ACTION |

| INVENTORY | RENTAL\_ORDER | equipment\_id | One equipment item can appear in zero or many orders; each order references one item. | NO ACTION |

| INVENTORY | MAINTENANCE\_LOG | equipment\_id | One equipment item can have zero or many maintenance records; each record references one item. | NO ACTION |

| CUSTOMER | SUPPORT\_TICKET | customer\_id | One customer can have zero or many tickets; each ticket has one customer. | NO ACTION |



`NO ACTION` is selected for the actual relationships because rental, maintenance, and support records are historical business records. A parent record cannot be deleted while dependent records still reference it.



Oracle's `ON DELETE SET NULL` requires a nullable foreign-key column. The four foreign keys are mandatory in the logical design, so that action is not used in the actual model. `ON DELETE CASCADE` is also avoided because it could delete valuable historical records.



The behavior of `CASCADE` and `SET NULL` will be demonstrated separately using test tables during the delete-rule testing task.



\### Foreign-key deletion policy and justification



The ToolRent database uses `NO ACTION` for all four actual foreign-key relationships.



This policy prevents deletion of a customer or equipment item while related rental orders, maintenance logs or support tickets still reference it. These records represent business history and should not be removed automatically.



Oracle supports `ON DELETE CASCADE` and `ON DELETE SET NULL` as alternative foreign-key actions. However, these actions are not appropriate for the four actual relationships in the current ToolRent logical design:



\- `CASCADE` could automatically delete historical rental, maintenance or support records.

\- `SET NULL` requires a nullable foreign-key column, whereas the four foreign keys in the logical design are mandatory.



The two alternative actions will therefore be demonstrated using isolated test tables. This demonstrates Oracle's behaviour without changing the actual ToolRent relationships.



| Relationship | Actual delete rule | Justification |

|---|---|---|

| CUSTOMER → RENTAL\_ORDER | NO ACTION | Preserve rental history. |

| INVENTORY → RENTAL\_ORDER | NO ACTION | Preserve rental history. |

| INVENTORY → MAINTENANCE\_LOG | NO ACTION | Preserve maintenance history. |

| CUSTOMER → SUPPORT\_TICKET | NO ACTION | Preserve support history. |



\## Foreign-Key Delete Rules and Referential Integrity



\### 1. Oracle Foreign-Key Delete Rules



Oracle supports different foreign-key deletion rules that determine what happens to child records when a referenced parent record is deleted.



| Rule | Oracle Support | What Happens to Child Rows | When and Why to Apply the Rule |

|---|---|---|---|

| ON DELETE CASCADE | Supported | When a parent row is deleted, all child rows referencing that parent are automatically deleted. | Apply when child records depend entirely on the parent and have no independent business value. It is suitable for dependent records that should not exist without their parent. |

| ON DELETE SET NULL | Supported (the foreign-key column must be nullable) | When a parent row is deleted, the foreign-key values in the related child rows are changed to NULL. The child rows remain in the database. | Apply when child records must be retained even after their parent is deleted and the relationship is optional. |

| NO ACTION / RESTRICT | NO ACTION is Oracle's default when no delete clause is specified. The RESTRICT keyword is not supported in Oracle. | If child rows reference a parent row, Oracle rejects the parent deletion. The child rows remain unchanged. | Apply when historical or dependent records must be preserved and a parent must not be deleted while related child records exist. |

| ON UPDATE CASCADE | Not supported in Oracle. It is available in some other database systems, including MySQL and PostgreSQL. | Oracle does not automatically update child foreign-key values when a parent primary-key value changes. | Use stable primary keys and controlled transactions to update dependent foreign-key values explicitly when a key change is necessary. |



\### 2. Foreign-Key Decision Table for ToolRent



ToolRent contains four foreign-key relationships connecting the CUSTOMER, INVENTORY, RENTAL\_ORDER, MAINTENANCE\_LOG and SUPPORT\_TICKET tables.



The following table documents the selected deletion rule for each relationship.



| Parent Table | Child Table | Foreign-Key Column | Selected Delete Rule | Reason for Selection |

|---|---|---|---|---|

| CUSTOMER | RENTAL\_ORDER | customer\_id | NO ACTION | Prevents deletion of customers who have rental records. This protects rental transaction history and maintains referential integrity. |

| INVENTORY | RENTAL\_ORDER | equipment\_id | NO ACTION | Prevents deletion of equipment that is referenced by rental orders. This preserves historical rental information. |

| INVENTORY | MAINTENANCE\_LOG | equipment\_id | NO ACTION | Prevents deletion of equipment that has maintenance records. This protects equipment maintenance history. |

| CUSTOMER | SUPPORT\_TICKET | customer\_id | NO ACTION | Prevents deletion of customers who have support tickets. This preserves customer support history and associated records. |



\### 3. Justification for the Selected Delete Rules



The NO ACTION rule was selected for all four business relationships because ToolRent is designed to preserve important historical business records.



Rental orders, maintenance logs and support tickets provide information needed for operational tracking, reporting and accountability. Automatically deleting these records through ON DELETE CASCADE could result in the permanent loss of valuable business information.



Using ON DELETE SET NULL would also be inappropriate for these relationships because the foreign-key columns are mandatory in the current database design. Changing them to NULL would violate the intended data model.



Therefore, NO ACTION provides the most appropriate protection for the four production relationships. A parent record cannot be deleted while dependent child records still reference it.



\### 4. Demonstration of Foreign-Key Delete Rules



The three supported deletion behaviours were demonstrated using separate temporary demonstration tables. These tests were conducted independently of the main ToolRent business tables so that the production relationships and historical records would not be affected.



| Delete Rule | Test Performed | Expected Result | Demonstrated Behaviour |

|---|---|---|---|

| ON DELETE CASCADE | A parent record containing related child records was deleted. | The parent and its related child records were deleted automatically. | Confirms automatic deletion of dependent child records. |

| ON DELETE SET NULL | A parent record containing related child records was deleted. | The parent was deleted, while the child records remained with their foreign-key values changed to NULL. | Confirms that child records can be retained without their original parent. |

| NO ACTION | An attempt was made to delete a parent record that still had related child records. | Oracle rejected the deletion and the child records remained unchanged. | Confirms protection against deleting referenced parent records. |



The demonstrations confirmed the different behaviours of the three deletion rules while keeping the actual ToolRent business relationships protected.



\### 5. Handling Primary-Key Updates in Oracle



Oracle does not support the ON UPDATE CASCADE clause. Therefore, ToolRent uses stable primary-key values that are not normally changed after records are created.



If a primary-key update becomes necessary, the operation must be handled through a controlled transaction that explicitly updates the related foreign-key values in the child tables before updating the parent key. All dependent updates should be completed together and committed only after the required integrity checks succeed.



This approach preserves referential integrity without relying on automatic update cascading.



\### 8. Source-data observations and physical sizing



The selected character lengths provide room beyond the longest values observed in the supplied files:



| Column | Maximum observed length | Selected Oracle type |

|---|---:|---|

| CUSTOMER.full\_name | 15 | VARCHAR2(100 CHAR) |

| CUSTOMER.email | 27 | VARCHAR2(254 CHAR) |

| CUSTOMER.phone | 15 | VARCHAR2(30 CHAR) |

| INVENTORY.product\_name | 19 | VARCHAR2(100 CHAR) |

| INVENTORY.category | 12 | VARCHAR2(30 CHAR) |

| MAINTENANCE\_LOG.notes | 74 | VARCHAR2(500 CHAR) |

| SUPPORT\_TICKET.status | 11 | VARCHAR2(20 CHAR) |

| SUPPORT\_TICKET.priority\_level | 6 | VARCHAR2(10 CHAR) |



Numeric source ranges:



| Column | Observed range | Selected Oracle type |

|---|---:|---|

| INVENTORY.availability | 0–20 | NUMBER(6,0) |

| RENTAL\_ORDER.total\_amount | 10.00–488.76 | NUMBER(12,2) |

| RENTAL\_ORDER.rental\_duration\_days | 5–26 | NUMBER(5,0) |

| MAINTENANCE\_LOG.maintenance\_cost | 5.03–199.05 | NUMBER(12,2) |

| SUPPORT\_TICKET.resolution\_time\_hours | 8–67 | NUMBER(6,0) |



\### 9. Null values and uniqueness decisions



The following source fields contain missing values and therefore remain nullable:



| Table | Column | Missing records |

|---|---|---:|

| CUSTOMER | phone | 17 |

| CUSTOMER | join\_date | 13 |

| RENTAL\_ORDER | return\_date | 40 |

| MAINTENANCE\_LOG | notes | 10 |



All primary-key columns are mandatory. Source primary keys contain no duplicates. Email is not unique: duplicate email values occur in the source, so email will not receive a unique constraint.



\### 10. Normalization justification



The design retains the five entities identified in Phase II and their existing relationships.



\- \*\*First Normal Form (1NF):\*\* Each column stores a single value, and each table has a primary key.

\- \*\*Second Normal Form (2NF):\*\* Each table uses a single-column primary key, and non-key attributes depend on the whole primary key.

\- \*\*Third Normal Form (3NF):\*\* Non-key attributes describe their own entity and depend on that entity's key. Customer details are kept in CUSTOMER, equipment details in INVENTORY, rental details in RENTAL\_ORDER, maintenance details in MAINTENANCE\_LOG, and ticket details in SUPPORT\_TICKET.



No junction table is required because the logical design contains no many-to-many relationship.



\### 11. Tablespace allocation



The physical tables will be created in the Phase III data tablespace. Indexes will be created in the Phase III index tablespace. Temporary operations will use the Phase III temporary tablespace. The existing PDB, schema owner, and tablespaces will be reused.



\### 12. Implementation note



The physical definitions in this document will be implemented through the Phase IV SQL scripts:



\- `database/ddl/01\_create\_tables.sql`

\- `database/ddl/02\_constraints.sql`

\- `database/ddl/03\_indexes.sql`

\- `database/ddl/04\_views.sql`



The staging, cleaning, loading, testing, and validation scripts will be stored in their designated folders. All source records and cleaning decisions will be accounted for during loading and validation.

