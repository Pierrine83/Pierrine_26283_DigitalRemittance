-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana
-- Student ID: 26283
-- Group: D
-- Course: INSY 8311 - Advanced Oracle PL/SQL
-- Phase IV: Database Views
-- Script: 04_views.sql
-- ============================================================

CREATE OR REPLACE VIEW vw_observation_details AS
SELECT
    so.observation_id,
    so.source_record_id,
    pe.period_label,
    p.provider_name,
    pt.provider_type_name,
    cs.country_name AS sending_country,
    cr.country_name AS receiving_country,
    so.access_point,
    so.speed_actual,
    so.receiving_network_coverage,
    so.pickup_method,
    so.observation_date,
    so.interbank_exchange_rate,
    so.transparent
FROM service_observation so
JOIN period pe
    ON pe.period_id = so.period_id
JOIN provider p
    ON p.provider_id = so.provider_id
JOIN provider_type pt
    ON pt.provider_type_id = p.provider_type_id
JOIN corridor co
    ON co.corridor_id = so.corridor_id
JOIN country cs
    ON cs.country_code = co.sending_country_code
JOIN country cr
    ON cr.country_code = co.receiving_country_code;

CREATE OR REPLACE VIEW vw_price_summary AS
SELECT
    pe.period_label,
    p.provider_name,
    cs.country_name AS sending_country,
    cr.country_name AS receiving_country,
    pt.tier_number,
    COUNT(*) AS price_observation_count,
    ROUND(AVG(pt.total_cost_percentage), 4) AS average_total_cost_percentage,
    ROUND(AVG(pt.local_currency_fee), 4) AS average_local_currency_fee
FROM price_tier pt
JOIN service_observation so
    ON so.observation_id = pt.observation_id
JOIN period pe
    ON pe.period_id = so.period_id
JOIN provider p
    ON p.provider_id = so.provider_id
JOIN corridor co
    ON co.corridor_id = so.corridor_id
JOIN country cs
    ON cs.country_code = co.sending_country_code
JOIN country cr
    ON cr.country_code = co.receiving_country_code
GROUP BY
    pe.period_label,
    p.provider_name,
    cs.country_name,
    cr.country_name,
    pt.tier_number;

CREATE OR REPLACE VIEW vw_provider_directory AS
SELECT
    p.provider_id,
    p.provider_name,
    pt.provider_type_name
FROM provider p
JOIN provider_type pt
    ON pt.provider_type_id = p.provider_type_id
WITH READ ONLY;
