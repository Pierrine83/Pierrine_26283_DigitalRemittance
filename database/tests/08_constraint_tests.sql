-- ============================================================
-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana
-- Student ID: 26283
-- Group: D
-- Course: INSY 8311 - Advanced Oracle PL/SQL
-- Phase IV - Task 3: Constraint rejection tests
-- ============================================================

SET SERVEROUTPUT ON;

-- TEST 1: PRIMARY KEY
BEGIN
    INSERT INTO country (country_code, country_name)
    SELECT country_code, 'Duplicate country test'
    FROM country
    WHERE ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE('PK TEST FAILED: Duplicate accepted.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'PK TEST: Rejected successfully: ' || SQLERRM
        );
END;
/

-- TEST 2: FOREIGN KEY
BEGIN
    INSERT INTO provider (provider_name, provider_type_id)
    VALUES ('TEST_INVALID_PROVIDER', 999999999);

    DBMS_OUTPUT.PUT_LINE('FK TEST FAILED: Invalid parent accepted.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'FK TEST: Rejected successfully: ' || SQLERRM
        );
END;
/

-- TEST 3: NOT NULL
BEGIN
    INSERT INTO country (country_code, country_name)
    VALUES ('ZZZ', NULL);

    DBMS_OUTPUT.PUT_LINE('NOT NULL TEST FAILED: NULL accepted.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'NOT NULL TEST: Rejected successfully: ' || SQLERRM
        );
END;
/

-- TEST 4: UNIQUE
BEGIN
    INSERT INTO period (period_label)
    SELECT period_label
    FROM period
    WHERE ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE('UNIQUE TEST FAILED: Duplicate accepted.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'UNIQUE TEST: Rejected successfully: ' || SQLERRM
        );
END;
/

-- TEST 5: CHECK
BEGIN
    INSERT INTO country (country_code, country_name)
    VALUES ('AB', 'Invalid country code test');

    DBMS_OUTPUT.PUT_LINE('CHECK TEST FAILED: Invalid code accepted.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'CHECK TEST: Rejected successfully: ' || SQLERRM
        );
END;
/

-- Verify that no test records were accidentally inserted.
SELECT COUNT(*) AS test_records_found
FROM country
WHERE country_code = 'ZZZ'
   OR country_code = 'AB';

SELECT COUNT(*) AS invalid_test_providers
FROM provider
WHERE provider_name = 'TEST_INVALID_PROVIDER';

