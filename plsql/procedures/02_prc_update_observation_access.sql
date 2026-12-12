-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase V
-- Purpose: Update an observation access point and return its old value.

CREATE OR REPLACE PROCEDURE prc_update_observation_access (
    p_observation_id IN service_observation.observation_id%TYPE,
    p_new_access_point IN service_observation.access_point%TYPE,
    p_old_access_point OUT service_observation.access_point%TYPE
)
AS
BEGIN
    SELECT access_point
    INTO p_old_access_point
    FROM service_observation
    WHERE observation_id = p_observation_id
    FOR UPDATE;

    UPDATE service_observation
    SET access_point = TRIM(p_new_access_point)
    WHERE observation_id = p_observation_id;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20011, 'Observation ID was not found.');
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20012, 'Access point value is too large or invalid.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20013, 'Could not update observation access point: ' || SQLERRM);
END;
/
