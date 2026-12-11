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
| sending_network_coverage | | Extent of provider network in the sending country | No | No |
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
| sending network coverage | SERVICE_OBSERVATION | sending_network_coverage |
| pickup location | SERVICE_OBSERVATION | pickup_location |
| pickup method | SERVICE_OBSERVATION | pickup_method |
| date | SERVICE_OBSERVATION | observation_date |
| corridor | CORRIDOR | source_corridor_code |
| product | PRODUCT and OBSERVATION_PRODUCT | Historical field; split comma-separated values into individual product categories and link them to observations. Not present from Q2 2016 onward. |
| Unnamed: 42–46 | Unresolved | Supplementary fields populated in 6,470 records from 2025_3Q; preserve and investigate before mapping |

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
