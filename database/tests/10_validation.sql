-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- INSY 8311 - Phase IV, Task 10: Final Validation
-- ============================================================

-- 1. Source and cleaned staging counts
SELECT 'RAW STAGING' AS category, COUNT(*) AS total
FROM stg_rpw_raw
UNION ALL
SELECT 'CLEAN STAGING', COUNT(*)
FROM stg_rpw_clean
UNION ALL
SELECT 'OBSERVATIONS', COUNT(*)
FROM service_observation
UNION ALL
SELECT 'PRICE TIERS', COUNT(*)
FROM price_tier
UNION ALL
SELECT 'COUNTRIES', COUNT(*)
FROM country
UNION ALL
SELECT 'PROVIDERS', COUNT(*)
FROM provider
UNION ALL
SELECT 'CORRIDORS', COUNT(*)
FROM corridor;

-- 2. Source-sheet reconciliation
SELECT r.source_sheet || ' | SOURCE=' || COUNT(*) ||
       ' | LOADED=' ||
       (SELECT COUNT(*)
        FROM service_observation o
        JOIN stg_rpw_clean c
          ON c.staging_id = o.observation_id
        WHERE c.source_sheet = r.source_sheet) AS reconciliation
FROM stg_rpw_raw r
GROUP BY r.source_sheet;

-- 3. Constraint status
SELECT constraint_type || ' | ' || status || ' | ' ||
       validated || ' | COUNT=' || COUNT(*) AS constraint_status
FROM user_constraints
WHERE table_name IN (
    'COUNTRY','PERIOD','PROVIDER_TYPE','PROVIDER',
    'CORRIDOR','SERVICE_OBSERVATION','PRICE_TIER',
    'PAYMENT_INSTRUMENT','OBSERVATION_PAYMENT_INSTRUMENT',
    'OBSERVATION_NOTE','PRODUCT','OBSERVATION_PRODUCT'
)
GROUP BY constraint_type, status, validated
ORDER BY constraint_type;

-- 4. Orphan checks
SELECT 'CORRIDOR_COUNTRY' AS check_name,
       COUNT(*) AS orphan_count
FROM corridor c
WHERE NOT EXISTS (
    SELECT 1 FROM country x
    WHERE x.country_code = c.sending_country_code
)
OR NOT EXISTS (
    SELECT 1 FROM country x
    WHERE x.country_code = c.receiving_country_code
)
UNION ALL
SELECT 'OBSERVATION_PERIOD', COUNT(*)
FROM service_observation o
WHERE NOT EXISTS (
    SELECT 1 FROM period p WHERE p.period_id = o.period_id
)
UNION ALL
SELECT 'OBSERVATION_PROVIDER', COUNT(*)
FROM service_observation o
WHERE NOT EXISTS (
    SELECT 1 FROM provider p WHERE p.provider_id = o.provider_id
)
UNION ALL
SELECT 'OBSERVATION_CORRIDOR', COUNT(*)
FROM service_observation o
WHERE NOT EXISTS (
    SELECT 1 FROM corridor c WHERE c.corridor_id = o.corridor_id
)
UNION ALL
SELECT 'PRICE_TIER_OBSERVATION', COUNT(*)
FROM price_tier t
WHERE NOT EXISTS (
    SELECT 1 FROM service_observation o
    WHERE o.observation_id = t.observation_id
);

-- 5. View verification
SELECT 'VW_OBSERVATION_DETAILS | ' || COUNT(*) AS view_result
FROM vw_observation_details
UNION ALL
SELECT 'VW_PRICE_SUMMARY | ' || COUNT(*)
FROM vw_price_summary
UNION ALL
SELECT 'VW_PROVIDER_DIRECTORY | ' || COUNT(*)
FROM vw_provider_directory;

-- 6. Date and source ID validation
SELECT
    COUNT(*) AS total_observations,
    COUNT(observation_date) AS valid_dates,
    COUNT(source_record_id) AS source_ids
FROM service_observation;

