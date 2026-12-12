-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase V
-- Business question: How does each observation's cost compare with the provider's previous observation?

WITH observation_cost AS (
    SELECT p.provider_name,
           so.observation_id,
           so.observation_date,
           AVG(pt.total_cost_percentage) AS average_cost
    FROM provider p
    JOIN service_observation so ON so.provider_id = p.provider_id
    JOIN price_tier pt ON pt.observation_id = so.observation_id
    WHERE pt.total_cost_percentage IS NOT NULL
    GROUP BY p.provider_name, so.observation_id, so.observation_date
)
SELECT provider_name,
       observation_id,
       observation_date,
       ROUND(average_cost, 4) AS current_cost,
       ROUND(
           LAG(average_cost) OVER (
               PARTITION BY provider_name
               ORDER BY observation_date, observation_id
           ), 4
       ) AS previous_cost,
       ROUND(
           average_cost - LAG(average_cost) OVER (
               PARTITION BY provider_name
               ORDER BY observation_date, observation_id
           ), 4
       ) AS cost_change
FROM observation_cost
ORDER BY provider_name, observation_date, observation_id;
