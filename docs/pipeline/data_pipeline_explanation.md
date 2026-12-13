# Digital Remittance System – Data Pipeline Explanation

The data pipeline illustrates the complete flow of the Digital Remittance System project, from the original dataset to the final analytics dashboard.

1. **Data Source:** The project begins with the World Bank Remittance Prices Worldwide dataset.

2. **Data Understanding:** The dataset is examined and assessed for quality, completeness and consistency.

3. **Database Design:** The data is structured using normalization, an Entity Relationship Diagram and a data dictionary.

4. **Oracle Database Setup:** The Oracle PDB, schema, users and tablespaces are configured.

5. **Data Processing:** Data is staged, cleaned and loaded into the normalized relational tables.

6. **PL/SQL Implementation:** Procedures, functions and packages implement database operations and analytical logic.

7. **Security and Auditing:** Triggers and access controls enforce database restrictions and record relevant operations.

8. **Performance Analysis:** SQL Trace and TKPROF are used to examine database query performance.

9. **Innovation:** Python and Streamlit connect to Oracle through python-oracledb using a restricted read-only account.

10. **Final Output:** The dashboard presents remittance pricing indicators, provider comparisons, trends and detailed records.

The pipeline demonstrates how the original dataset is transformed into structured, secured and accessible analytical information.
