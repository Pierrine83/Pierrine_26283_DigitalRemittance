-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana
-- Student ID: 26283
-- Group: D
-- Course: INSY 8311 - Advanced Oracle PL/SQL
-- Phase IV: Data Cleaning
-- Script: 06_clean.sql
--
-- Purpose:
-- Standardize the World Bank Remittance Prices Worldwide
-- staging records and convert dates and numeric values.
--
-- Original STG_RPW_RAW data is not modified.
-- ============================================================

ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

CREATE TABLE stg_rpw_clean AS
SELECT
    staging_id,
    source_sheet,
    source_excel_row,

    TRIM(raw_col_01) AS source_record_id,
    TRIM(raw_col_02) AS period_label,

    UPPER(TRIM(raw_col_03)) AS sending_country_code,
    TRIM(raw_col_04) AS sending_country_name,
    TRIM(raw_col_05) AS sending_region,
    TRIM(raw_col_06) AS sending_income_group,
    TRIM(raw_col_07) AS sending_lending_category,
    TRIM(raw_col_08) AS sending_g8_g20_status,

    UPPER(TRIM(raw_col_09)) AS receiving_country_code,
    TRIM(raw_col_10) AS receiving_country_name,
    TRIM(raw_col_11) AS receiving_region,
    TRIM(raw_col_12) AS receiving_income_group,
    TRIM(raw_col_13) AS receiving_lending_category,
    TRIM(raw_col_14) AS receiving_g8_g20_status,

    TRIM(raw_col_15) AS provider_name,
    TRIM(raw_col_16) AS provider_type_name,
    TRIM(raw_col_17) AS product_or_instrument,

    TRIM(raw_col_18) AS access_point,
    TRIM(raw_col_19) AS speed_actual,

    TO_NUMBER(NULLIF(TRIM(raw_col_20), '..')) AS tier1_local_amount,
    TO_NUMBER(NULLIF(TRIM(raw_col_21), '..')) AS tier1_denomination,
    TRIM(raw_col_22) AS tier1_currency_code,
    TO_NUMBER(NULLIF(TRIM(raw_col_23), '..')) AS tier1_local_fee,
    TO_NUMBER(NULLIF(TRIM(raw_col_24), '..')) AS tier1_exchange_rate,
    TO_NUMBER(NULLIF(TRIM(raw_col_25), '..')) AS tier1_exchange_margin,
    TO_NUMBER(NULLIF(TRIM(raw_col_26), '..')) AS tier1_total_cost,

    TO_NUMBER(NULLIF(TRIM(raw_col_27), '..')) AS tier2_local_amount,
    TO_NUMBER(NULLIF(TRIM(raw_col_28), '..')) AS tier2_denomination,
    TRIM(raw_col_29) AS tier2_currency_code,
    TO_NUMBER(NULLIF(TRIM(raw_col_30), '..')) AS tier2_local_fee,
    TO_NUMBER(NULLIF(TRIM(raw_col_31), '..')) AS tier2_exchange_rate,
    TO_NUMBER(NULLIF(TRIM(raw_col_32), '..')) AS tier2_exchange_margin,
    TO_NUMBER(NULLIF(TRIM(raw_col_33), '..')) AS tier2_total_cost,

    TO_NUMBER(NULLIF(TRIM(raw_col_34), '..')) AS interbank_exchange_rate,

    CASE
        WHEN UPPER(TRIM(raw_col_35)) IN ('YES', 'Y', 'TRUE', '1')
            THEN 'YES'
        WHEN UPPER(TRIM(raw_col_35)) IN ('NO', 'N', 'FALSE', '0')
            THEN 'NO'
        ELSE NULL
    END AS transparent,

    TRIM(raw_col_36) AS note1,
    TRIM(raw_col_37) AS note2,
    TRIM(raw_col_38) AS receiving_network_coverage,

    CASE
        WHEN source_sheet = 'CURRENT' THEN TRIM(raw_col_39)
        ELSE NULL
    END AS pickup_location,

    CASE
        WHEN source_sheet = 'CURRENT' THEN TRIM(raw_col_40)
        ELSE TRIM(raw_col_39)
    END AS pickup_method,

    CASE
        WHEN source_sheet = 'CURRENT'
             AND REGEXP_LIKE(TRIM(raw_col_41), '^[0-9]{4}-[0-9]{2}-[0-9]{2}')
            THEN TO_DATE(SUBSTR(TRIM(raw_col_41), 1, 10), 'YYYY-MM-DD')
        WHEN source_sheet = 'CURRENT'
            THEN TO_DATE(TRIM(raw_col_41), 'DD/Mon/YYYY',
                         'NLS_DATE_LANGUAGE=English')
        WHEN REGEXP_LIKE(TRIM(raw_col_40), '^[0-9]{4}-[0-9]{2}-[0-9]{2}')
            THEN TO_DATE(SUBSTR(TRIM(raw_col_40), 1, 10), 'YYYY-MM-DD')
        ELSE TO_DATE(TRIM(raw_col_40), 'DD/Mon/YYYY',
                     'NLS_DATE_LANGUAGE=English')
    END AS observation_date,

    CASE
        WHEN source_sheet = 'CURRENT' THEN TRIM(raw_col_42)
        ELSE TRIM(raw_col_41)
    END AS source_corridor_code,

    raw_col_43 AS supplementary_43,
    raw_col_44 AS supplementary_44,
    raw_col_45 AS supplementary_45,
    raw_col_46 AS supplementary_46,
    raw_col_47 AS supplementary_47

FROM stg_rpw_raw;

ALTER TABLE stg_rpw_clean
    ADD CONSTRAINT pk_stg_rpw_clean PRIMARY KEY (staging_id);

ALTER TABLE stg_rpw_clean
    ADD CONSTRAINT ck_stg_rpw_clean_sheet
    CHECK (source_sheet IN ('CURRENT', 'HISTORICAL'));

COMMIT;

-- Cleaning verification
SELECT source_sheet, COUNT(*) AS cleaned_records
FROM stg_rpw_clean
GROUP BY source_sheet
ORDER BY source_sheet;

SELECT
    COUNT(*) AS total_cleaned_records,
    COUNT(observation_date) AS valid_dates,
    COUNT(source_record_id) AS records_with_source_ids
FROM stg_rpw_clean;

