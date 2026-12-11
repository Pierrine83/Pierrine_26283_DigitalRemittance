-- =============================================
-- Name: Pierrine Nsabimana
-- Student ID: 26283
-- Group: Group D
-- Project: Digital Remittance System
-- Script: 01_create_pdb.sql
-- Purpose: Create and open the project PDB
-- =============================================

-- Create the project PDB
CREATE PLUGGABLE DATABASE groupd_26283_pierrine_dr_db
ADMIN USER pierrine_admin
IDENTIFIED BY pierrine
FILE_NAME_CONVERT = (
    'C:\APP\NPIER\PRODUCT\21C\ORADATA\XE\PDBSEED\',
    'C:\APP\NPIER\PRODUCT\21C\ORADATA\XE\GROUPD_26283_PIERRINE_DR_DB\'
);

-- Open the PDB
ALTER PLUGGABLE DATABASE groupd_26283_pierrine_dr_db OPEN;

-- Save its state so it opens automatically after restart
ALTER PLUGGABLE DATABASE groupd_26283_pierrine_dr_db SAVE STATE;