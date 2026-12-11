/*
=========================================================
Student Name : Pierrine Nsabimana
Student ID   : 26283
Group        : Group D
Project      : Digital Remittance System
Phase        : Phase IV - Database Implementation
Purpose      : Create raw dataset staging table
=========================================================
*/

CREATE TABLE stg_rpw_raw
(
    staging_id NUMBER GENERATED ALWAYS AS IDENTITY,

    source_sheet VARCHAR2(20 CHAR) NOT NULL,
    source_excel_row NUMBER(8) NOT NULL,

    raw_col_01 VARCHAR2(1000 CHAR),
    raw_col_02 VARCHAR2(1000 CHAR),
    raw_col_03 VARCHAR2(1000 CHAR),
    raw_col_04 VARCHAR2(1000 CHAR),
    raw_col_05 VARCHAR2(1000 CHAR),
    raw_col_06 VARCHAR2(1000 CHAR),
    raw_col_07 VARCHAR2(1000 CHAR),
    raw_col_08 VARCHAR2(1000 CHAR),
    raw_col_09 VARCHAR2(1000 CHAR),
    raw_col_10 VARCHAR2(1000 CHAR),
    raw_col_11 VARCHAR2(1000 CHAR),
    raw_col_12 VARCHAR2(1000 CHAR),
    raw_col_13 VARCHAR2(1000 CHAR),
    raw_col_14 VARCHAR2(1000 CHAR),
    raw_col_15 VARCHAR2(1000 CHAR),
    raw_col_16 VARCHAR2(1000 CHAR),
    raw_col_17 VARCHAR2(1000 CHAR),
    raw_col_18 VARCHAR2(1000 CHAR),
    raw_col_19 VARCHAR2(1000 CHAR),
    raw_col_20 VARCHAR2(1000 CHAR),
    raw_col_21 VARCHAR2(1000 CHAR),
    raw_col_22 VARCHAR2(1000 CHAR),
    raw_col_23 VARCHAR2(1000 CHAR),
    raw_col_24 VARCHAR2(1000 CHAR),
    raw_col_25 VARCHAR2(1000 CHAR),
    raw_col_26 VARCHAR2(1000 CHAR),
    raw_col_27 VARCHAR2(1000 CHAR),
    raw_col_28 VARCHAR2(1000 CHAR),
    raw_col_29 VARCHAR2(1000 CHAR),
    raw_col_30 VARCHAR2(1000 CHAR),
    raw_col_31 VARCHAR2(1000 CHAR),
    raw_col_32 VARCHAR2(1000 CHAR),
    raw_col_33 VARCHAR2(1000 CHAR),
    raw_col_34 VARCHAR2(1000 CHAR),
    raw_col_35 VARCHAR2(1000 CHAR),
    raw_col_36 VARCHAR2(1000 CHAR),
    raw_col_37 VARCHAR2(1000 CHAR),
    raw_col_38 VARCHAR2(1000 CHAR),
    raw_col_39 VARCHAR2(1000 CHAR),
    raw_col_40 VARCHAR2(1000 CHAR),
    raw_col_41 VARCHAR2(1000 CHAR),
    raw_col_42 VARCHAR2(1000 CHAR),
    raw_col_43 VARCHAR2(1000 CHAR),
    raw_col_44 VARCHAR2(1000 CHAR),
    raw_col_45 VARCHAR2(1000 CHAR),
    raw_col_46 VARCHAR2(1000 CHAR),
    raw_col_47 VARCHAR2(1000 CHAR),

    CONSTRAINT pk_stg_rpw_raw
        PRIMARY KEY (staging_id),

    CONSTRAINT ck_stg_rpw_raw_source_sheet
        CHECK (source_sheet IN ('HISTORICAL', 'CURRENT'))
)
TABLESPACE digital_remittance_data;

