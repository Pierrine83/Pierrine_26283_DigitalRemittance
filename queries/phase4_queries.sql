-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- INSY 8311 - Phase IV: Required SQL Queries
-- ============================================================

-- 1. JOIN: Observation, provider, period and corridor
SELECT *
FROM vw_observation_details
FETCH FIRST 20 ROWS ONLY;

-- 2. GROUP BY: Number of observations by period
SELECT p.period_label, COUNT(*) AS observation_count
FROM service_observation o
JOIN period p ON p.period_id = o.period_id
GROUP BY p.period_label
ORDER BY p.period_label;

-- 3. SUBQUERY: Providers with more observations than the average
SELECT p.provider_name, COUNT(*) AS observation_count
FROM provider p
JOIN service_observation o
  ON o.provider_id = p.provider_id
GROUP BY p.provider_id, p.provider_name
HAVING COUNT(*) > (
    SELECT AVG(provider_count)
    FROM (
        SELECT COUNT(*) AS provider_count
        FROM service_observation
        GROUP BY provider_id
    )
);

-- 4. VIEW: Price summary
SELECT *
FROM vw_price_summary
FETCH FIRST 20 ROWS ONLY;

-- 5. VIEW: Protected provider directory
SELECT *
FROM vw_provider_directory
FETCH FIRST 20 ROWS ONLY;
