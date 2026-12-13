-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana
-- Student ID: 26283
-- Group: D
-- Course: INSY 8311 - Advanced Oracle PL/SQL
-- Phase VI: Holiday Calendar and Auditing Infrastructure
-- ============================================================

-- 1. Holiday calendar
CREATE TABLE holidays (
    holiday_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    holiday_date DATE NOT NULL,
    holiday_name VARCHAR2(150) NOT NULL,
    CONSTRAINT uq_holiday_date UNIQUE (holiday_date)
);

-- 2. DML audit log
CREATE TABLE dml_audit_log (
    audit_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    db_username VARCHAR2(128) NOT NULL,
    action_time TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    table_name VARCHAR2(128) NOT NULL,
    operation VARCHAR2(10) NOT NULL,
    result VARCHAR2(10) NOT NULL,
    CONSTRAINT chk_audit_operation
        CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    CONSTRAINT chk_audit_result
        CHECK (result IN ('ALLOWED', 'DENIED'))
);

-- 3. Autonomous audit package
CREATE OR REPLACE PACKAGE pkg_phase6_audit AS
    PROCEDURE log_attempt(
        p_table_name IN VARCHAR2,
        p_operation IN VARCHAR2,
        p_result IN VARCHAR2
    );
END pkg_phase6_audit;
/

CREATE OR REPLACE PACKAGE BODY pkg_phase6_audit AS
    PROCEDURE log_attempt(
        p_table_name IN VARCHAR2,
        p_operation IN VARCHAR2,
        p_result IN VARCHAR2
    ) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        INSERT INTO dml_audit_log (
            db_username,
            action_time,
            table_name,
            operation,
            result
        )
        VALUES (
            SYS_CONTEXT('USERENV', 'SESSION_USER'),
            SYSTIMESTAMP,
            UPPER(p_table_name),
            UPPER(p_operation),
            UPPER(p_result)
        );

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END log_attempt;
END pkg_phase6_audit;
/

-- 4. Function to determine whether a date is forbidden
CREATE OR REPLACE FUNCTION fn_is_forbidden_day (
    p_date IN DATE DEFAULT TRUNC(SYSDATE)
)
RETURN NUMBER
IS
    v_day VARCHAR2(3);
    v_holiday_count NUMBER;
BEGIN
    IF p_date IS NULL THEN
        RAISE_APPLICATION_ERROR(-20601, 'Date cannot be NULL.');
    END IF;

    v_day := TO_CHAR(
        TRUNC(p_date),
        'DY',
        'NLS_DATE_LANGUAGE=ENGLISH'
    );

    SELECT COUNT(*)
    INTO v_holiday_count
    FROM holidays
    WHERE holiday_date >= TRUNC(p_date)
      AND holiday_date < TRUNC(p_date) + 1;

    IF v_day NOT IN ('SAT', 'SUN') OR v_holiday_count > 0 THEN
        RETURN 1;
    END IF;

    RETURN 0;

EXCEPTION
    WHEN OTHERS THEN
        RAISE;
END fn_is_forbidden_day;
/

-- 5. Verify compilation
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
    'PKG_PHASE6_AUDIT',
    'FN_IS_FORBIDDEN_DAY'
)
ORDER BY object_type, object_name;

SELECT line, position, text
FROM user_errors
WHERE name IN ('PKG_PHASE6_AUDIT', 'FN_IS_FORBIDDEN_DAY')
ORDER BY name, sequence;
