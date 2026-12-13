# Digital Remittance System – Data Pipeline Explanation

The data pipeline shows how the World Bank Remittance Prices Worldwide dataset is transformed into a structured Oracle database, secured through PL/SQL controls and presented through a live analytics dashboard.

## Stage 1: Data Source

- Source: World Bank Remittance Prices Worldwide (RPW).
- Dataset: 2011–2025 Q3 Excel dataset.
- Licence: Creative Commons Attribution 4.0 International (CC BY 4.0).
- Original file: `data/raw/rpw_dataset_2011_2025_q3.xlsx`.
- Dataset source: https://datacatalog.worldbank.org/search/dataset/0037898/remittance-prices-worldwide

## Stage 2: Data Quality and Database Design

- Reviewed the dataset structure, completeness, consistency and data quality.
- Documented source characteristics and limitations in the dataset card.
- Designed the relational structure through normalization from UNF to 3NF.
- Prepared the Entity Relationship Diagram and data dictionary.
- Identified the main entities, relationships, constraints and keys.

Deliverables:
- `data/dataset_card.md`
- `docs/design/normalization.md`
- `docs/design/erd.png`
- `docs/design/data_dictionary.md`

## Stage 3: Oracle Database Setup

- Created and configured the Oracle Database environment.
- Project PDB: `GROUPD_26283_PIERRINE_DR_DB`.
- Main schema: `PIERRINE_ADMIN`.
- Configured the required database users and tablespaces.
- Prepared the database setup scripts.

## Stage 4: Data Cleaning and Loading

- Staged the source dataset.
- Cleaned and transformed source records.
- Loaded the data into the normalized relational tables.
- Applied integrity constraints and validated relationships.
- Final validation recorded 253,960 service observations, 507,920 price-tier records and zero orphan records.

## Stage 5: Business Logic and PL/SQL

Implemented reusable database operations through:

- Stored procedures for provider management, observation access and observation notes.
- Functions for corridor validation and cost calculations.
- `PKG_PROVIDER_ANALYTICS` for provider analytics.
- Analytical queries for provider cost ranking, previous-observation comparison and running averages.
- Cursor and bulk-processing techniques, with testing of the implemented operations.

## Stage 6: Database Rules, Security and Auditing

- Implemented triggers to enforce restricted-day DML rules.
- Recorded relevant database activity and denied operations in the audit log.
- Configured `PHASE6_READONLY` with SELECT access to approved analytical views.
- Tested denied INSERT, UPDATE and DELETE operations and reviewed audit evidence.
- Inspected application/database code for unsafe dynamic SQL patterns.
- Used SQL Trace and TKPROF to examine query performance.

## Stage 7: Innovation

- Developed the analytics application using Python and Streamlit.
- Connected the application to Oracle using `python-oracledb`.
- Used the restricted `PHASE6_READONLY` account.
- Retrieved data from approved schema-qualified analytical views.
- Provided remittance pricing summaries, provider comparisons, rankings and observation details.
- Kept database business rules and access controls within Oracle.

The application demonstrates live database analytics; it does not implement actual money transfers or wallet operations.

## Stage 8: Final Results and Outputs

The project produces:

- A normalized Oracle relational database.
- Validated remittance pricing records.
- PL/SQL procedures, functions and package-based analytics.
- Database triggers, access controls and audit evidence.
- SQL Trace and TKPROF performance analysis.
- A live Streamlit dashboard for exploring remittance pricing information.
- Project documentation, diagrams, test evidence and presentation materials.

The pipeline demonstrates the complete movement from the selected source dataset to validated, secured and accessible analytical results.
