-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase VI
-- Purpose: Enforce DML restrictions and audit attempts.

------------------------------------------------------------
-- 1. PROVIDER: Simple BEFORE trigger
------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_provider_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON provider
DECLARE
    v_operation VARCHAR2(10);
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    IF fn_is_forbidden_day(TRUNC(SYSDATE)) = 1 THEN
        pkg_phase6_audit.log_attempt('PROVIDER', v_operation, 'DENIED');
        RAISE_APPLICATION_ERROR(-20610,
            'DML denied on PROVIDER: weekdays and public holidays are restricted.');
    END IF;
END;
/

------------------------------------------------------------
-- 2. PROVIDER: Simple AFTER trigger
------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_provider_dml_audit
AFTER INSERT OR UPDATE OR DELETE ON provider
BEGIN
    IF INSERTING THEN
        pkg_phase6_audit.log_attempt('PROVIDER', 'INSERT', 'ALLOWED');
    ELSIF UPDATING THEN
        pkg_phase6_audit.log_attempt('PROVIDER', 'UPDATE', 'ALLOWED');
    ELSE
        pkg_phase6_audit.log_attempt('PROVIDER', 'DELETE', 'ALLOWED');
    END IF;
END;
/

------------------------------------------------------------
-- 3. SERVICE_OBSERVATION: Simple BEFORE trigger
------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_observation_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON service_observation
DECLARE
    v_operation VARCHAR2(10);
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    IF fn_is_forbidden_day(TRUNC(SYSDATE)) = 1 THEN
        pkg_phase6_audit.log_attempt(
            'SERVICE_OBSERVATION', v_operation, 'DENIED'
        );
        RAISE_APPLICATION_ERROR(-20611,
            'DML denied on SERVICE_OBSERVATION: weekdays and public holidays are restricted.');
    END IF;
END;
/

------------------------------------------------------------
-- 4. SERVICE_OBSERVATION: Simple AFTER trigger
------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_observation_dml_audit
AFTER INSERT OR UPDATE OR DELETE ON service_observation
BEGIN
    IF INSERTING THEN
        pkg_phase6_audit.log_attempt(
            'SERVICE_OBSERVATION', 'INSERT', 'ALLOWED'
        );
    ELSIF UPDATING THEN
        pkg_phase6_audit.log_attempt(
            'SERVICE_OBSERVATION', 'UPDATE', 'ALLOWED'
        );
    ELSE
        pkg_phase6_audit.log_attempt(
            'SERVICE_OBSERVATION', 'DELETE', 'ALLOWED'
        );
    END IF;
END;
/

------------------------------------------------------------
-- 5. PRICE_TIER: Compound trigger
------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_price_tier_dml_guard
FOR INSERT OR UPDATE OR DELETE ON price_tier
COMPOUND TRIGGER

    g_operation VARCHAR2(10);

    BEFORE STATEMENT IS
    BEGIN
        IF INSERTING THEN
            g_operation := 'INSERT';
        ELSIF UPDATING THEN
            g_operation := 'UPDATE';
        ELSE
            g_operation := 'DELETE';
        END IF;

        IF fn_is_forbidden_day(TRUNC(SYSDATE)) = 1 THEN
            pkg_phase6_audit.log_attempt(
                'PRICE_TIER', g_operation, 'DENIED'
            );
            RAISE_APPLICATION_ERROR(-20612,
                'DML denied on PRICE_TIER: weekdays and public holidays are restricted.');
        END IF;
    END BEFORE STATEMENT;

    AFTER STATEMENT IS
    BEGIN
        pkg_phase6_audit.log_attempt(
            'PRICE_TIER', g_operation, 'ALLOWED'
        );
    END AFTER STATEMENT;

END trg_price_tier_dml_guard;
/
