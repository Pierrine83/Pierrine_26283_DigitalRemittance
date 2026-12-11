# Database Normalization – Digital Remittance System

## 1. Introduction

This document presents the normalization of the World Bank Remittance Prices Worldwide dataset for the Digital Remittance System project.

The original dataset contains 253,960 records collected across 54 reporting periods and 382 remittance corridors. It contains information about sending and receiving countries, remittance service providers, transfer methods, service speeds, surveyed amounts, fees, exchange rates and transaction costs.

The purpose of normalization is to organize this information into related relational tables, reduce unnecessary duplication, prevent update anomalies and establish data integrity.

The original Excel workbook is preserved unchanged in `data/raw/`.

## 2. Unnormalized Form (UNF)

The original workbook is in an unnormalized form for our target relational design because:

- Two surveyed price groups (`cc1` and `cc2`) are stored in the same record.
- Some payment instrument fields contain multiple values.
- The historical `product` field contains multiple product categories in a single value.
- Country information is repeated across many records.
- Provider information is repeated across observations.
- Provider type and country classification details are repeated.

### Actual sample records

The following records are taken from the original `Dataset (from Q2 2016)` worksheet.

| Source ID | Period | Sending country | Receiving country | Provider | Payment instrument | CC1 amount | CC1 fee | CC2 amount | CC2 fee |
|---|---|---|---|---|---|---:|---:|---:|---:|
| 620160001 | 2016_2Q | Angola | Namibia | MoneyGram | Cash | 200 | 2900 | 500 | 5700 |
| 620160002 | 2016_2Q | Angola | Namibia | Real Transfer | Bank account transfer, Cash | 200 | 3300 | 500 | 6300 |
| 620160003 | 2016_2Q | Angola | Namibia | Standard Bank | Bank account transfer | 200 | 9075 | 500 | 9075 |

**Dependencies and problems identified:**

- The two price groups represent a repeating group of price observations.
- The second record contains multiple payment instruments in one field.
- Historical records also contain multiple product categories in one `product` field. For example, source ID 27705 contains `Account,Card,Cash to cash`.
- Country names and country classifications depend on country codes, not directly on the service observation.
- Provider type depends on the provider, rather than on each individual price tier.

These characteristics motivate the decomposition into relational tables.

## 3. First Normal Form (1NF)

A relation is in 1NF when each column contains atomic values and repeating groups are removed.

The following transformations are performed:

1. The `cc1` and `cc2` price groups are separated into individual price-tier records.
2. Multiple payment instruments are separated into individual values.
3. Historical product categories are separated into individual values and linked to their service observations.
4. Each observation is assigned an internal unique identifier.
5. Every price-tier record references its parent service observation.

### Example: PRICE_TIER after 1NF

| Observation ID | Price tier | Surveyed amount (USD) | Local currency fee | Total cost (%) |
|---|---|---:|---:|---:|
| 620160001 | 1 | 200 | 2900 | 16.28 |
| 620160001 | 2 | 500 | 5700 | 14.36 |
| 620160002 | 1 | 200 | 3300 | 14.19 |
| 620160002 | 2 | 500 | 6300 | 11.78 |

The original World Bank IDs are shown here for illustration. The final database will use an internally generated observation identifier because five source ID values are repeated in the complete dataset.

### Example: Historical products after 1NF

The historical `product` field contains comma-separated values. Inspection identified 2,617 records with multiple values and 25 distinct individual product categories.

| Source observation ID | Product category |
|---|---|
| 27266 | Account |
| 27266 | Cash to cash |
| 27705 | Account |
| 27705 | Card |
| 27705 | Cash to cash |

Each product category is stored separately and connected to its service observation through `OBSERVATION_PRODUCT`. The `product` field was discontinued from Q2 2016 onward, so no product values will be invented for later observations.

### Example: Payment instruments after 1NF

| Source observation ID | Payment instrument |
|---|---|
| 620160001 | Cash |
| 620160002 | Bank account transfer |
| 620160002 | Cash |
| 620160003 | Bank account transfer |

**Dependency removed:** The repeating price groups, multiple payment instrument values and historical product values are separated into individual rows and related tables, ensuring atomic values.

## 4. Second Normal Form (2NF)

A relation is in 2NF when it is in 1NF and every non-key attribute depends on the whole candidate key, not just part of a composite key.

For the price-tier relation, the illustrative composite key is:

`(observation_id, price_tier_number)`

The service details, such as provider, corridor, period and transfer speed, depend on the observation identifier alone. They do not depend on the price-tier number.

Therefore, service information is separated into `SERVICE_OBSERVATION`, while surveyed amounts, fees, exchange rates and cost percentages are stored in `PRICE_TIER`.

### SERVICE_OBSERVATION

| Observation ID | Source record ID | Period | Provider | Corridor |
|---|---:|---|---|---|
| 1 | 620160001 | 2016_2Q | MoneyGram | AGONAM |
| 2 | 620160002 | 2016_2Q | Real Transfer | AGONAM |
| 3 | 620160003 | 2016_2Q | Standard Bank | AGONAM |

### PRICE_TIER

| Observation ID | Price tier | Amount (USD) | Local currency fee | Total cost (%) |
|---|---|---:|---:|---:|
| 1 | 1 | 200 | 2900 | 16.28 |
| 1 | 2 | 500 | 5700 | 14.36 |
| 2 | 1 | 200 | 3300 | 14.19 |
| 2 | 2 | 500 | 6300 | 11.78 |

**Dependency removed:** Service attributes that depended only on `observation_id`, rather than the complete composite price-tier key, are moved into `SERVICE_OBSERVATION`.

## 5. Third Normal Form (3NF)

A relation is in 3NF when it is in 2NF and non-key attributes do not depend transitively on its primary key.

The dataset contains several transitive dependencies.

Examples:

- A country code determines the country name, region, income group, lending category and G8/G20 classification.
- A provider identifier determines its provider type.
- A period identifier determines its reporting-period description.

To remove these dependencies, the following separate tables are introduced.

### COUNTRY

Stores country information.

| Country code (PK) | Country name | Region | Income group | Lending category | G8/G20 |
|---|---|---|---|---|---|
| AGO | Angola | Sub-Saharan Africa | Lower middle income | IBRD | Not G8/G20 |
| NAM | Namibia | Sub-Saharan Africa | Lower middle income | IBRD | Not G8/G20 |

### PERIOD

Stores data collection periods.

| Period ID (PK) | Period label |
|---|---|
| 1 | 2016_2Q |
| 2 | 2016_3Q |
| 3 | 2016_4Q |

### PROVIDER_TYPE

Stores provider classifications.

| Provider type ID (PK) | Provider type |
|---|---|
| 1 | Money Transfer Operator |
| 2 | Bank |

### PROVIDER

Stores provider details.

| Provider ID (PK) | Provider name | Provider type ID (FK) |
|---|---|---|
| 1 | MoneyGram | 1 |
| 2 | Real Transfer | 1 |
| 3 | Standard Bank | 2 |

### CORRIDOR

Stores sending and receiving country relationships.

| Corridor ID (PK) | Sending country code (FK) | Receiving country code (FK) |
|---|---|---|
| 1 | AGO | NAM |

### PRODUCT

Stores the distinct product categories identified in the historical dataset.

| Product ID (PK) | Product name |
|---|---|
| 1 | Account |
| 2 | Cash to cash |
| 3 | Card |

### OBSERVATION_PRODUCT

Resolves the many-to-many relationship between service observations and historical product categories. Its composite primary key consists of the observation identifier and product identifier.

| Observation ID (PK, FK) | Product ID (PK, FK) |
|---|---|
| 1 | 1 |
| 1 | 2 |
| 2 | 1 |
| 2 | 3 |

For illustration, internal observation ID 1 represents source record 27266, while internal observation ID 2 represents source record 27705.

This structure stores each product category once and links it to the relevant observations. It preserves the historical product information without creating multiple product columns or repeating category descriptions. Since the source discontinued the `product` field from Q2 2016 onward, later observations have no product associations.

### Final 3NF table structure

The final logical design contains the following tables:

1. `COUNTRY`
2. `PERIOD`
3. `PROVIDER_TYPE`
4. `PROVIDER`
5. `CORRIDOR`
6. `SERVICE_OBSERVATION`
7. `PRICE_TIER`
8. `PAYMENT_INSTRUMENT`
9. `OBSERVATION_PAYMENT_INSTRUMENT`
10. `OBSERVATION_NOTE`
11. `PRODUCT`
12. `OBSERVATION_PRODUCT`

**Dependency removed:** Country classifications, provider classifications and reporting-period descriptions are stored in their respective tables instead of being repeated in service observations.

## 6. Final normalization summary

| Normal Form | Main transformation | Result |
|---|---|---|
| UNF | Original wide dataset | Repeating price groups and multi-valued fields identified |
| 1NF | Atomic values and separated price tiers | Repeating groups removed |
| 2NF | Service and price information separated | Partial dependencies removed |
| 3NF | Country, provider type and period information separated | Transitive dependencies removed |

## 7. Source identifier and data-quality considerations

The original dataset contains 253,960 records and 253,955 distinct source IDs. Five source ID values occur twice.

Inspection confirmed that these repeated IDs refer to different service observations, not identical duplicate rows.

Consequently, the original World Bank ID will be retained as `source_record_id`, but it will not be used as the primary key of `SERVICE_OBSERVATION`.

The target database will use an internally generated `observation_id` as its primary key.

The dataset also contains missing values and the placeholder `..`. These will be addressed during Phase IV data cleaning. The original workbook remains unchanged.

## 8. Conclusion

The normalization process transforms the original wide World Bank dataset into a relational structure that separates countries, periods, providers, corridors, service observations, payment instruments, historical products, price tiers and notes.

The resulting logical design reduces redundancy, improves consistency and establishes relationships through primary and foreign keys. It provides a foundation for the subsequent database implementation of the Digital Remittance System.
