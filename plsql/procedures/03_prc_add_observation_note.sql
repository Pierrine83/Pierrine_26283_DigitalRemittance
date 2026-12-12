-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase V
-- Purpose: Add a NOTE1 or NOTE2 record to an observation.

CREATE OR REPLACE PROCEDURE prc_add_observation_note (
    p_observation_id IN observation_note.observation_id%TYPE,
    p_note_type IN observation_note.note_type%TYPE,
    p_note_text IN observation_note.note_text%TYPE,
    p_note_id OUT observation_note.note_id%TYPE
)
AS
    v_note_type observation_note.note_type%TYPE;
BEGIN
    v_note_type := UPPER(TRIM(p_note_type));

    IF v_note_type NOT IN ('NOTE1', 'NOTE2') THEN
        RAISE_APPLICATION_ERROR(-20021, 'Note type must be NOTE1 or NOTE2.');
    END IF;

    INSERT INTO observation_note (observation_id, note_type, note_text)
    VALUES (p_observation_id, v_note_type, TRIM(p_note_text))
    RETURNING note_id INTO p_note_id;

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20022, 'The note violates a uniqueness constraint.');
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20023, 'Note text exceeds the permitted size.');
    WHEN OTHERS THEN
        IF SQLCODE = -2291 THEN
            RAISE_APPLICATION_ERROR(-20024, 'Observation does not exist.');
        ELSIF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(-20025, 'Could not add observation note: ' || SQLERRM);
        END IF;
END;
/
