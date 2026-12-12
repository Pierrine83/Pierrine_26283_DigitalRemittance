-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase V
-- Business question: How does average remittance cost develop over time?

WITH period_cost AS (
    SELECT pe.period_id,
           pe.period_label,
           AVG(pt.total_cost_percentage) AS average_cost
    FROM period pe
    JOIN service_observation so ON so.period_id = pe.period_id
    JOIN price_tier pt ON pt.observation_id = so.observation_id
    WHERE pt.total_cost_percentage IS NOT NULL
    GROUP BY pe.period_id, pe.period_label
)
SELECT period_label,
       ROUND(average_cost, 4) AS period_average_cost,
       ROUND(
           AVG(average_cost) OVER (
               ORDER BY period_id
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
           ), 4
       ) AS running_average_cost
FROM period_cost
ORDER BY period_id;
