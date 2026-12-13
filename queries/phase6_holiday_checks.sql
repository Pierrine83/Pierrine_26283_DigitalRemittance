-- Project: Digital Remittance System
-- Phase VI: Holiday Calendar and Date Validation

-- View registered holidays
SELECT holiday_date, holiday_name
FROM holidays
ORDER BY holiday_date;

-- Check upcoming January 2027 dates
SELECT DATE '2027-01-01' AS test_date,
       fn_is_forbidden_day(DATE '2027-01-01') AS forbidden
FROM dual
UNION ALL
SELECT DATE '2027-01-02',
       fn_is_forbidden_day(DATE '2027-01-02')
FROM dual
UNION ALL
SELECT DATE '2027-01-03',
       fn_is_forbidden_day(DATE '2027-01-03')
FROM dual
UNION ALL
SELECT DATE '2027-01-04',
       fn_is_forbidden_day(DATE '2027-01-04')
FROM dual;

-- 1 = forbidden; 0 = allowed.
