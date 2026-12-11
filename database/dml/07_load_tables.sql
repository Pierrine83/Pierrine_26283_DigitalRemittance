-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana
-- Student ID: 26283
-- Group: D
-- Course: INSY 8311 - Advanced Oracle PL/SQL
-- Phase IV - Task 9: Load normalized tables
-- Source: STG_RPW_CLEAN
-- ============================================================

-- 1. COUNTRY
INSERT INTO country (
    country_code, country_name, region,
    income_group, lending_category, g8_g20_status
)
SELECT country_code,
       MAX(country_name),
       MAX(region),
       MAX(income_group),
       MAX(lending_category),
       MAX(g8_g20_status)
FROM (
    SELECT sending_country_code AS country_code,
           sending_country_name AS country_name,
           sending_region AS region,
           sending_income_group AS income_group,
           sending_lending_category AS lending_category,
           sending_g8_g20_status AS g8_g20_status
    FROM stg_rpw_clean
    UNION ALL
    SELECT receiving_country_code,
           receiving_country_name,
           receiving_region,
           receiving_income_group,
           receiving_lending_category,
           receiving_g8_g20_status
    FROM stg_rpw_clean
)
GROUP BY country_code;

-- 2. PERIOD
INSERT INTO period (period_label)
SELECT DISTINCT TRIM(period_label)
FROM stg_rpw_clean
WHERE period_label IS NOT NULL;

-- 3. PROVIDER_TYPE
INSERT INTO provider_type (provider_type_name)
SELECT DISTINCT TRIM(provider_type_name)
FROM stg_rpw_clean
WHERE provider_type_name IS NOT NULL;

-- 4. PROVIDER
INSERT INTO provider (provider_name, provider_type_id)
SELECT DISTINCT
       TRIM(s.provider_name),
       pt.provider_type_id
FROM stg_rpw_clean s
JOIN provider_type pt
  ON pt.provider_type_name = TRIM(s.provider_type_name)
WHERE s.provider_name IS NOT NULL
  AND s.provider_type_name IS NOT NULL;

-- 5. CORRIDOR
INSERT INTO corridor (
    source_corridor_code,
    sending_country_code,
    receiving_country_code
)
SELECT MAX(source_corridor_code),
       sending_country_code,
       receiving_country_code
FROM stg_rpw_clean
GROUP BY sending_country_code, receiving_country_code;

-- 6. PAYMENT_INSTRUMENT
-- Current records only. Split comma-separated values.
INSERT INTO payment_instrument (instrument_name)
SELECT DISTINCT TRIM(x.token)
FROM stg_rpw_clean s
CROSS APPLY (
    SELECT REGEXP_SUBSTR(
               s.product_or_instrument,
               '[^,]+',
               1,
               LEVEL
           ) AS token
    FROM dual
    CONNECT BY LEVEL <=
        REGEXP_COUNT(s.product_or_instrument, ',') + 1
) x
WHERE s.source_sheet = 'CURRENT'
  AND TRIM(x.token) IS NOT NULL;

-- 7. PRODUCT
-- Historical records only. Kept separate from payment instruments.
INSERT INTO product (product_name)
SELECT DISTINCT TRIM(x.token)
FROM stg_rpw_clean s
CROSS APPLY (
    SELECT REGEXP_SUBSTR(
               s.product_or_instrument,
               '[^,]+',
               1,
               LEVEL
           ) AS token
    FROM dual
    CONNECT BY LEVEL <=
        REGEXP_COUNT(s.product_or_instrument, ',') + 1
) x
WHERE s.source_sheet = 'HISTORICAL'
  AND TRIM(x.token) IS NOT NULL;

-- 8. SERVICE_OBSERVATION
-- STAGING_ID is retained as OBSERVATION_ID for reliable child links.
INSERT INTO service_observation (
    observation_id,
    source_record_id,
    period_id,
    provider_id,
    corridor_id,
    access_point,
    speed_actual,
    receiving_network_coverage,
    pickup_location,
    pickup_method,
    observation_date,
    interbank_exchange_rate,
    transparent
)
SELECT s.staging_id,
       TRIM(s.source_record_id),
       p.period_id,
       pr.provider_id,
       c.corridor_id,
       s.access_point,
       s.speed_actual,
       s.receiving_network_coverage,
       s.pickup_location,
       s.pickup_method,
       s.observation_date,
       s.interbank_exchange_rate,
       s.transparent
FROM stg_rpw_clean s
JOIN period p
  ON p.period_label = TRIM(s.period_label)
JOIN provider_type pt
  ON pt.provider_type_name = TRIM(s.provider_type_name)
JOIN provider pr
  ON pr.provider_name = TRIM(s.provider_name)
 AND pr.provider_type_id = pt.provider_type_id
JOIN corridor c
  ON c.sending_country_code = s.sending_country_code
 AND c.receiving_country_code = s.receiving_country_code;

-- 9. PRICE_TIER - Tier 1
INSERT INTO price_tier (
    observation_id, tier_number,
    denomination_amount, local_currency_amount,
    local_currency_code, local_currency_fee,
    provider_exchange_rate, exchange_rate_margin,
    total_cost_percentage
)
SELECT staging_id,
       1,
       tier1_denomination,
       tier1_local_amount,
       tier1_currency_code,
       tier1_local_fee,
       tier1_exchange_rate,
       tier1_exchange_margin,
       tier1_total_cost
FROM stg_rpw_clean
WHERE tier1_local_amount IS NOT NULL
   OR tier1_denomination IS NOT NULL
   OR tier1_currency_code IS NOT NULL
   OR tier1_local_fee IS NOT NULL
   OR tier1_exchange_rate IS NOT NULL
   OR tier1_exchange_margin IS NOT NULL
   OR tier1_total_cost IS NOT NULL;

-- 10. PRICE_TIER - Tier 2
INSERT INTO price_tier (
    observation_id, tier_number,
    denomination_amount, local_currency_amount,
    local_currency_code, local_currency_fee,
    provider_exchange_rate, exchange_rate_margin,
    total_cost_percentage
)
SELECT staging_id,
       2,
       tier2_denomination,
       tier2_local_amount,
       tier2_currency_code,
       tier2_local_fee,
       tier2_exchange_rate,
       tier2_exchange_margin,
       tier2_total_cost
FROM stg_rpw_clean
WHERE tier2_local_amount IS NOT NULL
   OR tier2_denomination IS NOT NULL
   OR tier2_currency_code IS NOT NULL
   OR tier2_local_fee IS NOT NULL
   OR tier2_exchange_rate IS NOT NULL
   OR tier2_exchange_margin IS NOT NULL
   OR tier2_total_cost IS NOT NULL;

-- 11. OBSERVATION_NOTE
-- Historical NOTE1 and current Standard Note are mapped to NOTE1.
INSERT INTO observation_note (
    observation_id, note_type, note_text
)
SELECT staging_id, 'NOTE1', TRIM(note1)
FROM stg_rpw_clean
WHERE note1 IS NOT NULL
UNION ALL
SELECT staging_id, 'NOTE2', TRIM(note2)
FROM stg_rpw_clean
WHERE note2 IS NOT NULL;

-- 12. OBSERVATION_PAYMENT_INSTRUMENT
INSERT INTO observation_payment_instrument (
    observation_id, payment_instrument_id
)
SELECT DISTINCT
       s.staging_id,
       pi.payment_instrument_id
FROM stg_rpw_clean s
CROSS APPLY (
    SELECT TRIM(REGEXP_SUBSTR(
               s.product_or_instrument,
               '[^,]+',
               1,
               LEVEL
           )) AS token
    FROM dual
    CONNECT BY LEVEL <=
        REGEXP_COUNT(s.product_or_instrument, ',') + 1
) x
JOIN payment_instrument pi
  ON pi.instrument_name = x.token
WHERE s.source_sheet = 'CURRENT'
  AND x.token IS NOT NULL;

-- 13. OBSERVATION_PRODUCT
INSERT INTO observation_product (
    observation_id, product_id
)
SELECT DISTINCT
       s.staging_id,
       pr.product_id
FROM stg_rpw_clean s
CROSS APPLY (
    SELECT TRIM(REGEXP_SUBSTR(
               s.product_or_instrument,
               '[^,]+',
               1,
               LEVEL
           )) AS token
    FROM dual
    CONNECT BY LEVEL <=
        REGEXP_COUNT(s.product_or_instrument, ',') + 1
) x
JOIN product pr
  ON pr.product_name = x.token
WHERE s.source_sheet = 'HISTORICAL'
  AND x.token IS NOT NULL;

COMMIT;

-- ============================================================
-- END OF LOAD
-- ============================================================
