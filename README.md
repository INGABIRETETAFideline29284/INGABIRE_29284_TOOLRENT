# ToolRent: Equipment Tool Rental & Travel Gear

| Project detail | Value |
|---|---|
| Student | INGABIRE Teta Fideline |
| Student ID | 29284 |
| Group | Group B |
| Course | INSY 8311 – Database Development with PL/SQL |
| Database | Oracle 21c |
| Existing PDB | `TUE_29284_FIDELINE_TOOLRENT_DB` |
| Main schema | `FIDELINE_ADMIN` |
| Data tablespace | `TOOLRENT_DATA` |
| Index tablespace | `TOOLRENT_IDX` |
| Temporary tablespace | `TOOLRENT_TEMP` |

## 1. Project purpose

ToolRent manages customers, rental equipment, rental orders, maintenance history and support tickets. The database is designed to preserve rental history, track stock availability, support operational procedures and audit changes.

## 2. Data source and Phase I

The project uses the Outdoor Gear Rental dataset recorded in `data/raw/`. The five source CSV files contain 1,308 observations in total. See [`data/dataset_card.md`](data/dataset_card.md) for source, licence, record definitions and quality notes.

### Phase I – Business Process Modeling

- **Selected process:** equipment and travel-gear rental, including request, availability check, rental, return, maintenance and support.
- **Tool:** diagrams.net (draw.io), UML activity diagram with swimlanes.
- **Published diagram:**https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=ToolRent_Business_Process_Model.drawio&dark=auto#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
- **Supporting explanation:** [`docs/business_process/business_process_explanation.pdf`](docs/business_process/business_process_explanation.pdf)
- **Diagram PDF:** [`docs/business_process/business_process_diagram.pdf`](docs/business_process/business_process_diagram.pdf)

## 3. Database design and Phase IV result

The operational schema contains these five tables:

| Table | Purpose |
|---|---|
| `CUSTOMER` | Customer identity and contact details |
| `INVENTORY` | Rental equipment and available stock |
| `RENTAL_ORDER` | Rental transactions and returns |
| `MAINTENANCE_LOG` | Equipment servicing history |
| `SUPPORT_TICKET` | Customer support requests |

Phase IV also created staging and cleaning objects, constraints, indexes and reporting views. The final loaded row counts recorded during Phase IV were:

| Table | Loaded rows |
|---|---:|
| `CUSTOMER` | 200 |
| `INVENTORY` | 100 |
| `RENTAL_ORDER` | 470 |
| `MAINTENANCE_LOG` | 153 |
| `SUPPORT_TICKET` | 385 |
| **Total** | **1,308** |

Design files: [`docs/design/erd.png`](docs/design/erd.png), [`docs/design/erd.drawio`](docs/design/erd.drawio), [`docs/design/normalization.md`](docs/design/normalization.md), and [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md).

## 4. Phase V – PL/SQL business logic

Phase V is built on the five existing operational tables. It includes:

- Procedures for creating, returning and extending rentals, recording maintenance and updating ticket status.
- Functions for customer rental totals, equipment availability and support-ticket metrics.
- `PKG_TOOLRENT_OPS`, the public business API used by the desk application.
- `PR_BULK_RENTAL_REVIEW`, using an explicit cursor and `BULK COLLECT ... LIMIT`.
- Window-function analyses in `plsql/analytics/`.
- `TOOLRENT_SETTINGS`, which stores adjustable business limits.

See [`plsql/README.md`](plsql/README.md) for object dependencies and the Phase V run order.

## 5. Phase VI – Advanced Programming and Auditing

### Mandatory rule

Employees may not `INSERT`, `UPDATE` or `DELETE` on Monday–Friday or on a registered public holiday. Changes are allowed only on a Saturday or Sunday that is not a public holiday.

The rule applies to all five operational tables. Phase VI adds:

- `HOLIDAYS` – public-holiday calendar.
- `AUDIT_LOG` – records each INSERT/UPDATE/DELETE statement that reaches the business-table triggers, including database user, client, date, table, operation, policy result and reason. Oracle privilege failures that occur before a trigger are verified separately by the access-control tests.
- `PKG_RULE_CLOCK` and `FN_CHECK_RESTRICTED_DAY` – date evaluation and owner-only test-date support.
- Autonomous audit procedures – preserve denied attempts even when the business statement is rolled back.
- Four simple statement-level triggers and one compound trigger on `RENTAL_ORDER`.
- A configurable maximum number of open rentals per customer.
- `FN_SEARCH_CUSTOMERS` – bind-variable search, safe sort whitelist and escaped wildcard characters.
- `TOOLRENT_CLERK` and `TOOLRENT_VIEWER` roles/users with least-privilege access.
- SQL Trace and TKPROF scripts for two different transaction patterns.

### Important: protect the completed Phase IV/V database

**Do not rerun** the Phase III PDB/user creation scripts, Phase IV table/constraint/index/load scripts, or Phase V object-creation scripts against the already populated database. They are retained as project evidence and for a fresh installation only.

For the existing database, start with the read-only Phase VI precheck:

`plsql/triggers/00_phase6_precheck.sql`

It verifies the PDB, schema, five operational tables, Phase V prerequisites, existing triggers and compilation errors. It makes no changes.

### Phase VI order

| Order | Script | Purpose |
|---:|---|---|
| 0 | `plsql/triggers/00_phase6_precheck.sql` | Read-only precheck; inspect results first |
| 1 | `plsql/triggers/01_holidays_and_audit_log.sql` | Create missing holiday/audit tables and load holiday rows |
| 2 | `plsql/triggers/02_rule_clock_and_check_function.sql` | Create rule clock and date-check function |
| 3 | `plsql/triggers/03_audit_procedures.sql` | Create autonomous audit and enforcement procedures |
| 4 | `plsql/triggers/04_simple_triggers.sql` | Protect CUSTOMER, INVENTORY, MAINTENANCE_LOG and SUPPORT_TICKET |
| 5 | `plsql/triggers/05_compound_trigger.sql` | Protect RENTAL_ORDER and enforce open-rental limit |
| 6 | `plsql/security/01_safe_customer_search.sql` | Create SQL-injection-resistant customer search |
| 7 | `plsql/verification/02_verify_phase6_objects.sql` | Compile and verify Phase VI objects |
| 8 | `tests/phase6/01_rule_and_audit_tests.sql` | Test weekdays, weekends, holidays, audit and open-rental limit |
| 9 | `tests/phase6/02_sql_injection_tests.sql` | Compare unsafe and safe searches |
| 10 | `plsql/security/02_roles_and_users.sql` | Create roles/users and apply least privilege |
| 11 | `tests/phase6/03_privilege_tests_viewer.sql` | Test manager/viewer restrictions |
| 12 | `tests/phase6/04_privilege_tests_clerk.sql` | Test clerk restrictions and date-dependent package call |
| 13 | `queries/08_audit_log_queries.sql` | Review retained audit evidence |
| 14 | `trace/01_trace_tx1_front_desk.sql` and `trace/02_trace_tx2_month_end.sql` | Capture two SQL Trace files |
| 15 | `trace/README.md` | Run TKPROF and record actual performance figures |

`02_roles_and_users.sql` may prompt for the clerk and viewer password substitution values before execution. Existing account passwords are not changed by this script. Do not put real passwords in source files or commit them to GitHub.

Run `innovation/sql/01_app_views_and_grants.sql` only when preparing the separate Phase VII app.

### Phase VI test-date note

The test clock affects only the current `FIDELINE_ADMIN` session. For a manual Phase V test after Phase VI has been installed, the owner may use:


Always clear the test date after testing. The clerk account cannot execute the rule-clock package. Do not use the simulated date as a way to change real business records; test scripts should roll back their test data.

## 6. Phase VI report and evidence

The Phase VI report must answer all eight assignment questions and include actual test results. Do not fill performance figures or mark tests PASS until they have been observed in SQL Developer.

- Test register: [`tests/phase6/test_results.md`](tests/phase6/test_results.md)
- SQL Trace instructions: [`trace/README.md`](trace/README.md)
- Audit queries: [`queries/08_audit_log_queries.sql`](queries/08_audit_log_queries.sql)
- Report draft: [`docs/phase6_report.docx`](docs/phase6_report.docx)
- Screenshots folder: `screenshots/phase6/`

Save screenshots of the actual connection/PDB, object verification, rule tests, audit rows, injection tests, privilege tests and TKPROF summaries.

## 7. GitHub repository structure

```text
fideline_29284_toolRent/
├── README.md
├── CHANGES.md
├── data/
│   ├── raw/
│   └── dataset_card.md
├── database/
│   ├── setup/       # Phase III setup; fresh-install reference only
│   ├── ddl/         # Phase IV DDL; do not rerun on populated DB
│   ├── dml/         # Phase IV staging/clean/load scripts
│   ├── patches/
│   └── tests/
├── plsql/
│   ├── procedures/
│   ├── functions/
│   ├── packages/
│   ├── cursors/
│   ├── analytics/
│   ├── triggers/
│   ├── security/
│   └── verification/
├── tests/
│   ├── phase5/
│   └── phase6/
├── queries/
├── trace/
├── docs/
│   ├── business_process/
│   ├── design/
│   ├── research/
│   ├── pipeline/
│   ├── presentation/
│   └── phase6_report.docx
├── innovation/
└── screenshots/
```
