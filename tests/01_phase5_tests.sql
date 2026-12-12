-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana
-- Student ID: 26283
-- Group: D
-- Course: INSY 8311 - Advanced Oracle PL/SQL
-- Phase V: Advanced PL/SQL Testing
-- Purpose: Test all standalone procedures and functions.
-- ============================================================

SET SERVEROUTPUT ON;

DECLARE
    v_provider_type_id provider.provider_type_id%TYPE;
    v_provider_id provider.provider_id%TYPE;
    v_observation_id service_observation.observation_id%TYPE;
    v_corridor_id corridor.corridor_id%TYPE;
    v_existing_provider_id provider.provider_id%TYPE;
    v_old_access service_observation.access_point%TYPE;
    v_note_id observation_note.note_id%TYPE;
    v_valid NUMBER;
    v_cost price_tier.total_cost_percentage%TYPE;
    v_average NUMBER;
BEGIN
    SAVEPOINT phase5_test_start;

    -- TEST 1: Add provider
    SELECT MIN(provider_type_id)
    INTO v_provider_type_id
    FROM provider_type;

    prc_add_provider(
        'PHASE5_TEST_PROVIDER',
        v_provider_type_id,
        v_provider_id
    );

    DBMS_OUTPUT.PUT_LINE(
        'PASS: PRC_ADD_PROVIDER created provider ID ' || v_provider_id
    );

    -- TEST 2: Update observation access point
    SELECT MIN(observation_id)
    INTO v_observation_id
    FROM service_observation;

    prc_update_observation_access(
        v_observation_id,
        'PHASE5_TEST_ACCESS',
        v_old_access
    );

    DBMS_OUTPUT.PUT_LINE(
        'PASS: PRC_UPDATE_OBSERVATION_ACCESS; previous value = ' ||
        NVL(v_old_access, 'NULL')
    );

    -- TEST 3: Add observation note
    prc_add_observation_note(
        v_observation_id,
        'NOTE1',
        'Phase V procedure test',
        v_note_id
    );

    DBMS_OUTPUT.PUT_LINE(
        'PASS: PRC_ADD_OBSERVATION_NOTE created note ID ' || v_note_id
    );

    -- TEST 4: Validate an existing corridor
    SELECT MIN(corridor_id)
    INTO v_corridor_id
    FROM corridor;

    v_valid := fn_validate_corridor(v_corridor_id);

    IF v_valid = 1 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: FN_VALIDATE_CORRIDOR returned 1.');
    ELSE
        RAISE_APPLICATION_ERROR(-20101, 'Existing corridor was not validated.');
    END IF;

    -- TEST 5: Retrieve an existing price tier cost
    SELECT MIN(observation_id)
    INTO v_observation_id
    FROM price_tier
    WHERE total_cost_percentage IS NOT NULL
      AND tier_number = 1;

    v_cost := fn_get_observation_cost(v_observation_id, 1);

    DBMS_OUTPUT.PUT_LINE(
        'PASS: FN_GET_OBSERVATION_COST returned ' || v_cost
    );

    -- TEST 6: Calculate an existing provider's average cost
    SELECT MIN(p.provider_id)
    INTO v_existing_provider_id
    FROM provider p
    JOIN service_observation so ON so.provider_id = p.provider_id
    JOIN price_tier pt ON pt.observation_id = so.observation_id
    WHERE pt.total_cost_percentage IS NOT NULL;

    v_average := fn_get_provider_avg_cost(v_existing_provider_id);

    DBMS_OUTPUT.PUT_LINE(
        'PASS: FN_GET_PROVIDER_AVG_COST returned ' ||
        TO_CHAR(v_average, 'FM999990.0000')
    );

    ROLLBACK TO phase5_test_start;

    DBMS_OUTPUT.PUT_LINE('PASS: Test changes rolled back successfully.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase5_test_start;
        DBMS_OUTPUT.PUT_LINE('TEST FAILED: ' || SQLERRM);
        RAISE;
END;
/

-- Verify the temporary test provider and note were rolled back.
SELECT COUNT(*) AS test_provider_remaining
FROM provider
WHERE provider_name = 'PHASE5_TEST_PROVIDER';

SELECT COUNT(*) AS test_note_remaining
FROM observation_note
WHERE note_text = 'Phase V procedure test';
