
-- =============================================
-- Name: Pierrine Nsabimana
-- Student ID: 26283
-- Group: Group D
-- Project: Digital Remittance System
-- Script: 03_tablespaces.sql
-- Purpose: Create and configure project tablespaces
-- =============================================

-- Switch to the project PDB
-- Execute this script while connected as PIERRINE_ADMIN
-- directly to GROUPD_26283_PIERRINE_DR_DB.

-- 1. Create data tablespace (100 MB, maximum 1 GB)
CREATE TABLESPACE digital_remittance_data
DATAFILE 'C:\APP\NPIER\PRODUCT\21C\ORADATA\XE\GROUPD_26283_PIERRINE_DR_DB\digital_remittance_data01.dbf'
SIZE 100M
AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

-- 2. Create index tablespace (50 MB, maximum 500 MB)
CREATE TABLESPACE digital_remittance_idx
DATAFILE 'C:\APP\NPIER\PRODUCT\21C\ORADATA\XE\GROUPD_26283_PIERRINE_DR_DB\digital_remittance_idx01.dbf'
SIZE 50M
AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- 3. Create temporary tablespace (50 MB, maximum 500 MB)
CREATE TEMPORARY TABLESPACE digital_remittance_temp
TEMPFILE 'C:\APP\NPIER\PRODUCT\21C\ORADATA\XE\GROUPD_26283_PIERRINE_DR_DB\digital_remittance_temp01.dbf'
SIZE 50M
AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- 4. Configure administrator default and temporary tablespaces
ALTER USER pierrine_admin
DEFAULT TABLESPACE digital_remittance_data
TEMPORARY TABLESPACE digital_remittance_temp;

-- 5. Grant unlimited quota on data and index tablespaces
ALTER USER pierrine_admin
QUOTA UNLIMITED ON digital_remittance_data;

ALTER USER pierrine_admin
QUOTA UNLIMITED ON digital_remittance_idx;
