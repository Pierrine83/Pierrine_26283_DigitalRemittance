-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana
-- Student ID: 26283
-- Group: D
-- Course: INSY 8311 - Advanced Oracle PL/SQL
-- Phase IV: Constraints
-- Script: 02_constraints.sql
-- ============================================================

-- COUNTRY
ALTER TABLE country ADD CONSTRAINT pk_country
    PRIMARY KEY (country_code);

ALTER TABLE country ADD CONSTRAINT ck_country_code
    CHECK (REGEXP_LIKE(country_code, '^[A-Z]{3}$'));

-- PERIOD
ALTER TABLE period ADD CONSTRAINT pk_period
    PRIMARY KEY (period_id);

ALTER TABLE period ADD CONSTRAINT uq_period_period_label
    UNIQUE (period_label);

-- PROVIDER_TYPE
ALTER TABLE provider_type ADD CONSTRAINT pk_provider_type
    PRIMARY KEY (provider_type_id);

ALTER TABLE provider_type ADD CONSTRAINT uq_provider_type_name
    UNIQUE (provider_type_name);

-- PAYMENT_INSTRUMENT
ALTER TABLE payment_instrument ADD CONSTRAINT pk_payment_instrument
    PRIMARY KEY (payment_instrument_id);

ALTER TABLE payment_instrument ADD CONSTRAINT uq_payment_instrument_name
    UNIQUE (instrument_name);

-- PRODUCT
ALTER TABLE product ADD CONSTRAINT pk_product
    PRIMARY KEY (product_id);

ALTER TABLE product ADD CONSTRAINT uq_product_name
    UNIQUE (product_name);

-- CORRIDOR
ALTER TABLE corridor ADD CONSTRAINT pk_corridor
    PRIMARY KEY (corridor_id);

ALTER TABLE corridor ADD CONSTRAINT uq_corridor_country_pair
    UNIQUE (sending_country_code, receiving_country_code);

ALTER TABLE corridor ADD CONSTRAINT ck_corridor_different_countries
    CHECK (sending_country_code <> receiving_country_code);

ALTER TABLE corridor ADD CONSTRAINT fk_corridor_sending_country
    FOREIGN KEY (sending_country_code)
    REFERENCES country(country_code);

ALTER TABLE corridor ADD CONSTRAINT fk_corridor_receiving_country
    FOREIGN KEY (receiving_country_code)
    REFERENCES country(country_code);

-- PROVIDER
ALTER TABLE provider ADD CONSTRAINT pk_provider
    PRIMARY KEY (provider_id);

ALTER TABLE provider ADD CONSTRAINT fk_provider_provider_type
    FOREIGN KEY (provider_type_id)
    REFERENCES provider_type(provider_type_id);

-- SERVICE_OBSERVATION
ALTER TABLE service_observation ADD CONSTRAINT pk_service_observation
    PRIMARY KEY (observation_id);

ALTER TABLE service_observation ADD CONSTRAINT fk_service_obs_period
    FOREIGN KEY (period_id)
    REFERENCES period(period_id);

ALTER TABLE service_observation ADD CONSTRAINT fk_service_obs_provider
    FOREIGN KEY (provider_id)
    REFERENCES provider(provider_id);

ALTER TABLE service_observation ADD CONSTRAINT fk_service_obs_corridor
    FOREIGN KEY (corridor_id)
    REFERENCES corridor(corridor_id);

ALTER TABLE service_observation ADD CONSTRAINT ck_service_obs_transparent
    CHECK (transparent IN ('YES', 'NO') OR transparent IS NULL);

-- PRICE_TIER
ALTER TABLE price_tier ADD CONSTRAINT pk_price_tier
    PRIMARY KEY (price_tier_id);

ALTER TABLE price_tier ADD CONSTRAINT uq_price_tier_observation_tier
    UNIQUE (observation_id, tier_number);

ALTER TABLE price_tier ADD CONSTRAINT ck_price_tier_number
    CHECK (tier_number IN (1, 2));

ALTER TABLE price_tier ADD CONSTRAINT fk_price_tier_observation
    FOREIGN KEY (observation_id)
    REFERENCES service_observation(observation_id)
    ON DELETE CASCADE;

-- OBSERVATION_NOTE
ALTER TABLE observation_note ADD CONSTRAINT pk_observation_note
    PRIMARY KEY (note_id);

ALTER TABLE observation_note ADD CONSTRAINT ck_observation_note_type
    CHECK (note_type IN ('NOTE1', 'NOTE2'));

ALTER TABLE observation_note ADD CONSTRAINT fk_observation_note_observation
    FOREIGN KEY (observation_id)
    REFERENCES service_observation(observation_id)
    ON DELETE CASCADE;

-- OBSERVATION_PAYMENT_INSTRUMENT
ALTER TABLE observation_payment_instrument
    ADD CONSTRAINT pk_observation_payment_instrument
    PRIMARY KEY (observation_id, payment_instrument_id);

ALTER TABLE observation_payment_instrument
    ADD CONSTRAINT fk_opi_observation
    FOREIGN KEY (observation_id)
    REFERENCES service_observation(observation_id)
    ON DELETE CASCADE;

ALTER TABLE observation_payment_instrument
    ADD CONSTRAINT fk_opi_payment_instrument
    FOREIGN KEY (payment_instrument_id)
    REFERENCES payment_instrument(payment_instrument_id)
    ON DELETE CASCADE;

-- OBSERVATION_PRODUCT
ALTER TABLE observation_product ADD CONSTRAINT pk_observation_product
    PRIMARY KEY (observation_id, product_id);

ALTER TABLE observation_product ADD CONSTRAINT fk_op_product_observation
    FOREIGN KEY (observation_id)
    REFERENCES service_observation(observation_id)
    ON DELETE CASCADE;

ALTER TABLE observation_product ADD CONSTRAINT fk_op_product_product
    FOREIGN KEY (product_id)
    REFERENCES product(product_id)
    ON DELETE CASCADE;
