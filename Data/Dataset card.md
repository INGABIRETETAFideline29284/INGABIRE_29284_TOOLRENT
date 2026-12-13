ToolRent: Equipment tool rental \& travel gear

Dataset card

1\. Dataset identity

\- Project: ToolRent: Equipment tool rental \& travel gear

\- Dataset title on source: Outdoor gear rental orders, inventory, maintenance logs and support tickets dataset

\- Source page: https://databasesample.com/datasets/travel-gear-and-equipment-rental-platform

\- Direct CSV collection path: https://database-sample-website.s3.eu-north-1.amazonaws.com/datasets/travel-gear-and-equipment-rental-platform/v4/csv/

\- Publisher version: 4

\- Publisher's publication date: 2026-09-06

\- Date collected for this project: 2026-12-11

\- Licence: CC0 1.0 Public Domain (as stated on the source page)

\- Format: Five comma-separated value (CSV) files, one table per file

\- Encoding / delimiter: CSV; comma-delimited. Files were read successfully as UTF-8-compatible text.

\- Total records: 1,308 across all five CSV files

\- Total uncompressed file size: 78,333 bytes (76.5 KiB)

\- Record definition: Each row represents one entity record: a customer, inventory item, rental order, maintenance log, or customer support ticket, depending on the file.

2\. Original files stored in data/raw/

The five source CSVs were extracted from the uploaded ZIP without editing their contents.

File	Rows	Columns	File size (bytes)

customers.csv	200	5	13,171

inventory.csv	100	5	5,113

orders.csv	470	7	27,859

maintenance\_logs.csv	153	6	15,008

support\_tickets.csv	385	6	17,182

Total	1,308	—	78,333





Record-threshold note: The dataset contains 1,308 records in aggregate, exceeding the 500-record requirement when the five related CSV tables are counted together. No individual CSV has 500 rows; the largest is orders.csv with 470 rows. If the instructor interprets the threshold as 500 rows in a single file, confirm that interpretation before submission.

3\. What one record represents

\- customers.csv: one customer profile.

\- inventory.csv: one inventory/equipment catalogue record.

\- orders.csv: one rental order placed by one customer for one inventory item.

\- maintenance\_logs.csv: one maintenance event associated with one inventory item.

\- support\_tickets.csv: one customer support ticket.

4\. Dataset contents and source description

The publisher describes this as a synthetic outdoor-adventure equipment rental dataset. It covers customers, rental orders, inventory, maintenance history and support interactions. Inventory categories are Camping, Climbing and Water Sports. The source states that all values are generated and are not sampled from real transactions.



The publisher states that the dataset is released under CC0 1.0 Public Domain. Retain this dataset card and the source URL with the raw data.

5\. Personal-data and anonymisation assessment

The publisher explicitly describes the dataset as synthetic. In the downloaded file:

\- All 200 non-null email addresses use example.org, example.net or example.com domains.

\- All 183 non-null phone numbers match the fictional +1-XXX-555-XXXX pattern.

\- There are 17 missing phone values.

\- The source describes the names, emails and telephone numbers as fictional.

Assessment: The source data is synthetic and uses example email domains and fictional phone-number patterns. It does not appear to contain real personal contact information. No names, emails or phone numbers were edited during extraction. The original CSV files remain unchanged.

6\. Data-quality assessment (measured on the original files)

No cleaning or correction was applied. The following counts are observations from the original CSVs.

6.1 Missing values

File	Column	Missing values

customers.csv	phone	17

customers.csv	join\_date	13

inventory.csv	—	0

orders.csv	return\_date	40

maintenance\_logs.csv	notes	10

support\_tickets.csv	—	0

Total missing cells		80





All other columns have zero missing values in the downloaded files. Some fields are defined as nullable by the source even though no null values occur in this particular extract.

6.2 Duplicate checks

\- Exact duplicate rows: 0 across all five files.

\- Duplicate primary-key id values: 0 in all five files.

\- Customer email: 2 repeated-value groups, involving 4 rows (2 excess occurrences).

\- Customer full name: 2 repeated-value groups, involving 4 rows (2 excess occurrences).

\- Customer phone: 5 repeated-value groups, involving 27 rows (21 excess occurrences).

\- Inventory product name: 8 repeated-value groups, involving 16 rows (8 excess occurrences).

Repeated names, phone numbers and product names are not automatically duplicate records; customer and inventory primary keys remain distinct. Email repetition should be reviewed before treating email as a candidate unique key.

6.3 Referential-integrity checks

Foreign-key relationship	Orphan references

orders.customer\_id → customers.id	0

orders.equipment\_id → inventory.id	0

maintenance\_logs.equipment\_id → inventory.id	0

support\_tickets.customer\_id → customers.id	0





All four tested foreign-key columns contain 0 orphan references in this extract.

6.4 Date and business-rule checks

\- Invalid non-null date/timestamp strings detected during parsing: 0.

\- Rental orders with return\_date earlier than order\_date: 0.

\- Orders dated before the linked customer's join\_date: 271. This should be reviewed because the meaning of join\_date may conflict with earlier order dates.

\- Returned orders where rounded elapsed time between order\_date and return\_date differs from rental\_duration\_days: 411 of 430. Confirm whether rental\_duration\_days is planned duration, billed duration or actual elapsed duration before changing anything.

\- Maintenance records where next\_due\_date is earlier than the date portion of maintenance\_date: 3.

\- Inventory category values: Camping = 61; Climbing = 23; Water Sports = 16.

\- Support ticket statuses: Resolved = 162; Open = 143; In Progress = 80.

\- Support priority values: Low = 191; Medium = 121; High = 73.

6.5 Type and domain observations

\- Date and timestamp columns are stored as text in CSV and need conversion to DATE/TIMESTAMP during Phase IV loading.

\- total\_amount and maintenance\_cost are decimal numeric values in the CSV parser; define appropriate numeric precision and scale in Phase IV.

\- availability, rental\_duration\_days and resolution\_time\_hours are integer-valued.

\- category, status and priority\_level use a small controlled set of text values in this extract.

\- product\_name has 92 distinct values among 100 inventory rows. Examples include “Heavy Duty Monitor”, “Premium Planter” and “Premium Speaker”. These names are not obviously outdoor rental gear, so the catalogue's fit with the outdoor-equipment description should be discussed rather than silently changed.

7\. Cleaning checklist for Phase IV (do not clean in Phase II)

1\. Preserve the original files; load into staging tables first.

2\. Convert date strings (join\_date, next\_due\_date) to DATE.

3\. Convert timestamp strings (last\_maintenance, order\_date, return\_date, maintenance\_date, ticket\_date) to TIMESTAMP.

4\. Preserve nullable values for phone, join\_date, return\_date and notes.

5\. Review repeated customer emails before deciding whether email should have a UNIQUE constraint.

6\. Review the 271 orders that precede the linked customer's join date.

7\. Clarify the business meaning of rental\_duration\_days before reconciling it with timestamps.

8\. Review the three maintenance records whose due date precedes their maintenance date.

9\. Review whether inventory product labels accurately represent the intended equipment/travel-gear scope.

10\. Validate foreign keys and primary keys again after loading.

8\. File integrity

SHA-256 hashes of the extracted files:

\- customers.csv: 6c0f7d0f5abdbc35589fd3bf40a4428fd0b63f834197bb6226e2005885d25aed

\- inventory.csv: 2cea416425b2de7601534ccbd92ad9aa8fe41e053e4cb54b394dab21ffdf9fc4

\- maintenance\_logs.csv: aff8a2e79d12603f33bf7f37721f2a7b9d17a61d91ac040a1d68b1c1a83bfdce

\- orders.csv: 171377c4c7ba846f647be5fa164224120bb40034db551c5e979b3e5caa1dfad5

\- support\_tickets.csv: 6ec9700da4e3d060fc8435aaeb1094e23ac33c70fe2ff6cf64a73445994da1e4

These hashes can be compared with the publisher's manifest to confirm that the extracted CSV files match the published version.

9\. Limitations

This is a synthetic teaching dataset. Its distributions and business relationships are generated for practice and should not be presented as evidence of real rental-market behaviour. Quality findings above are based on the supplied Version 4 CSV files, not on assumptions about real customers or operations.

