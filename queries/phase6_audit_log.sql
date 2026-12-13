-- Project: Digital Remittance System
-- Phase VI: Audit Log Queries

-- View all audit records
SELECT audit_id,
       db_username,
       action_time,
       table_name,
       operation,
       result
FROM dml_audit_log
ORDER BY audit_id DESC;

-- Count allowed and denied attempts
SELECT table_name,
       operation,
       result,
       COUNT(*) AS total_attempts
FROM dml_audit_log
GROUP BY table_name, operation, result
ORDER BY table_name, operation, result;

-- View denied attempts only
SELECT *
FROM dml_audit_log
WHERE result = 'DENIED'
ORDER BY action_time DESC;
