# Data Dictionary – Digital Remittance System

## 1. Introduction

This data dictionary describes the logical relational database design developed from the World Bank Remittance Prices Worldwide dataset.

The design separates countries, reporting periods, service providers, corridors, service observations, price tiers, payment instruments, historical products and notes into related entities.

The database uses primary keys to uniquely identify records and foreign keys to maintain relationships between entities.

No physical Oracle data types or column sizes are specified at this stage.

## 2. Entity Overview

| Entity | Description |
|---|---|
| COUNTRY | Stores country information and classifications. |
| PERIOD | Stores data collection periods. |
| PROVIDER_TYPE | Stores categories of remittance service providers. |
| PROVIDER | Stores remittance service provider information. |
| CORRIDOR | Represents a sending-country and receiving-country combination. |
| SERVICE_OBSERVATION | Stores an observed remittance service offering. |
| PRICE_TIER | Stores surveyed amounts and their associated costs. |
| PAYMENT_INSTRUMENT | Stores payment instrument categories. |
| OBSERVATION_PAYMENT_INSTRUMENT | Connects observations to one or more payment instruments. |
| OBSERVATION_NOTE | Stores additional information about service observations. |
| PRODUCT | Stores distinct product categories found in the historical dataset. |
| OBSERVATION_PRODUCT | Connects service observations to their historical product categories. |

## 3. Table Definitions

### 3.1 COUNTRY

Purpose: Stores countries and their World Bank classifications.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| country_code | PK | ISO 3166-1 alpha-3 country code | Yes | Yes |
| country_name | | Official country name in the source | Yes | No |
| region | | World Bank geographical region | No | No |
| income_group | | World Bank income classification | No | No |
| lending_category | | World Bank lending classification | No | No |
| g8_g20_status | | G8/G20 membership information | No | No |

### 3.2 PERIOD

Purpose: Stores the reporting periods used by the dataset.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| period_id | PK | Internal identifier for a reporting period | Yes | Yes |
| period_label | | Original reporting-period label, such as 2016_2Q | Yes | Yes |

### 3.3 PROVIDER_TYPE

Purpose: Stores classifications of remittance service providers.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| provider_type_id | PK | Internal provider-type identifier | Yes | Yes |
| provider_type_name | | Provider classification, such as Bank or Money Transfer Operator | Yes | Yes |

### 3.4 PROVIDER

Purpose: Stores information about remittance service providers.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| provider_id | PK | Internal provider identifier | Yes | Yes |
| provider_name | | Name of the remittance service provider | Yes | No |
| provider_type_id | FK | References PROVIDER_TYPE | Yes | No |

### 3.5 CORRIDOR

Purpose: Represents a remittance route between two countries.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| corridor_id | PK | Internal corridor identifier | Yes | Yes |
| source_corridor_code | | Original corridor code from the dataset | No | No |
| sending_country_code | FK | Country from which money is sent | Yes | No |
| receiving_country_code | FK | Country receiving the money | Yes | No |

The combination of sending_country_code and receiving_country_code must be unique.

### 3.6 SERVICE_OBSERVATION

Purpose: Stores a particular observed service offering by a provider for a corridor and reporting period.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| observation_id | PK | Internal identifier for the service observation | Yes | Yes |
| source_record_id | | Original World Bank record identifier | Yes | No |
| period_id | FK | References PERIOD | Yes | No |
| provider_id | FK | References PROVIDER | Yes | No |
| corridor_id | FK | References CORRIDOR | Yes | No |
| access_point | | Location or channel where the service is available | No | No |
| speed_actual | | Time required for funds to become available to the receiver | No | No |
| receiving_network_coverage | | Extent of provider network in the receiving country | No | No |
| pickup_location | | Location where money can be collected | No | No |
| pickup_method | | Method used to receive money | No | No |
| observation_date | | Date when information was collected | No | No |
| interbank_exchange_rate | | Interbank exchange rate recorded for the observation | No | No |
| transparent | | Indicates whether the provider supplied the applied exchange rate | No | No |

The source_record_id is not unique because five source ID values occur twice in the original workbook.

### 3.7 PRICE_TIER

Purpose: Stores the surveyed transfer amounts and associated costs for each service observation.

Each observation may have multiple price tiers.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| price_tier_id | PK | Internal price-tier identifier | Yes | Yes |
| observation_id | FK | References SERVICE_OBSERVATION | Yes | No |
| tier_number | | Original price group number, 1 or 2 | Yes | No |
| denomination_amount | | Surveyed transfer amount in USD | No | No |
| local_currency_amount | | Surveyed amount in the sending country's local currency | No | No |
| local_currency_code | | Currency code of the sending country | No | No |
| local_currency_fee | | Fee charged in local currency | No | No |
| provider_exchange_rate | | Exchange rate applied by the provider | No | No |
| exchange_rate_margin | | Percentage difference between provider and interbank rates | No | No |
| total_cost_percentage | | Total transaction cost expressed as a percentage | No | No |

The combination of observation_id and tier_number must be unique.

### 3.8 PAYMENT_INSTRUMENT

Purpose: Stores payment instruments used by senders.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| payment_instrument_id | PK | Internal payment-instrument identifier | Yes | Yes |
| instrument_name | | Payment method, such as Cash, Credit card or Bank account transfer | Yes | Yes |

### 3.9 OBSERVATION_PAYMENT_INSTRUMENT

Purpose: Resolves the many-to-many relationship between service observations and payment instruments.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| observation_id | PK, FK | References SERVICE_OBSERVATION | Yes | No |
| payment_instrument_id | PK, FK | References PAYMENT_INSTRUMENT | Yes | No |

The combination of observation_id and payment_instrument_id is the composite primary key.

### 3.10 OBSERVATION_NOTE

Purpose: Stores additional notes and explanations associated with service observations.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| note_id | PK | Internal note identifier | Yes | Yes |
| observation_id | FK | References SERVICE_OBSERVATION | Yes | No |
| note_type | | Identifies the original note field | Yes | No |
| note_text | | Additional information about the service | No | No |

### 3.11 PRODUCT

Purpose: Stores the distinct product categories recorded in the historical World Bank dataset.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| product_id | PK | Internal product-category identifier | Yes | Yes |
| product_name | | Product category, such as Cash to cash, Account to account or Mobile | Yes | Yes |

### 3.12 OBSERVATION_PRODUCT

Purpose: Resolves the many-to-many relationship between service observations and historical product categories.

| Column | Key | Meaning | Required? | Unique? |
|---|---|---|---|---|
| observation_id | PK, FK | References SERVICE_OBSERVATION | Yes | No |
| product_id | PK, FK | References PRODUCT | Yes | No |

The combination of observation_id and product_id is the composite primary key.

## 4. Relationships and Cardinality

| Parent Entity | Child Entity | Relationship | Cardinality |
|---|---|---|---|
| COUNTRY | CORRIDOR | Sending country | One-to-many |
| COUNTRY | CORRIDOR | Receiving country | One-to-many |
| PERIOD | SERVICE_OBSERVATION | Reporting period | One-to-many |
| PROVIDER_TYPE | PROVIDER | Provider classification | One-to-many |
| PROVIDER | SERVICE_OBSERVATION | Provider offers observed services | One-to-many |
| CORRIDOR | SERVICE_OBSERVATION | Corridor has service observations | One-to-many |
| SERVICE_OBSERVATION | PRICE_TIER | Observation has price tiers | One-to-many |
| SERVICE_OBSERVATION | OBSERVATION_PAYMENT_INSTRUMENT | Observation uses payment instruments | One-to-many |
| PAYMENT_INSTRUMENT | OBSERVATION_PAYMENT_INSTRUMENT | Instrument belongs to observations | One-to-many |
| SERVICE_OBSERVATION | OBSERVATION_NOTE | Observation has notes | One-to-many |
| SERVICE_OBSERVATION | OBSERVATION_PRODUCT | Observation has historical products | One-to-many |
| PRODUCT | OBSERVATION_PRODUCT | Product category belongs to observations | One-to-many |

### Optionality

- Each corridor must reference exactly one sending country and exactly one receiving country. A country may participate in zero or many corridors, either as a sending or receiving country.
- Each service observation must reference one provider, one period and one corridor.
- A provider may have zero or many service observations.
- A service observation may have zero or many price tiers if price information is unavailable.
- A service observation may have zero or many payment instruments.
- A service observation may have zero or many notes.
- A service observation may have zero or many historical product categories. Later observations have no product associations because the source field was discontinued from Q2 2016 onward.
- A product category may be associated with zero or many service observations.
- Each provider must belong to one provider type.

## 5. Raw Dataset Field Mapping

| Original Field | Target Table | Target Column or Treatment |
|---|---|---|
| id | SERVICE_OBSERVATION | source_record_id |
| period | PERIOD | period_label |
| source_code | COUNTRY | country_code; referenced as sending country through CORRIDOR |
| source_name | COUNTRY | country_name |
| source_region | COUNTRY | region |
| source_income | COUNTRY | income_group |
| source_lending | COUNTRY | lending_category |
| source_G8G20 | COUNTRY | g8_g20_status |
| destination_code | COUNTRY | country_code; referenced as receiving country through CORRIDOR |
| destination_name | COUNTRY | country_name |
| destination_region | COUNTRY | region |
| destination_income | COUNTRY | income_group |
| destination_lending | COUNTRY | lending_category |
| destination_G8G20 | COUNTRY | g8_g20_status |
| firm | PROVIDER | provider_name |
| firm_type | PROVIDER_TYPE | provider_type_name |
| payment instrument | PAYMENT_INSTRUMENT and OBSERVATION_PAYMENT_INSTRUMENT | Split into individual values |
| access point | SERVICE_OBSERVATION | access_point |
| sending location | SERVICE_OBSERVATION | access_point; historical field name |
| speed actual | SERVICE_OBSERVATION | speed_actual |
| cc1 lcu amount | PRICE_TIER | local_currency_amount, tier 1 |
| cc1 denomination amount | PRICE_TIER | denomination_amount, tier 1 |
| cc1 lcu code | PRICE_TIER | local_currency_code, tier 1 |
| cc1 lcu fee | PRICE_TIER | local_currency_fee, tier 1 |
| cc1 lcu fx rate | PRICE_TIER | provider_exchange_rate, tier 1 |
| cc1 fx margin | PRICE_TIER | exchange_rate_margin, tier 1 |
| cc1 total cost % | PRICE_TIER | total_cost_percentage, tier 1 |
| cc2 lcu amount | PRICE_TIER | local_currency_amount, tier 2 |
| cc2 denomination amount | PRICE_TIER | denomination_amount, tier 2 |
| cc2 lcu code | PRICE_TIER | local_currency_code, tier 2 |
| cc2 lcu fee | PRICE_TIER | local_currency_fee, tier 2 |
| cc2 lcu fx rate | PRICE_TIER | provider_exchange_rate, tier 2 |
| cc2 fx margin | PRICE_TIER | exchange_rate_margin, tier 2 |
| cc2 total cost % | PRICE_TIER | total_cost_percentage, tier 2 |
| inter lcu bank fx | SERVICE_OBSERVATION | interbank_exchange_rate |
| transparent | SERVICE_OBSERVATION | transparent |
| note1 / Standard Note | OBSERVATION_NOTE | note_text, with note_type identifying the source field |
| note2 / Standard Note 2 | OBSERVATION_NOTE | note_text, with note_type identifying the source field |
| coverage / receiving network coverage | SERVICE_OBSERVATION | receiving_network_coverage |
| pickup location | SERVICE_OBSERVATION | pickup_location |
| pickup method | SERVICE_OBSERVATION | pickup_method |
| date | SERVICE_OBSERVATION | observation_date |
| corridor | CORRIDOR | source_corridor_code |
| product | PRODUCT and OBSERVATION_PRODUCT | Historical field; split comma-separated values into individual product categories and link them to observations. Not present from Q2 2016 onward. |
| Excel columns 43–47 (unnamed) | Unresolved | Five supplementary fields populated in 6,470 records from 2025_3Q; preserve in staging without assigning unverified meanings |

## 6. Data Conversion Checklist for Phase IV

The following conversions will be considered during data cleaning:

| Original Data | Target Logical Representation | Cleaning Requirement |
|---|---|---|
| Date values | Date | Standardize date formats |
| Fee values | Numeric | Remove invalid text representations |
| Exchange rates | Numeric | Validate numeric values |
| Cost percentages | Numeric | Validate percentage values |
| Country codes | Standardized text | Validate against ISO country codes |
| Missing values represented by `..` | NULL | Convert placeholders during cleaning |
| Multiple payment instruments | Separate records | Split into individual values |
| Multiple historical product categories | Separate records | Split comma-separated product values and link through OBSERVATION_PRODUCT |
| Multiple price groups | Separate price-tier records | Transform cc1 and cc2 into rows |

## 7. Design Assumptions

1. Internal identifiers will be generated for entities requiring primary keys.
2. The original World Bank ID will be preserved as source_record_id but will not be assumed unique.
3. The sending and receiving countries jointly identify a corridor.
4. Each provider belongs to one provider type in this logical design.
5. Each service observation may contain multiple payment instruments.
6. Historical service observations may contain multiple product categories. The product field is unavailable from Q2 2016 onward.
7. Each service observation may contain multiple price tiers.
8. Optional source values will remain optional in the target design where appropriate.
9. The five unexplained supplementary columns will remain preserved in the raw source until their meaning is confirmed.
10. The dataset represents remittance service offerings and pricing observations, not individual customers' actual remittance transactions.

## 8. Conclusion

The data dictionary defines the entities, attributes, keys, relationships and constraints of the Digital Remittance System's logical data model.

The structure supports data integrity, reduces duplication and provides a clear foundation for the logical ERD and subsequent Oracle database implementation.

## 9. Physical Oracle Database Design

The physical database will be implemented in Oracle Database 21c.
Surrogate identifiers use generated identity columns where appropriate.
Text sizes are based on observed source values with additional capacity.
Missing source values will be stored as NULL rather than converted to zero.

### 9.1 COUNTRY

Purpose: Stores country names and World Bank classifications. The ISO
alpha-3 country code is used as the natural primary key because it
identifies each country.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| country_code | VARCHAR2(3 CHAR) | NOT NULL | PK, CHECK | ISO alpha-3 identifier; exactly three uppercase letters after cleaning. |
| country_name | VARCHAR2(30 CHAR) | NOT NULL | None | Stores the country name with room beyond observed values. |
| region | VARCHAR2(60 CHAR) | NULL | None | Stores World Bank geographical region. |
| income_group | VARCHAR2(30 CHAR) | NULL | None | Stores World Bank income classification. |
| lending_category | VARCHAR2(10 CHAR) | NULL | None | Stores World Bank lending classification. |
| g8_g20_status | VARCHAR2(10 CHAR) | NULL | None | Stores source membership classification. |

The country code is the primary key because it is a stable natural
identifier. Optional classifications remain nullable because they may
not be available for every country.

### 9.2 PERIOD

Purpose: Stores the reporting periods used by the World Bank dataset.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| period_id | NUMBER GENERATED ALWAYS AS IDENTITY | NOT NULL | PK | Surrogate identifier for each reporting period. |
| period_label | VARCHAR2(7 CHAR) | NOT NULL | UQ | Stores labels such as 2016_2Q; unique reporting period. |

A surrogate primary key provides a compact identifier for relationships.
The original period label has a unique constraint to prevent duplicate
period definitions.

### 9.3 PROVIDER_TYPE

Purpose: Stores categories of remittance service providers.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| provider_type_id | NUMBER GENERATED ALWAYS AS IDENTITY | NOT NULL | PK | Surrogate identifier for provider type. |
| provider_type_name | VARCHAR2(50 CHAR) | NOT NULL | UQ | Stores provider classifications such as Bank or MTO. |

The generated identifier avoids using descriptive text as a foreign key.
The provider type name must be unique to avoid duplicate categories.


### 9.4 PROVIDER

Purpose: Stores remittance service provider names and their classifications.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| provider_id | NUMBER GENERATED ALWAYS AS IDENTITY | NOT NULL | PK | Surrogate identifier for each provider. |
| provider_name | VARCHAR2(60 CHAR) | NOT NULL | None | Stores provider names; observed maximum length is 49 characters. |
| provider_type_id | NUMBER | NOT NULL | FK | References the provider's classification in PROVIDER_TYPE. |

The surrogate key avoids relying on provider names as identifiers.
Provider names are not assumed unique because names alone may not
reliably distinguish provider records.

### 9.5 CORRIDOR

Purpose: Represents a remittance route between a sending country and
a receiving country.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| corridor_id | NUMBER GENERATED ALWAYS AS IDENTITY | NOT NULL | PK | Surrogate identifier for each corridor. |
| source_corridor_code | VARCHAR2(6 CHAR) | NULL | None | Preserves the original source corridor code. |
| sending_country_code | VARCHAR2(3 CHAR) | NOT NULL | FK | References the sending country in COUNTRY. |
| receiving_country_code | VARCHAR2(3 CHAR) | NOT NULL | FK | References the receiving country in COUNTRY. |

A composite unique constraint on sending_country_code and
receiving_country_code prevents duplicate corridor combinations. A CHECK
constraint ensures that the sending and receiving country codes differ.
A surrogate key provides a stable identifier for service observations.

### 9.6 SERVICE_OBSERVATION

Purpose: Stores each observed remittance service offering for a provider,
reporting period and corridor.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| observation_id | NUMBER GENERATED ALWAYS AS IDENTITY | NOT NULL | PK | Internal identifier for each observation. |
| source_record_id | VARCHAR2(10 CHAR) | NOT NULL | None | Preserves the original World Bank record identifier; it is not unique. |
| period_id | NUMBER | NOT NULL | FK | References PERIOD. |
| provider_id | NUMBER | NOT NULL | FK | References PROVIDER. |
| corridor_id | NUMBER | NOT NULL | FK | References CORRIDOR. |
| access_point | VARCHAR2(40 CHAR) | NULL | None | Stores the service access channel or historical sending location. |
| speed_actual | VARCHAR2(30 CHAR) | NULL | None | Stores the reported time required for funds to become available. |
| receiving_network_coverage | VARCHAR2(20 CHAR) | NULL | None | Stores the receiving-country network coverage classification. |
| pickup_location | VARCHAR2(40 CHAR) | NULL | None | Stores the reported location for receiving funds. |
| pickup_method | VARCHAR2(50 CHAR) | NULL | None | Stores the reported method for collecting funds. |
| observation_date | DATE | NOT NULL | None | Stores the date on which the service information was collected. |
| interbank_exchange_rate | NUMBER(28,18) | NULL | None | Preserves the observed interbank exchange rate precision. |
| transparent | VARCHAR2(3 CHAR) | NULL | CHECK | Stores whether the provider disclosed its applied exchange rate. |

The observation identifier is generated internally because the source ID
is repeated in five records. The provider, period and corridor foreign
keys are mandatory because each observation belongs to one of each.

The observation date is mandatory because all 253,960 source records
contain a date. Optional descriptive and numeric source attributes
remain nullable. The transparent column will accept normalized YES or NO
values only.

### 9.7 PRICE_TIER

Purpose: Stores the two surveyed price groups associated with a service
observation. Each source observation can have tier 1, tier 2 or both.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| price_tier_id | NUMBER GENERATED ALWAYS AS IDENTITY | NOT NULL | PK | Surrogate identifier for each price tier. |
| observation_id | NUMBER | NOT NULL | FK | References the service observation to which the price belongs. |
| tier_number | NUMBER(1) | NOT NULL | CHECK | Identifies source price group 1 or 2. |
| denomination_amount | NUMBER(8,2) | NULL | None | Surveyed transfer amount in USD. |
| local_currency_amount | NUMBER(18,2) | NULL | None | Surveyed amount in the sending country's local currency. |
| local_currency_code | VARCHAR2(3 CHAR) | NULL | None | Currency code associated with the local amount. |
| local_currency_fee | NUMBER(18,9) | NULL | None | Fee in local currency, preserving observed decimal precision. |
| provider_exchange_rate | NUMBER(28,20) | NULL | None | Exchange rate applied by the provider. |
| exchange_rate_margin | NUMBER(22,17) | NULL | None | Percentage difference between provider and interbank rates. |
| total_cost_percentage | NUMBER(22,17) | NULL | None | Total transaction cost as a percentage. |

A composite unique constraint on observation_id and tier_number prevents
duplicate price groups for the same observation. A CHECK constraint restricts
tier_number to 1 or 2. Numeric columns preserve the maximum observed
decimal precision. Missing source values remain NULL.

### 9.8 PAYMENT_INSTRUMENT

Purpose: Stores distinct payment instruments reported in the current
World Bank dataset.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| payment_instrument_id | NUMBER GENERATED ALWAYS AS IDENTITY | NOT NULL | PK | Surrogate identifier for each payment instrument. |
| instrument_name | VARCHAR2(60 CHAR) | NOT NULL | UQ | Stores normalized instrument names, such as Cash or Credit card. |

A surrogate key provides a stable reference for the junction table.
A unique constraint on instrument_name prevents duplicate categories.

### 9.9 OBSERVATION_PAYMENT_INSTRUMENT

Purpose: Resolves the many-to-many relationship between service
observations and payment instruments.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| observation_id | NUMBER | NOT NULL | PK, FK | References SERVICE_OBSERVATION. |
| payment_instrument_id | NUMBER | NOT NULL | PK, FK | References PAYMENT_INSTRUMENT. |

The two columns form a composite primary key. This prevents the same
payment instrument from being associated more than once with the same
observation. Both foreign keys are mandatory because every junction
record must reference an existing observation and instrument.

### 9.10 OBSERVATION_NOTE

Purpose: Stores additional information associated with a service
observation. Historical and current source sheets contain note fields.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| note_id | NUMBER GENERATED ALWAYS AS IDENTITY | NOT NULL | PK | Surrogate identifier for each note. |
| observation_id | NUMBER | NOT NULL | FK | References the associated service observation. |
| note_type | VARCHAR2(20 CHAR) | NOT NULL | CHECK | Identifies the source note field, such as NOTE1 or NOTE2. |
| note_text | VARCHAR2(500 CHAR) | NULL | None | Stores note text; provides capacity beyond the observed maximum of 421 characters. |

The generated note identifier allows an observation to have multiple
notes. The note_type check constraint will restrict values to NOTE1
and NOTE2. Empty or missing source notes will not create note records.

### 9.11 PRODUCT

Purpose: Stores distinct product categories found in the historical
World Bank dataset. This source field was discontinued from Q2 2016.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| product_id | NUMBER GENERATED ALWAYS AS IDENTITY | NOT NULL | PK | Surrogate identifier for each product category. |
| product_name | VARCHAR2(50 CHAR) | NOT NULL | UQ | Stores a normalized historical product category; observed maximum length is 41 characters. |

A generated identifier provides a stable reference for historical
product associations. A unique constraint prevents duplicate product
categories. Product values are not treated as payment instruments.

### 9.12 OBSERVATION_PRODUCT

Purpose: Resolves the many-to-many relationship between service
observations and historical product categories.

| Column | Oracle Data Type | Nullability | Constraint | Justification |
|---|---|---|---|---|
| observation_id | NUMBER | NOT NULL | PK, FK | References SERVICE_OBSERVATION. |
| product_id | NUMBER | NOT NULL | PK, FK | References PRODUCT. |

The two columns form a composite primary key, preventing duplicate
associations between an observation and a product category. Both
foreign keys are mandatory. Only observations with historical product
values will have associated records.


## 10. Third Normal Form (3NF) Justification

The physical design follows Third Normal Form (3NF). Each table has a
primary key, every non-key attribute depends on the whole key, and
non-key attributes do not depend on other non-key attributes.

| Table | 3NF Justification |
|---|---|
| COUNTRY | Country attributes depend on country_code. Country details are stored once rather than repeated for every corridor. |
| PERIOD | period_label depends only on period_id. |
| PROVIDER_TYPE | provider_type_name depends only on provider_type_id. |
| PROVIDER | provider_name and provider_type_id depend on provider_id. Provider classification details are stored separately. |
| CORRIDOR | Sending and receiving country references depend on corridor_id. Country descriptions remain in COUNTRY. |
| SERVICE_OBSERVATION | Observation attributes depend on observation_id. Provider, period and corridor details are referenced through foreign keys rather than duplicated. |
| PRICE_TIER | Price attributes depend on the individual price-tier key. The observation and tier combination is unique. |
| PAYMENT_INSTRUMENT | instrument_name depends only on payment_instrument_id. |
| OBSERVATION_PAYMENT_INSTRUMENT | The composite key represents each observation-instrument association without repeating descriptive details. |
| OBSERVATION_NOTE | Note type and text depend on note_id. Multiple notes are stored as separate records. |
| PRODUCT | product_name depends only on product_id. |
| OBSERVATION_PRODUCT | The composite key represents each observation-product association without repeating product descriptions. |

The separate COUNTRY, PROVIDER_TYPE, PERIOD, PAYMENT_INSTRUMENT and
PRODUCT tables reduce repeated descriptive data. The junction tables
resolve many-to-many relationships. PRICE_TIER and OBSERVATION_NOTE
allow multiple related records without adding repeating groups to
SERVICE_OBSERVATION.

## 11. Foreign-Key Deletion Rules

The following deletion rules will be implemented and documented in the
Oracle ERD. In Oracle, NO ACTION is the default behavior, so its foreign
keys will omit an ON DELETE clause. CASCADE will be explicitly declared
for the dependent relationships listed below.

| Parent Table | Child Table | Foreign-Key Column(s) | ON DELETE Rule | Reason |
|---|---|---|---|---|
| COUNTRY | CORRIDOR | sending_country_code | NO ACTION | A country referenced by a corridor must be retained. |
| COUNTRY | CORRIDOR | receiving_country_code | NO ACTION | Prevents deletion of a country used in a corridor. |
| PROVIDER_TYPE | PROVIDER | provider_type_id | NO ACTION | A provider must retain its classification. |
| PERIOD | SERVICE_OBSERVATION | period_id | NO ACTION | A period referenced by observations must be retained. |
| PROVIDER | SERVICE_OBSERVATION | provider_id | NO ACTION | Preserves providers referenced by observations. |
| CORRIDOR | SERVICE_OBSERVATION | corridor_id | NO ACTION | Preserves corridors referenced by observations. |
| SERVICE_OBSERVATION | PRICE_TIER | observation_id | CASCADE | Price tiers have no independent meaning without their observation. |
| SERVICE_OBSERVATION | OBSERVATION_PAYMENT_INSTRUMENT | observation_id | CASCADE | Removes junction records when their observation is deleted. |
| PAYMENT_INSTRUMENT | OBSERVATION_PAYMENT_INSTRUMENT | payment_instrument_id | CASCADE | Removes junction records when an instrument is deleted. |
| SERVICE_OBSERVATION | OBSERVATION_NOTE | observation_id | CASCADE | Notes belong to their observation. |
| SERVICE_OBSERVATION | OBSERVATION_PRODUCT | observation_id | CASCADE | Removes historical product associations when an observation is deleted. |
| PRODUCT | OBSERVATION_PRODUCT | product_id | CASCADE | Removes junction records when a product is deleted. |

### SET NULL Decision

ON DELETE SET NULL is not appropriate for the current logical model.
Every foreign-key column represents a mandatory relationship and is
therefore defined as NOT NULL. Setting any of these foreign keys to NULL
would violate the required relationship.

The design consequently uses CASCADE for dependent records and NO ACTION
for referenced master and parent records. This preserves referential
integrity without weakening mandatory relationships.

### Updating Referenced Keys

Oracle does not support ON UPDATE CASCADE for foreign keys. Primary and
referenced natural keys should therefore be treated as stable identifiers.
If a referenced key must change, the update should be performed through
a controlled transaction that updates dependent records consistently.
Surrogate identifiers reduce the need to change primary keys, while
country codes and other referenced natural keys should be corrected
carefully with referential integrity preserved.

