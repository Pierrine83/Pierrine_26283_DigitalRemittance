-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase V
-- Purpose: Return 1 if a corridor exists, otherwise 0.

CREATE OR REPLACE FUNCTION fn_validate_corridor (
    p_corridor_id IN corridor.corridor_id%TYPE
)
RETURN NUMBER
AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM corridor
    WHERE corridor_id = p_corridor_id;

    RETURN CASE WHEN v_count = 1 THEN 1 ELSE 0 END;
EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20031, 'Invalid corridor identifier.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20032, 'Corridor validation failed: ' || SQLERRM);
END;
/
