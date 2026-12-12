-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase V
-- Purpose: Register a provider under an existing provider type.

CREATE OR REPLACE PROCEDURE prc_add_provider (
    p_provider_name IN provider.provider_name%TYPE,
    p_provider_type_id IN provider.provider_type_id%TYPE,
    p_provider_id OUT provider.provider_id%TYPE
)
AS
    v_name provider.provider_name%TYPE;
    v_count NUMBER;
BEGIN
    v_name := TRIM(p_provider_name);

    IF v_name IS NULL THEN
        RAISE_APPLICATION_ERROR(-20001, 'Provider name cannot be empty.');
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM provider_type
    WHERE provider_type_id = p_provider_type_id;

    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Provider type does not exist.');
    END IF;

    INSERT INTO provider (provider_name, provider_type_id)
    VALUES (v_name, p_provider_type_id)
    RETURNING provider_id INTO p_provider_id;

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20003, 'Provider already exists or violates a unique constraint.');
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20004, 'Invalid provider input or value too large.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20005, 'Could not register provider: ' || SQLERRM);
END;
/
