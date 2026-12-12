-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase V
-- Business question: Which providers have the highest average cost in each corridor?

SELECT c.corridor_id,
       sc.country_name AS sending_country,
       rc.country_name AS receiving_country,
       p.provider_name,
       ROUND(AVG(pt.total_cost_percentage), 4) AS average_cost,
       RANK() OVER (
           PARTITION BY c.corridor_id
           ORDER BY AVG(pt.total_cost_percentage) DESC
       ) AS cost_rank
FROM corridor c
JOIN country sc ON sc.country_code = c.sending_country_code
JOIN country rc ON rc.country_code = c.receiving_country_code
JOIN service_observation so ON so.corridor_id = c.corridor_id
JOIN provider p ON p.provider_id = so.provider_id
JOIN price_tier pt ON pt.observation_id = so.observation_id
WHERE pt.total_cost_percentage IS NOT NULL
GROUP BY c.corridor_id, sc.country_name, rc.country_name, p.provider_name
ORDER BY c.corridor_id, cost_rank;
