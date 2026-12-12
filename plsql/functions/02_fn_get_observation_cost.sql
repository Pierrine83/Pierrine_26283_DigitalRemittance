-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase V
-- Purpose: Retrieve the cost percentage for an observation and tier.

CREATE OR REPLACE FUNCTION fn_get_observation_cost (
    p_observation_id IN price_tier.observation_id%TYPE,
    p_tier_number IN price_tier.tier_number%TYPE
)
RETURN price_tier.total_cost_percentage%TYPE
AS
    v_cost price_tier.total_cost_percentage%TYPE;
BEGIN
    IF p_tier_number NOT IN (1, 2) THEN
        RAISE_APPLICATION_ERROR(-20033, 'Tier number must be 1 or 2.');
    END IF;

    SELECT total_cost_percentage
    INTO v_cost
    FROM price_tier
    WHERE observation_id = p_observation_id
      AND tier_number = p_tier_number;

    RETURN v_cost;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20034, 'No matching observation price tier was found.');
    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(-20035, 'More than one matching price tier exists.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20036, 'Could not retrieve observation cost: ' || SQLERRM);
END;
/
