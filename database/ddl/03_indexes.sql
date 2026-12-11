-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana
-- Student ID: 26283
-- Group: D
-- Course: INSY 8311 - Advanced Oracle PL/SQL
-- Phase IV: Index Implementation
-- Script: 03_indexes.sql
-- ============================================================

-- Indexes on all foreign-key columns
CREATE INDEX idx_corridor_send_country
ON corridor(sending_country_code)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_corridor_recv_country
ON corridor(receiving_country_code)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_provider_type
ON provider(provider_type_id)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_service_period
ON service_observation(period_id)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_service_provider
ON service_observation(provider_id)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_service_corridor
ON service_observation(corridor_id)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_price_observation
ON price_tier(observation_id)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_note_observation
ON observation_note(observation_id)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_opi_observation
ON observation_payment_instrument(observation_id)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_opi_pay_instrument
ON observation_payment_instrument(payment_instrument_id)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_op_product_observation
ON observation_product(observation_id)
TABLESPACE digital_remittance_idx;

CREATE INDEX idx_op_product_product
ON observation_product(product_id)
TABLESPACE digital_remittance_idx;

-- Composite index for period-based observation reporting
CREATE INDEX idx_obs_period_date
ON service_observation(period_id, observation_date)
TABLESPACE digital_remittance_idx;

-- Function-based unique index for case-insensitive period labels
CREATE UNIQUE INDEX idx_period_label_upper
ON period(UPPER(period_label))
TABLESPACE digital_remittance_idx;
