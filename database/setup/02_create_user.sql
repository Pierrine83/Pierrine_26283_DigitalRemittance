-- =============================================
-- Name: Pierrine Nsabimana
-- Student ID: 26283
-- Group: Group D
-- Project: Digital Remittance System
-- Script: 02_create_user.sql
-- Purpose: Grant DBA privileges to PDB admin
-- =============================================

-- Switch to the project PDB
ALTER SESSION SET CONTAINER = groupd_26283_pierrine_dr_db;

-- Grant DBA role to the PDB administrator
GRANT DBA TO pierrine_admin;