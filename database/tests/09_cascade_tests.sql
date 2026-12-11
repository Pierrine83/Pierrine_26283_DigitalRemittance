-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- INSY 8311 - Phase IV, Task 4: Delete Rule Tests
-- ============================================================

SET SERVEROUTPUT ON;

-- TEST 1: ON DELETE CASCADE
DECLARE
    v_obs_id NUMBER;
    v_period_id NUMBER;
    v_provider_id NUMBER;
    v_corridor_id NUMBER;
    v_tier_id NUMBER;
    v_before NUMBER;
    v_after NUMBER;
BEGIN
    SELECT NVL(MAX(observation_id), 0) + 1
    INTO v_obs_id FROM service_observation;

    SELECT MIN(period_id) INTO v_period_id FROM period;
    SELECT MIN(provider_id) INTO v_provider_id FROM provider;
    SELECT MIN(corridor_id) INTO v_corridor_id FROM corridor;

    INSERT INTO service_observation (
        observation_id, source_record_id, period_id,
        provider_id, corridor_id, observation_date
    )
    VALUES (
        v_obs_id, 'CT001', v_period_id,
        v_provider_id, v_corridor_id, DATE '2099-01-01'
    );

    INSERT INTO price_tier (observation_id, tier_number)
    VALUES (v_obs_id, 1)
    RETURNING price_tier_id INTO v_tier_id;

    SELECT COUNT(*) INTO v_before
    FROM price_tier WHERE price_tier_id = v_tier_id;

    DELETE FROM service_observation
    WHERE observation_id = v_obs_id;

    SELECT COUNT(*) INTO v_after
    FROM price_tier WHERE price_tier_id = v_tier_id;

    DBMS_OUTPUT.PUT_LINE('CASCADE before: ' || v_before);
    DBMS_OUTPUT.PUT_LINE('CASCADE after: ' || v_after);

    IF v_before = 1 AND v_after = 0 THEN
        DBMS_OUTPUT.PUT_LINE('CASCADE TEST PASSED');
    ELSE
        DBMS_OUTPUT.PUT_LINE('CASCADE TEST FAILED');
    END IF;

    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('CASCADE ERROR: ' || SQLERRM);
END;
/

-- TEST 2: NO ACTION
DECLARE
    v_country_code VARCHAR2(3);
BEGIN
    SELECT sending_country_code
    INTO v_country_code
    FROM corridor
    WHERE ROWNUM = 1;

    BEGIN
        DELETE FROM country
        WHERE country_code = v_country_code;

        DBMS_OUTPUT.PUT_LINE('NO ACTION TEST FAILED');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2292 THEN
                DBMS_OUTPUT.PUT_LINE('NO ACTION TEST PASSED');
                DBMS_OUTPUT.PUT_LINE(SQLERRM);
            ELSE
                RAISE;
            END IF;
    END;

    ROLLBACK;
END;
/

-- SET NULL is not applicable:
-- All foreign-key columns are mandatory (NOT NULL).
-- Setting them to NULL would violate the data model.
