-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana
-- Student ID: 26283
-- Group: D
-- Course: INSY 8311 - Advanced Oracle PL/SQL
-- Phase V: Invalid Input and Boundary Tests
-- ============================================================

SET SERVEROUTPUT ON;

-- TEST 1: Empty provider name
DECLARE
    v_id provider.provider_id%TYPE;
BEGIN
    prc_add_provider('   ', 1, v_id);
    RAISE_APPLICATION_ERROR(-20990, 'FAIL: Empty provider name accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20001 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Empty provider name rejected.');
        ELSE
            RAISE;
        END IF;
END;
/

-- TEST 2: Nonexistent provider type
DECLARE
    v_id provider.provider_id%TYPE;
BEGIN
    prc_add_provider('INVALID_TYPE_TEST', -999999, v_id);
    RAISE_APPLICATION_ERROR(-20990, 'FAIL: Invalid provider type accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20002 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid provider type rejected.');
        ELSE
            RAISE;
        END IF;
END;
/

-- TEST 3: Nonexistent observation for update
DECLARE
    v_old service_observation.access_point%TYPE;
BEGIN
    prc_update_observation_access(-999999, 'TEST', v_old);
    RAISE_APPLICATION_ERROR(-20990, 'FAIL: Invalid observation accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20011 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Missing observation rejected by update procedure.');
        ELSE
            RAISE;
        END IF;
END;
/

-- TEST 4: Invalid note type
DECLARE
    v_note_id observation_note.note_id%TYPE;
    v_obs service_observation.observation_id%TYPE;
BEGIN
    SELECT MIN(observation_id) INTO v_obs FROM service_observation;

    prc_add_observation_note(v_obs, 'INVALID', 'Test', v_note_id);
    RAISE_APPLICATION_ERROR(-20990, 'FAIL: Invalid note type accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20021 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid note type rejected.');
        ELSE
            RAISE;
        END IF;
END;
/

-- TEST 5: Note references nonexistent observation
DECLARE
    v_note_id observation_note.note_id%TYPE;
BEGIN
    prc_add_observation_note(-999999, 'NOTE1', 'Invalid observation test', v_note_id);
    RAISE_APPLICATION_ERROR(-20990, 'FAIL: Invalid observation accepted for note.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20024 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Missing observation rejected by note procedure.');
        ELSE
            RAISE;
        END IF;
END;
/

-- TEST 6: Nonexistent corridor returns 0
DECLARE
    v_result NUMBER;
BEGIN
    v_result := fn_validate_corridor(-999999);

    IF v_result = 0 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Nonexistent corridor returns 0.');
    ELSE
        RAISE_APPLICATION_ERROR(-20990, 'FAIL: Nonexistent corridor returned an unexpected result.');
    END IF;
END;
/

-- TEST 7: Invalid price tier
DECLARE
    v_cost price_tier.total_cost_percentage%TYPE;
    v_obs service_observation.observation_id%TYPE;
BEGIN
    SELECT MIN(observation_id)
    INTO v_obs
    FROM service_observation;

    v_cost := fn_get_observation_cost(v_obs, 3);
    RAISE_APPLICATION_ERROR(-20990, 'FAIL: Invalid price tier accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20033 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid price tier rejected.');
        ELSE
            RAISE;
        END IF;
END;
/

-- TEST 8: Nonexistent observation price tier
DECLARE
    v_cost price_tier.total_cost_percentage%TYPE;
BEGIN
    v_cost := fn_get_observation_cost(-999999, 1);
    RAISE_APPLICATION_ERROR(-20990, 'FAIL: Missing price tier accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20034 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Missing price tier rejected.');
        ELSE
            RAISE;
        END IF;
END;
/

-- TEST 9: Provider with no pricing observations
DECLARE
    v_average NUMBER;
BEGIN
    v_average := fn_get_provider_avg_cost(-999999);
    RAISE_APPLICATION_ERROR(-20990, 'FAIL: Missing provider pricing accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20041 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Provider without pricing rejected.');
        ELSE
            RAISE;
        END IF;
END;
/

PROMPT PHASE V INVALID-INPUT TESTS COMPLETED.
