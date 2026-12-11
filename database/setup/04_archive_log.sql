-- =============================================
-- Name: Pierrine Nsabimana
-- Student ID: 26283
-- Group: Group D
-- Project: Digital Remittance System
-- Script: 04_archive_log.sql
-- Purpose: Enable ARCHIVELOG mode for the CDB
-- =============================================

-- ARCHIVELOG is configured at the CDB level, not per PDB.
-- A PDB cannot independently enable or disable ARCHIVELOG mode.
-- Changing this setting requires SYSDBA privileges and restarting the CDB.
-- The change affects every PDB hosted by this container database.
-- This operation is intended for this local Oracle installation only.

-- Run the following commands as SYSDBA from CDB$ROOT:
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;

-- Reopen all PDBs and save their open states.
ALTER PLUGGABLE DATABASE ALL OPEN;
ALTER PLUGGABLE DATABASE groupd_26283_pierrine_dr_db SAVE STATE;