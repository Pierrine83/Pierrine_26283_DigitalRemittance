-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 - Advanced Oracle PL/SQL
-- Phase V: Failed Transaction and Rollback Verification
-- ============================================================

SET SERVEROUTPUT ON;

DECLARE
    v_provider_type_id provider.provider_type_id%TYPE;
    v_provider_id provider.provider_id%TYPE;
    v_count NUMBER;
BEGIN
    SAVEPOINT phase5_failed_transaction;

    SELECT MIN(provider_type_id)
    INTO v_provider_type_id
    FROM provider_type;

    -- First operation succeeds.
    prc_add_provider(
        'PHASE5_ROLLBACK_TEST',
        v_provider_type_id,
        v_provider_id
    );

    DBMS_OUTPUT.PUT_LINE('PASS: Initial insert succeeded.');

    -- Second operation deliberately fails.
    BEGIN
        prc_add_provider('   ', v_provider_type_id, v_provider_id);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20001 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Invalid operation failed as expected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Caller rolls back the transaction.
    ROLLBACK TO phase5_failed_transaction;

    SELECT COUNT(*)
    INTO v_count
    FROM provider
    WHERE provider_name = 'PHASE5_ROLLBACK_TEST';

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Failed transaction rolled back; no test provider remains.');
    ELSE
        RAISE_APPLICATION_ERROR(-20991, 'FAIL: Test provider remains after rollback.');
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase5_failed_transaction;
        DBMS_OUTPUT.PUT_LINE('TRANSACTION TEST FAILED: ' || SQLERRM);
        RAISE;
END;
/
