# Phase V – Advanced PL/SQL Programming

**Project:** Digital Remittance System  
**Student:** Pierrine Nsabimana  
**Student ID:** 26283  
**Group:** D  
**Course:** INSY 8311 – Advanced Oracle PL/SQL  
**PDB:** groupd_26283_pierrine_dr_db

## 1. Design Questions

### 1. Which business problem does each procedure and function solve, and why should that logic live in the database?

The procedures manage the RPW provider directory and observation notes:
- `prc_add_provider`: registers a provider under an existing provider type.
- `prc_update_observation_access`: updates an observation's access point and returns its previous value.
- `prc_add_observation_note`: records a NOTE1 or NOTE2 against an existing observation.
- `pkg_provider_analytics.prc_bulk_provider_cost_report`: processes provider pricing observations in batches and displays provider-level average costs using bulk processing.

The functions:
- `fn_validate_corridor`: checks whether a corridor exists and is valid.
- `fn_get_observation_cost`: retrieves the total cost percentage for a specified observation and price tier.
- `fn_get_provider_avg_cost`: calculates a provider's average remittance cost.

These rules belong in the database because they operate directly on database records, enforce consistent validation, and can be reused by different applications.

### 2. How will your code keep working if a column's data type or size changes?

Where possible, PL/SQL variables and parameters will use `%TYPE` to inherit the data type and size of their corresponding table columns. Row structures will use `%ROWTYPE` where appropriate. This reduces hard-coded data type dependencies.

### 3. Which values might change, and how will you avoid writing them directly into code?

Business values such as provider types, country codes, observation periods, note types and price tiers are stored in database tables or validated against existing records. They will be looked up rather than assumed. The valid note types and price tiers remain aligned with the table constraints.

### 4. Which Oracle errors can each subprogram raise, and how will you make messages understandable?

The code handles missing records (`NO_DATA_FOUND`), duplicate or constraint violations (`DUP_VAL_ON_INDEX`), invalid inputs (`VALUE_ERROR`), and unexpected database errors (`OTHERS`). Custom validation errors use clear application messages through `RAISE_APPLICATION_ERROR`.

### 5. Where should COMMIT happen?

The calling program controls COMMIT and ROLLBACK. Procedures do not commit internally, allowing callers to combine multiple operations into one transaction or undo them if a later operation fails.

### 6. What does each window-function result tell you?

The analytics queries answer these business questions:
1. How do providers rank by average remittance cost within each corridor?
2. How does a provider's latest observed cost compare with its previous observation?
3. How does the average cost evolve over time through a running average?

These results can help identify comparatively expensive providers, changing prices and longer-term cost trends.

### 7. How will you prove every object compiled?

After running the scripts, query `USER_OBJECTS` and `USER_ERRORS`. All created procedures, functions, packages and triggers must have `VALID` status and no compilation errors.

### 8. What naming convention will you use?

- Procedures: `prc_`
- Functions: `fn_`
- Packages: `pkg_`
- Cursors: `cur_`
- Exceptions: `ex_`
- Parameters: `p_`
- Local variables: `v_`
- Constants: `c_`

Consistent naming makes the code easier to read, test, maintain and defend.

## 2. Transaction and Error-Handling Strategy

Procedures do not commit independently. The caller controls the transaction. Operations that form one logical task are grouped together; failures are handled with appropriate rollback by the caller.

Every subprogram validates its inputs, handles expected Oracle exceptions, and returns understandable error messages. Unexpected errors are re-raised with context rather than silently ignored.

## 3. Testing Strategy

Each procedure and function will be tested with:
- Valid inputs.
- Boundary cases, including missing optional values where permitted.
- Invalid inputs and nonexistent identifiers.
- Expected results compared with actual results.

Transaction tests will verify that a failed multi-step operation can be rolled back without leaving partial changes.

## 4. Dataset Scope

The selected World Bank Remittance Prices Worldwide dataset contains service-provider pricing observations. It does not contain individual consumer transfers, wallet balances or customer accounts. The Phase V procedures, functions and analytics therefore operate on the actual provider, corridor, observation and price-tier data.
