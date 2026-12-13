# Digital Remittance System

**Student Name:** Pierrine Nsabimana  
**Student ID:** 26283  
**Group:** D  
**Course:** INSY 8311 – Advanced Oracle PL/SQL

## Project Description

The Digital Remittance System project focuses on organizing and analyzing remittance services using an Oracle relational database.

The project uses the World Bank Remittance Prices Worldwide dataset to manage remittance service observations, providers, corridors and pricing information.

It implements database design, data loading, PL/SQL procedures, functions, packages, triggers, auditing, security controls and performance analysis.

The final innovation is a live Remittance Analytics Dashboard built with Python and Streamlit. It connects directly to the Oracle database and provides interactive visualizations of remittance pricing and service providers.

The dashboard is read-only and does not process real wallet transactions or modify database records.

---

## Phase I – Business Process Modeling

**Selected Business Process:** Digital Money Transfer and Transaction Processing.

This process describes how users initiate, validate, process and complete digital money transfers. It includes transaction validation, risk checks, administrator review of flagged transactions, wallet operations and institutional bill payments.

**Modeling Tool:** diagrams.net (draw.io).

**Deliverables:**
- [Business Process Diagram](docs/business_process/business_process_diagram.pdf)
- [Business Process Explanation](docs/business_process/business_process_explanation.pdf)
- [Business Process Definition](docs/business_process/business_process_definition.md)
- [Editable Diagram](docs/business_process/Digital_Remittance_Business_Process.drawio)

## Phase II – Data Understanding and Database Design

**Selected Data Source:** World Bank – Remittance Prices Worldwide.

Original dataset: `data/raw/rpw_dataset_2011_2025_q3.xlsx`

**Deliverables:**
- [Dataset Card](data/dataset_card.md)
- [Data Quality Report](reports/data_quality_report.json)
- [Normalization Documentation](docs/design/normalization.md)
- [Data Dictionary](docs/design/data_dictionary.md)
- [Entity Relationship Diagram](docs/design/erd.png)
- [ERD Source](docs/design/erd.dot)

The database design follows normalization principles up to Third Normal Form (3NF).

## Phase III – Database Environment Setup

The project uses Oracle Database XE 21c.

**Project PDB:** `GROUPD_26283_PIERRINE_DR_DB`

**Implementation scripts:**
- [PDB Creation](database/setup/01_create_pdb.sql)
- [User Creation](database/setup/02_create_user.sql)
- [Tablespace Configuration](database/setup/03_tablespaces.sql)
- [Archive Log Configuration](database/setup/04_archive_log.sql)
- [Environment Verification](database/setup/05_verify.sql)

Screenshots of the database configuration are available in `screenshots/`.

## Phase IV – Database Implementation, Data Loading and Validation

**Database scripts:**
- [Staging Table](database/ddl/00_create_staging.sql)
- [Table Creation](database/ddl/01_create_tables.sql)
- [Constraints](database/ddl/02_constraints.sql)
- [Indexes](database/ddl/03_indexes.sql)
- [Views](database/ddl/04_views.sql)

**Data processing:**
- [Staging Load](database/dml/05_staging_load.sql)
- [Data Cleaning](database/dml/06_clean.sql)
- [Normalized Data Loading](database/dml/07_load_tables.sql)
- [Dataset Analysis](analyze_dataset.py)

**Testing:**
- [Constraint Tests](database/tests/08_constraint_tests.sql)
- [Cascade Tests](database/tests/09_cascade_tests.sql)
- [Validation Tests](database/tests/10_validation.sql)
- [Phase IV Queries](queries/phase4_queries.sql)

Final validation confirmed:
- 253,960 observations.
- 507,920 price tiers.
- Enabled and validated constraints.
- Zero orphan records.

## Phase V – Advanced PL/SQL Programming

This phase implements database business logic using procedures, functions, packages and analytical queries.

**Procedures:**
- `PRC_ADD_PROVIDER`
- `PRC_UPDATE_OBSERVATION_ACCESS`
- `PRC_ADD_OBSERVATION_NOTE`

**Functions:**
- `FN_VALIDATE_CORRIDOR`
- `FN_GET_OBSERVATION_COST`
- `FN_GET_PROVIDER_AVG_COST`

**Package:**
- `PKG_PROVIDER_ANALYTICS`

**Analytical queries:**
- Provider Cost Ranking
- Previous Provider Observation
- Running Average Cost

**Testing and evidence:**
- [Positive Tests](tests/01_phase5_tests.sql)
- [Negative Tests](tests/02_phase5_negative_tests.sql)
- [Transaction Rollback Test](tests/03_phase5_transaction_rollback.sql)
- [Test Results](tests/PHASE5_TEST_RESULTS.md)

Implementation files are organized in `plsql/`.

## Phase VI – Security, Auditing and Performance

This phase implements database security and auditing mechanisms, holiday restrictions and performance analysis.

**Implementation:**
- [Audit and Holiday Logic](plsql/triggers/01_phase6_audit_and_holidays.sql)
- [DML Security Triggers](plsql/triggers/02_phase6_dml_triggers.sql)

**Supporting queries:**
- [Audit Log](queries/phase6_audit_log.sql)
- [Holiday Checks](queries/phase6_holiday_checks.sql)
- [Security Grants](queries/phase6_security_grants.sql)
- [Transaction Trace](queries/phase6_trace_transactions.sql)

**Performance evidence:** `trace/`

**Report:** [Phase VI Report](docs/phase6_report.pdf)

Screenshots of denied operations, holiday restrictions and audit records are available in `screenshots/`.

A restricted read-only database account, `PHASE6_READONLY`, is used to provide secure access to approved reporting views.

## Phase VII – Innovation: Live Remittance Analytics Dashboard

The project innovation is a live analytics dashboard developed using Python, Streamlit, Pandas and python-oracledb.

It connects directly to the Oracle PDB and retrieves information from approved database views.

**Dashboard features:**
- Total price observations.
- Average remittance cost.
- Provider and corridor statistics.
- Provider cost comparison.
- Remittance cost by reporting period.
- Cost by sending country.
- Provider cost rankings.
- Remittance price and service observation records.

**Application files:**
- [Dashboard Application](innovation/app.py)
- [Dependencies](innovation/requirements.txt)

**Screenshots:**
- [Dashboard Overview](screenshots/35_phase7_dashboard_overview.png)
- [Provider Cost Comparison](screenshots/36_phase7_provider_cost_comparison.png)
- [Provider Cost Ranking](screenshots/37_phase7_provider_cost_ranking.png)

### Running the Dashboard

Install the required Python packages:

```bash
pip install -r innovation/requirements.txt
```

Configure the Oracle connection using environment variables. Do not publish database passwords.

```bash
export ORACLE_USER="PHASE6_READONLY"
export ORACLE_DSN="YOUR_HOST:1522/groupd_26283_pierrine_dr_db"

read -s -p "Oracle password: " ORACLE_PASSWORD
echo
export ORACLE_PASSWORD
```

Start the application:

```bash
streamlit run innovation/app.py
```

The dashboard retrieves data from:
- `PIERRINE_ADMIN.VW_PRICE_SUMMARY`
- `PIERRINE_ADMIN.VW_OBSERVATION_DETAILS`

The dashboard is read-only and does not modify Oracle database records.

## Data Pipeline

The project pipeline follows these main stages:

1. World Bank dataset acquisition.
2. Data understanding and quality assessment.
3. Database design and normalization.
4. Oracle PDB and schema configuration.
5. Data staging, cleaning and loading.
6. PL/SQL business logic implementation.
7. Security, auditing and performance monitoring.
8. Live analytics dashboard and reporting.

The pipeline diagram and explanation are provided in `docs/pipeline/`.

## Challenges and Future Improvements

Challenges included handling a large dataset, maintaining data integrity during loading, implementing database security and establishing a live connection between Python and Oracle.

Future improvements could include expanding analytical capabilities, improving dashboard filtering and developing additional reporting features.

## References

World Bank. (2025). *Remittance Prices Worldwide*. World Bank.

Oracle. (2026). *Oracle Database Documentation*.

Streamlit. (2026). *Streamlit Documentation*.

Python Software Foundation. (2026). *Python Documentation*.

### Pipeline Diagram

- [Data Pipeline Diagram](docs/pipeline/data_pipeline.png)
- [Editable Pipeline Source](docs/pipeline/data_pipeline.dot)
- [Pipeline Explanation](docs/pipeline/data_pipeline_explanation.md)

The diagram illustrates the flow from the World Bank dataset through data processing, Oracle database implementation, PL/SQL, security and auditing, performance analysis, and the final analytics dashboard.
