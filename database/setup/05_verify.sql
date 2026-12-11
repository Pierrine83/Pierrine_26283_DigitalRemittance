-- =============================================
-- Name: Pierrine Nsabimana
-- Student ID: 26283
-- Group: Group D
-- Project: Digital Remittance System
-- Script: 05_verify.sql
-- Purpose: Verify Phase III database configuration
-- =============================================

-- 1. Verify project PDB exists and is open
PROMPT === PDB VERIFICATION ===

SELECT name, open_mode
FROM v$pdbs
WHERE name = 'GROUPD_26283_PIERRINE_DR_DB';

-- 2. Switch to the project PDB
ALTER SESSION SET CONTAINER = groupd_26283_pierrine_dr_db;

-- 3. Verify current user and container
PROMPT === CONNECTION VERIFICATION ===

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS container_name
FROM dual;

-- 4. Verify administrator tablespace settings
PROMPT === ADMIN TABLESPACE SETTINGS ===

SELECT username,
       default_tablespace,
       temporary_tablespace
FROM dba_users
WHERE username = 'PIERRINE_ADMIN';

-- 5. Verify data and index tablespaces
PROMPT === DATA AND INDEX TABLESPACES ===

SELECT tablespace_name,
       ROUND(bytes/1024/1024) AS size_mb,
       autoextensible,
       ROUND(maxbytes/1024/1024) AS max_size_mb
FROM dba_data_files
WHERE tablespace_name IN (
    'DIGITAL_REMITTANCE_DATA',
    'DIGITAL_REMITTANCE_IDX'
);

-- 6. Verify temporary tablespace
PROMPT === TEMPORARY TABLESPACE ===

SELECT tablespace_name,
       ROUND(bytes/1024/1024) AS size_mb,
       autoextensible,
       ROUND(maxbytes/1024/1024) AS max_size_mb
FROM dba_temp_files
WHERE tablespace_name = 'DIGITAL_REMITTANCE_TEMP';

-- 7. Verify unlimited quotas
PROMPT === ADMIN TABLESPACE QUOTAS ===

SELECT username,
       tablespace_name,
       max_bytes
FROM dba_ts_quotas
WHERE username = 'PIERRINE_ADMIN';

-- 8. Verify ARCHIVELOG mode
PROMPT === ARCHIVELOG VERIFICATION ===

SELECT name, log_mode
FROM v$database;