-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana
-- Student ID: 26283
-- Group: D
-- Phase IV - Task 3: Constraint Tests
-- ============================================================

SET SERVEROUTPUT ON;

DECLARE
    v_country_code COUNTRY.COUNTRY_CODE%TYPE;
    v_period_label PERIOD.PERIOD_LABEL%TYPE;
    v_period_id PERIOD.PERIOD_ID%TYPE;
    v_provider_id PROVIDER.PROVIDER_ID%TYPE;
    v_corridor_id CORRIDOR.CORRIDOR_ID%TYPE;
BEGIN
    SELECT MIN(country_code)
    INTO v_country_code
    FROM country;

    SELECT MIN(period_label), MIN(period_id)
    INTO v_period_label, v_period_id
    FROM period;

    SELECT MIN(provider_id)
    INTO v_provider_id
    FROM provider;

    SELECT MIN(corridor_id)
    INTO v_corridor_id
    FROM corridor;

    -- TEST 1: PRIMARY KEY
    BEGIN
        INSERT INTO country (country_code, country_name)
        VALUES (v_country_code, 'Duplicate Country Test');

        DBMS_OUTPUT.PUT_LINE('PK TEST FAILED.');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('PK TEST PASSED: ' || SQLERRM);
    END;

    -- TEST 2: FOREIGN KEY
    BEGIN
        INSERT INTO provider (provider_name, provider_type_id)
        VALUES ('FK_TEST_INVALID_PROVIDER', -999999);

        DBMS_OUTPUT.PUT_LINE('FK TEST FAILED.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2291 THEN
                DBMS_OUTPUT.PUT_LINE('FK TEST PASSED: ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('FK TEST ERROR: ' || SQLERRM);
            END IF;
    END;

    -- TEST 3: NOT NULL
    BEGIN
        INSERT INTO service_observation (
            source_record_id,
            period_id,
            provider_id,
            corridor_id
        )
        VALUES (
            'NN_TEST',
            v_period_id,
            v_provider_id,
            v_corridor_id
        );

        DBMS_OUTPUT.PUT_LINE('NOT NULL TEST FAILED.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -1400 THEN
                DBMS_OUTPUT.PUT_LINE('NOT NULL TEST PASSED: ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('NOT NULL TEST ERROR: ' || SQLERRM);
            END IF;
    END;

    -- TEST 4: UNIQUE
    BEGIN
        INSERT INTO period (period_label)
        VALUES (v_period_label);

        DBMS_OUTPUT.PUT_LINE('UNIQUE TEST FAILED.');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('UNIQUE TEST PASSED: ' || SQLERRM);
    END;

    -- TEST 5: CHECK
    BEGIN
        INSERT INTO country (country_code, country_name)
        VALUES ('12A', 'Invalid Country Code Test');

        DBMS_OUTPUT.PUT_LINE('CHECK TEST FAILED.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2290 THEN
                DBMS_OUTPUT.PUT_LINE('CHECK TEST PASSED: ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('CHECK TEST ERROR: ' || SQLERRM);
            END IF;
    END;

    ROLLBACK;

    DBMS_OUTPUT.PUT_LINE('ALL FIVE CONSTRAINT TESTS COMPLETED.');

END;
/
