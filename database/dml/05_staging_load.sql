-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- INSY 8311 - Phase IV, Task 7: Staging Load
-- ============================================================

-- The source workbook was exported to:
-- data/processed/rpw_staging.csv
--
-- CSV structure:
-- SOURCE_SHEET, SOURCE_EXCEL_ROW, RAW_COL_01 ... RAW_COL_47
--
-- Import method: Oracle SQL Developer Import Data Wizard.
-- Destination: STG_RPW_RAW
-- All source columns were imported as VARCHAR2.
-- The original workbook was preserved unchanged.
--
-- Import verification:

SELECT COUNT(*) AS total_staging_records
FROM stg_rpw_raw;

SELECT source_sheet || ' | ' || COUNT(*) AS records_by_source
FROM stg_rpw_raw
GROUP BY source_sheet
ORDER BY source_sheet;

SELECT COUNT(*) AS records_with_source_ids
FROM stg_rpw_raw
WHERE raw_col_01 IS NOT NULL;

