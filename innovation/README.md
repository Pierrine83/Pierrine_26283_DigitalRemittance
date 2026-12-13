# Phase VII – Innovation: Live Remittance Analytics Dashboard

## 1. Overview

The Digital Remittance System includes an interactive remittance analytics dashboard connected directly to the Oracle Database. It allows users to explore remittance pricing information, compare service providers and examine pricing patterns.

The dashboard is a live analytical application, not a static mockup.

The prototype analyzes remittance pricing data. It does not execute actual money transfers or operate a production digital wallet.

## 2. Technologies Used

- Python
- Streamlit
- python-oracledb
- Oracle Database XE 21c

## 3. Database Connection

The application connects to the project PDB:

`GROUPD_26283_PIERRINE_DR_DB`

It uses the restricted database account:

`PHASE6_READONLY`

Connection settings are supplied through environment variables:

- `ORACLE_USER`
- `ORACLE_PASSWORD`
- `ORACLE_DSN`

Credentials must be configured locally and must not be committed to GitHub.

## 4. Data Access

The dashboard reads data from these schema-qualified Oracle views:

- `PIERRINE_ADMIN.VW_PRICE_SUMMARY`
- `PIERRINE_ADMIN.VW_OBSERVATION_DETAILS`
- `PIERRINE_ADMIN.VW_PROVIDER_DIRECTORY`

These views provide remittance pricing summaries, observation details and provider information.

The read-only account has SELECT access to approved views. Database business rules, triggers and access restrictions remain enforced in Oracle.

## 5. Dashboard Features

- Remittance pricing overview.
- Provider cost comparisons.
- Provider cost rankings.
- Observation-level details.
- Interactive data visualizations.

The dashboard retrieves data directly from Oracle rather than using static sample data.

## 6. Installation and Execution

From the project root, activate the virtual environment and install the required packages:

```bash
source .venv/bin/activate
pip install -r innovation/requirements.txt
```

Configure the Oracle environment variables locally, then start the dashboard:

```bash
streamlit run innovation/app.py
```

## 7. Screenshots

Dashboard evidence is stored in the project's `screenshots/` directory:

- `35_phase7_dashboard_overview.png`
- `36_phase7_provider_cost_comparison.png`
- `37_phase7_provider_cost_ranking.png`

## 8. Security

- The application uses a restricted read-only database account.
- Credentials are not stored in source code.
- Data is retrieved from approved Oracle views.
- Database business rules and trigger enforcement remain in Oracle.
- The dashboard does not directly modify protected database records.

## 9. Project Scope

This innovation demonstrates live Oracle database connectivity and interactive remittance analytics. Actual money transfers and digital wallet operations are outside the implemented prototype.
