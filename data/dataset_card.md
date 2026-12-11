# Dataset Card – Remittance Prices Worldwide

## 1. Dataset Overview

**Dataset Name:** Remittance Prices Worldwide

**Publisher:** World Bank

**Source:** https://datacatalog.worldbank.org/search/dataset/0037898/remittance-prices-worldwide

**Licence:** Creative Commons Attribution 4.0 International (CC BY 4.0).

**Format:** Microsoft Excel (.xlsx)

**Original Filename:** rpw_dataset_2011_2025_q3.xlsx

**File Size:** Approximately 49 MB

**Date Collected:** 11 December 2026

**Project:** Digital Remittance System

**Student:** Pierrine

**Student ID:** 26283

## 2. Dataset Description

Remittance Prices Worldwide provides information about the costs of sending money internationally through different remittance service providers.

The dataset contains information about sending countries, receiving countries, remittance service providers, transfer methods, exchange rates, transaction fees and total remittance costs.

It supports the analysis of international money transfer costs and provides a foundation for designing a relational database for the Digital Remittance System.

## 3. What One Record Represents

One record represents an observed remittance service offering for a particular sending and receiving country corridor, reporting period and service provider, including its transfer characteristics and associated costs.

## 4. Dataset Structure

The workbook contains the following relevant worksheets:

| Worksheet | Description |
|---|---|
| Countries | Country reference information |
| Dataset (up to Q1 2016) | Earlier remittance observations |
| Dataset (from Q2 2016) | Later remittance observations |
| Legend | Field definitions |

The two observation worksheets contain 253,960 service records combined.

## 5. Initial Data Quality Assessment

The original dataset was inspected using Python, Pandas and Openpyxl.

| Measurement | Earlier Dataset | Later Dataset |
|---|---:|---:|
| Records | 49,491 | 204,469 |
| Columns | 41 | 47 |
| Missing cells | 86,044 | 1,470,049 |
| `..` placeholders | 143,689 | 597,625 |
| Duplicate rows | 0 | 0 |
| Repeated ID occurrences | 5 | 0 |

### Additional observations

1. The dataset structure changes from Q2 2016.
2. The later worksheet contains five additional unnamed columns. Values appear in these columns for 6,470 records, all associated with the 2025_3Q period; their meanings are not documented in the available legend, so no meaning is assumed.
3. Several fields contain `..` placeholders.
4. Some columns contain missing values.
5. Five repeated ID occurrences were identified in the earlier worksheet.
6. The two worksheets require schema reconciliation before normalization.

## 6. Data Preservation

The original downloaded Excel file is preserved without modification in:

`data/raw/rpw_dataset_2011_2025_q3.xlsx`

No cleaning, deletion or transformation has been performed on the original file.

Data cleaning and transformation will be performed in Phase IV.

## 7. Tools Used

- Python 3.14.4
- Pandas
- Openpyxl
- Ubuntu Linux
- Visual Studio Code

## 8. Privacy and Anonymization

The dataset describes remittance service offerings rather than individual customer transactions. No customer names, personal phone numbers or personal identification numbers have been identified in the initial inspection.

The dataset is therefore suitable for analysis without introducing individual customer identities.
