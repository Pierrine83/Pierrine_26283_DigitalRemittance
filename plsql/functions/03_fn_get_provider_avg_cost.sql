-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase V
-- Purpose: Calculate a provider's average observed remittance cost.

CREATE OR REPLACE FUNCTION fn_get_provider_avg_cost (
    p_provider_id IN provider.provider_id%TYPE
)
RETURN NUMBER
AS
    v_average NUMBER;
    v_count NUMBER;
BEGIN
    SELECT COUNT(pt.total_cost_percentage),
           AVG(pt.total_cost_percentage)
    INTO v_count, v_average
    FROM service_observation so
    JOIN price_tier pt ON pt.observation_id = so.observation_id
    WHERE so.provider_id = p_provider_id;

    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20041, 'Provider has no recorded pricing observations.');
    END IF;

    RETURN v_average;
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20042, 'Could not calculate provider average cost: ' || SQLERRM);
END;
/
