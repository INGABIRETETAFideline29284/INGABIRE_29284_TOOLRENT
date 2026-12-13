ToolRent: Equipment tool rental \& travel gear

Phase II — Normalization report

1\. Purpose and source

This document explains the normalization of the actual Version 4 source dataset into a relational design for ToolRent.



Source: https://databasesample.com/datasets/travel-gear-and-equipment-rental-platform

Source dataset: Outdoor gear rental orders, inventory, maintenance logs and support tickets

Files used: customers.csv, inventory.csv, orders.csv, maintenance\_logs.csv, support\_tickets.csv

Source rows: 1,308 in total (200 customers, 100 inventory records, 470 orders, 153 maintenance logs and 385 support tickets).



The source is already delivered as five related CSV tables. Therefore, this report does not falsely claim that the original download is one wide unnormalised CSV. For teaching the UNF-to-3NF process, the first example reconstructs a nested customer-centred record from actual rows in the five files, then shows how that nested view resolves back into the five source relations.

2\. Entities identified

1\. CUSTOMER — a person/account that may place rental orders and raise support tickets.

2\. INVENTORY — a catalogue/inventory record for a rentable equipment item or product.

3\. RENTAL\_ORDER — one rental transaction linked to one customer and one inventory record.

4\. MAINTENANCE\_LOG — one maintenance event linked to one inventory record.

5\. SUPPORT\_TICKET — one support interaction linked to one customer.

The dataset has four foreign-key relationships. It does not contain an order-line table or a separate product-category table. Each order row points to one equipment\_id; a junction table is not required by the relationships present in this source.

3\. Functional dependencies

The source uses a single-column surrogate identifier in each table. The observed key dependencies are:

\- CUSTOMER.id → full\_name, email, phone, join\_date

\- INVENTORY.id → product\_name, category, availability, last\_maintenance

\- RENTAL\_ORDER.id → customer\_id, equipment\_id, order\_date, return\_date, total\_amount, rental\_duration\_days

\- MAINTENANCE\_LOG.id → equipment\_id, maintenance\_date, notes, maintenance\_cost, next\_due\_date

\- SUPPORT\_TICKET.id → customer\_id, ticket\_date, status, priority\_level, resolution\_time\_hours

Do not assume email, full\_name, phone or product\_name is unique. The supplied rows contain repeated values in these columns.

4\. UNF — Unnormalised nested representation

A customer-centred UNF record can contain repeating arrays of orders and support tickets. The following three records are built from real source rows. The nested arrays are shown to expose the repeating groups; they are not proposed as the final table design.

\[

&#x20; {

&#x20;   "customer\_id": 1,

&#x20;   "name": "Amir Sato",

&#x20;   "email": "amir.sato@example.org",

&#x20;   "join\_date": "2022-03-15",

&#x20;   "orders": \[

&#x20;     {

&#x20;       "order\_id": 1,

&#x20;       "equipment": "Travel Chair",

&#x20;       "category": "Camping",

&#x20;       "order\_date": "2021-11-12 13:46:52",

&#x20;       "return\_date": "2021-11-29 23:57:12",

&#x20;       "total\_amount": 34.47,

&#x20;       "rental\_duration\_days": 12

&#x20;     },

&#x20;     {

&#x20;       "order\_id": 5,

&#x20;       "equipment": "Smart Speaker",

&#x20;       "category": "Camping",

&#x20;       "order\_date": "2022-10-06 18:12:20",

&#x20;       "return\_date": "2022-10-11 06:54:51",

&#x20;       "total\_amount": 52.04,

&#x20;       "rental\_duration\_days": 16

&#x20;     }

&#x20;   ],

&#x20;   "support\_tickets": \[

&#x20;     {

&#x20;       "ticket\_id": 374,

&#x20;       "ticket\_date": "2022-07-23 19:13:20",

&#x20;       "status": "Open"

&#x20;     }

&#x20;   ]

&#x20; },

&#x20; {

&#x20;   "customer\_id": 2,

&#x20;   "name": "Yara Wang",

&#x20;   "email": "yara.wang@example.org",

&#x20;   "join\_date": "2022-03-11",

&#x20;   "orders": \[

&#x20;     {

&#x20;       "order\_id": 74,

&#x20;       "equipment": "Modern Kettle",

&#x20;       "category": "Camping",

&#x20;       "order\_date": "2020-08-30 23:47:50",

&#x20;       "return\_date": "2020-09-21 23:21:35",

&#x20;       "total\_amount": 153.95,

&#x20;       "rental\_duration\_days": 16

&#x20;     },

&#x20;     {

&#x20;       "order\_id": 115,

&#x20;       "equipment": "Travel Umbrella",

&#x20;       "category": "Climbing",

&#x20;       "order\_date": "2020-07-18 20:58:14",

&#x20;       "return\_date": null,

&#x20;       "total\_amount": 277.99,

&#x20;       "rental\_duration\_days": 9

&#x20;     }

&#x20;   ],

&#x20;   "support\_tickets": \[

&#x20;     {

&#x20;       "ticket\_id": 45,

&#x20;       "ticket\_date": "2023-08-23 07:45:36",

&#x20;       "status": "In Progress"

&#x20;     }

&#x20;   ]

&#x20; },

&#x20; {

&#x20;   "customer\_id": 3,

&#x20;   "name": "Maja Hassan",

&#x20;   "email": "maja.hassan@example.net",

&#x20;   "join\_date": "2021-05-14",

&#x20;   "orders": \[

&#x20;     {

&#x20;       "order\_id": 182,

&#x20;       "equipment": "Eco Bottle",

&#x20;       "category": "Camping",

&#x20;       "order\_date": "2021-05-04 01:46:29",

&#x20;       "return\_date": "2021-05-13 04:17:45",

&#x20;       "total\_amount": 478.23,

&#x20;       "rental\_duration\_days": 8

&#x20;     }

&#x20;   ],

&#x20;   "support\_tickets": \[

&#x20;     {

&#x20;       "ticket\_id": 250,

&#x20;       "ticket\_date": "2020-09-02 21:42:49",

&#x20;       "status": "Open"

&#x20;     }

&#x20;   ]

&#x20; }

]

UNF issue: orders and support\_tickets are repeating groups inside one customer record. Each array can contain zero, one or many child records. The record is not a flat relational row with one value per field.

5\. 1NF — Atomic values and one row per repeating item

To reach 1NF, expand each order array so that one row represents one rental order. Customer and equipment details are repeated on each flattened order row at this stage. Each field contains one atomic value; the order list is no longer stored inside a cell.



The following are three real rental-order rows from the original files, joined to their actual customer and inventory records:

order\_id	customer\_id	full\_name	email	equipment\_id	product\_name	category	order\_date	return\_date	total\_amount	rental\_duration\_days

1	1	Amir Sato	amir.sato@example.org	51	Travel Chair	Camping	2021-11-12 13:46:52	2021-11-29 23:57:12	34.47	12

2	99	Paula Jensen	paula.jensen@example.net	15	Deluxe Router	Climbing	2021-11-18 08:15:07	NULL	91.27	18

3	194	Diego Smith	diego.smith@example.com	98	Deluxe Planter	Camping	2022-04-02 11:14:15	2022-04-27 22:02:26	109.48	12





Dependency/repeating-group removed: The repeating orders\[] group is expanded into one row per order, removing the repeating group from the customer record. Support tickets are handled similarly as separate rows keyed by support\_tickets.id.

6\. 2NF — Remove partial dependencies

In the illustrative flattened order relation, the natural business context contains customer and equipment facts alongside order facts. Those facts depend on their own entity identifiers, not on the order's attributes. The source's surrogate order\_id is a single-column key, so there is no literal composite-key partial dependency in the supplied orders.csv. The split below makes the separate entity dependencies explicit and prevents customer/equipment details from being redundantly stored with every order.

CUSTOMER sample (three real rows)

id	full\_name	email	phone	join\_date

1	Amir Sato	amir.sato@example.org	+1-202-555-0141	2022-03-15

2	Yara Wang	yara.wang@example.org	+1-512-555-0134	2022-03-11

3	Maja Hassan	maja.hassan@example.net	+1-305-555-0163	2021-05-14





INVENTORY sample (three real rows)

id	product\_name	category	availability	last\_maintenance

1	Heavy Duty Monitor	Water Sports	1	2021-07-02 13:36:30

2	Premium Planter	Climbing	16	2023-01-16 17:09:29

3	Premium Speaker	Water Sports	15	2022-03-20 14:02:18





RENTAL\_ORDER sample (three real rows)

id	customer\_id	equipment\_id	order\_date	return\_date	total\_amount	rental\_duration\_days

1	1	51	2021-11-12 13:46:52	2021-11-29 23:57:12	34.47	12

2	99	15	2021-11-18 08:15:07	NULL	91.27	18

3	194	98	2022-04-02 11:14:15	2022-04-27 22:02:26	109.48	12





Dependency removed: Customer attributes depend on customer\_id, equipment attributes depend on equipment\_id, and transaction attributes depend on order\_id; splitting them into CUSTOMER, INVENTORY and RENTAL\_ORDER removes the repeated customer/equipment facts from the order rows. This is an entity-separation/decomposition step; because the original order key is a single-column ID, it should not be mislabelled as a proven composite-key partial dependency.

7\. 3NF — Remove transitive dependencies

The final relations are:

\- CUSTOMER(id, full\_name, email, phone, join\_date)

\- INVENTORY(id, product\_name, category, availability, last\_maintenance)

\- RENTAL\_ORDER(id, customer\_id, equipment\_id, order\_date, return\_date, total\_amount, rental\_duration\_days)

\- MAINTENANCE\_LOG(id, equipment\_id, maintenance\_date, notes, maintenance\_cost, next\_due\_date)

\- SUPPORT\_TICKET(id, customer\_id, ticket\_date, status, priority\_level, resolution\_time\_hours)

The following three-row samples show the additional child relations using actual records.

MAINTENANCE\_LOG sample

id	equipment\_id	maintenance\_date	notes	maintenance\_cost	next\_due\_date

1	77	2023-01-18 07:51:59	The reviewer confirmed the details and the account w...	68.05	2023-03-25

2	74	2021-01-02 15:35:27	The invoice was resolved after a duplicate check.	168.5	2023-07-16

3	51	2023-09-02 10:01:23	The supplier asked for a change and the request was ...	10.93	2024-09-06





SUPPORT\_TICKET sample

id	customer\_id	ticket\_date	status	priority\_level	resolution\_time\_hours

1	139	2021-04-06 11:38:11	Resolved	Medium	30

2	10	2022-06-06 15:47:40	Resolved	Medium	36

3	120	2021-04-12 18:46:35	In Progress	Low	24





Dependency removed: Maintenance-event attributes depend on maintenance\_logs.id, and support-ticket attributes depend on support\_tickets.id; keeping them in their own child relations avoids storing repeating maintenance or support-event details in CUSTOMER or INVENTORY. In the supplied attributes, no additional non-key-to-non-key dependency is demonstrated, so the five source relations already satisfy the practical 3NF test under the listed functional dependencies.

3NF reasoning and boundary

\- Every relation has a primary key.

\- Every non-key attribute depends on the key, the whole key and nothing but the key.

\- Customer, inventory, rental, maintenance and ticket facts are stored in their own relations.

\- category, status and priority\_level are retained as text attributes because this source provides no separate category/status/priority entities with additional attributes. A lookup table could be introduced later if the system needs category descriptions or managed workflows, but it is not required to represent this source.

\- email is not declared unique because two repeated email groups exist in the raw customer data.

8\. Final relationship model

\- CUSTOMER 1 — 0..\* RENTAL\_ORDER; each RENTAL\_ORDER references exactly one CUSTOMER.

\- INVENTORY 1 — 0..\* RENTAL\_ORDER; each RENTAL\_ORDER references exactly one INVENTORY row.

\- INVENTORY 1 — 0..\* MAINTENANCE\_LOG; each MAINTENANCE\_LOG references exactly one INVENTORY row.

\- CUSTOMER 1 — 0..\* SUPPORT\_TICKET; each SUPPORT\_TICKET references exactly one CUSTOMER.

The parent-side minimum is zero because a customer or inventory item can exist before any related child row is created. The child-side parent reference is mandatory in the source data and all tested foreign keys are valid.

9\. Raw-field mapping and Phase IV conversion checklist

Source file	Raw field	Target table.column	Target logical meaning	Phase IV handling

customers.csv	id	CUSTOMER.customer\_id	Customer identifier	Preserve as integer PK

customers.csv	full\_name	CUSTOMER.full\_name	Customer full name	Preserve text

customers.csv	email	CUSTOMER.email	Customer email	Preserve text; do not assume unique

customers.csv	phone	CUSTOMER.phone	Customer phone	Nullable text

customers.csv	join\_date	CUSTOMER.join\_date	Date customer joined	Text → DATE; nullable

inventory.csv	id	INVENTORY.equipment\_id	Inventory identifier	Preserve as integer PK

inventory.csv	product\_name	INVENTORY.product\_name	Equipment/product name	Preserve text

inventory.csv	category	INVENTORY.category	Equipment category	Preserve text; validate known values

inventory.csv	availability	INVENTORY.availability	Available quantity	Integer; source permits nullable

inventory.csv	last\_maintenance	INVENTORY.last\_maintenance	Last maintenance timestamp	Text → TIMESTAMP; source permits nullable

orders.csv	id	RENTAL\_ORDER.order\_id	Rental order identifier	Preserve as integer PK

orders.csv	customer\_id	RENTAL\_ORDER.customer\_id	Customer placing order	Integer FK → CUSTOMER

orders.csv	equipment\_id	RENTAL\_ORDER.equipment\_id	Equipment rented	Integer FK → INVENTORY

orders.csv	order\_date	RENTAL\_ORDER.order\_date	Order timestamp	Text → TIMESTAMP

orders.csv	return\_date	RENTAL\_ORDER.return\_date	Expected/recorded return timestamp	Text → TIMESTAMP; nullable

orders.csv	total\_amount	RENTAL\_ORDER.total\_amount	Total rental amount	Numeric decimal

orders.csv	rental\_duration\_days	RENTAL\_ORDER.rental\_duration\_days	Rental duration in days	Integer

maintenance\_logs.csv	id	MAINTENANCE\_LOG.maintenance\_id	Maintenance event identifier	Preserve as integer PK

maintenance\_logs.csv	equipment\_id	MAINTENANCE\_LOG.equipment\_id	Equipment maintained	Integer FK → INVENTORY

maintenance\_logs.csv	maintenance\_date	MAINTENANCE\_LOG.maintenance\_date	Maintenance timestamp	Text → TIMESTAMP

maintenance\_logs.csv	notes	MAINTENANCE\_LOG.notes	Maintenance notes	Nullable text

maintenance\_logs.csv	maintenance\_cost	MAINTENANCE\_LOG.maintenance\_cost	Maintenance cost	Numeric decimal

maintenance\_logs.csv	next\_due\_date	MAINTENANCE\_LOG.next\_due\_date	Next maintenance due date	Text → DATE

support\_tickets.csv	id	SUPPORT\_TICKET.ticket\_id	Support ticket identifier	Preserve as integer PK

support\_tickets.csv	customer\_id	SUPPORT\_TICKET.customer\_id	Customer who raised ticket	Integer FK → CUSTOMER

support\_tickets.csv	ticket\_date	SUPPORT\_TICKET.ticket\_date	Ticket creation timestamp	Text → TIMESTAMP

support\_tickets.csv	status	SUPPORT\_TICKET.status	Ticket status	Preserve text; validate values

support\_tickets.csv	priority\_level	SUPPORT\_TICKET.priority\_level	Ticket priority	Preserve text; validate values

support\_tickets.csv	resolution\_time\_hours	SUPPORT\_TICKET.resolution\_time\_hours	Recorded resolution time	Integer





Dropped fields: None. Every raw CSV field is retained in the logical design. No raw field is discarded in Phase II.

10\. Primary and foreign key plan

Table	Primary key	Foreign keys

CUSTOMER	customer\_id	None

INVENTORY	equipment\_id	None

RENTAL\_ORDER	order\_id	customer\_id → CUSTOMER; equipment\_id → INVENTORY

MAINTENANCE\_LOG	maintenance\_id	equipment\_id → INVENTORY

SUPPORT\_TICKET	ticket\_id	customer\_id → CUSTOMER





11\. Phase II conclusion

The source is already distributed across five related CSV tables. The logical design retains those five entities, makes their key dependencies explicit and documents their four relationships. The raw data is preserved unchanged. The quality findings and conversion checklist are carried forward to Phase IV, where staging, cleaning decisions, constraints and Oracle data types will be implemented and tested.

