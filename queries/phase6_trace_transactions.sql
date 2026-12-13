-- Project: Digital Remittance System
-- Phase VI: SQL Trace Workloads

-- Transaction 1: Provider observation count
SELECT p.provider_name,
       COUNT(*) AS observation_count
FROM provider p
JOIN service_observation so
    ON so.provider_id = p.provider_id
GROUP BY p.provider_name
ORDER BY observation_count DESC
FETCH FIRST 20 ROWS ONLY;

-- Transaction 2: Average remittance cost by provider
SELECT p.provider_name,
       ROUND(AVG(pt.total_cost_percentage), 4) AS average_cost,
       COUNT(*) AS tier_count
FROM provider p
JOIN service_observation so
    ON so.provider_id = p.provider_id
JOIN price_tier pt
    ON pt.observation_id = so.observation_id
GROUP BY p.provider_name
ORDER BY average_cost DESC
FETCH FIRST 20 ROWS ONLY;
