# Phase V – PL/SQL Test Results

**Project:** Digital Remittance System  
**Student:** Pierrine Nsabimana  
**Student ID:** 26283  
**Group:** D  
**Course:** INSY 8311 – Advanced Oracle PL/SQL  
**PDB:** GROUPD_26283_PIERRINE_DR_DB

## 1. Positive Tests

Script: `tests/01_phase5_tests.sql`

| Test | Expected result | Actual result | Status |
|---|---|---|---|
| Add provider | Provider created successfully | Provider ID returned | PASS |
| Update observation access | Access updated and previous value returned | Previous value: Not available | PASS |
| Add observation note | Note created successfully | Note ID returned | PASS |
| Validate corridor | Existing valid corridor returns 1 | Returned 1 | PASS |
| Get observation cost | Existing price tier cost returned | 8.79 | PASS |
| Get provider average cost | Provider average calculated | 13.5803 | PASS |

## 2. Negative and Invalid-Input Tests

Script: `tests/02_phase5_negative_tests.sql`

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| Empty provider name | Rejected | Rejected | PASS |
| Invalid provider type | Rejected | Rejected | PASS |
| Missing observation during update | Rejected | Rejected | PASS |
| Invalid note type | Rejected | Rejected | PASS |
| Missing observation when adding note | Rejected | Rejected | PASS |
| Nonexistent corridor | Returns 0 | Returned 0 | PASS |
| Invalid price tier | Rejected | Rejected | PASS |
| Missing price tier | Rejected | Rejected | PASS |
| Provider without pricing | Rejected | Rejected | PASS |

## 3. Transaction and Rollback Verification

The positive test script uses a SAVEPOINT and rolls back its test changes.

Verification queries checked whether the test provider and test note remained in the database.

| Verification | Expected result | Actual result | Status |
|---|---:|---:|---|
| Test provider remaining | 0 | 0 | PASS |
| Test note remaining | 0 | 0 | PASS |

This confirms that the test records were removed by rollback.

## 4. Package and Explicit Cursor Test

Package: `PKG_PROVIDER_ANALYTICS`

Public procedure: `PRC_BULK_PROVIDER_COST_REPORT`

The procedure uses an explicit cursor with BULK COLLECT and a LIMIT of 500 to process provider pricing data in batches.

| Measure | Actual result |
|---|---:|
| Pricing rows processed | 506,643 |
| Overall average cost | 5.7127 |

Execution completed successfully.

## 5. Analytical Query Tests

| Script | Business purpose | Result |
|---|---|---|
| `01_provider_cost_ranking.sql` | Rank providers by average remittance cost | PASS |
| `02_provider_previous_observation.sql` | Compare current and previous observation costs | PASS |
| `03_running_average_cost.sql` | Calculate running average remittance cost over time | PASS |

The ranking query correctly assigns ranks, including shared ranks for tied values. The previous-observation query returns the previous average and cost difference. The running-average query calculates cumulative averages across periods.

## 6. Compilation Verification

Compilation was checked using Oracle's `USER_OBJECTS` and `USER_ERRORS` views while connected as `PIERRINE_ADMIN` to `GROUPD_26283_PIERRINE_DR_DB`.

| Object | Type | Status |
|---|---|---|
| FN_VALIDATE_CORRIDOR | FUNCTION | VALID |
| FN_GET_OBSERVATION_COST | FUNCTION | VALID |
| FN_GET_PROVIDER_AVG_COST | FUNCTION | VALID |
| PRC_ADD_PROVIDER | PROCEDURE | VALID |
| PRC_UPDATE_OBSERVATION_ACCESS | PROCEDURE | VALID |
| PRC_ADD_OBSERVATION_NOTE | PROCEDURE | VALID |
| PKG_PROVIDER_ANALYTICS | PACKAGE | VALID |
| PKG_PROVIDER_ANALYTICS | PACKAGE BODY | VALID |

The `USER_ERRORS` query returned no rows, confirming zero compilation errors.

## 7. Overall Result

All implemented Phase V procedures, functions, package components, analytical queries, positive tests, and negative-input tests executed successfully.

Transaction rollback was verified by confirming that both test records were absent after rollback.

All eight PL/SQL objects were confirmed VALID, with no compilation errors.

## Failed Transaction and Rollback Verification

Script: `tests/03_phase5_transaction_rollback.sql`

| Test | Expected result | Actual result |
|---|---|---|
| Initial provider insertion | Succeed | PASS |
| Invalid provider insertion | Raise application error -20001 | PASS |
| Rollback to savepoint | Remove the initial insertion | PASS |
| Verify test provider count | 0 remaining records | PASS |

**Conclusion:** The failed operation was handled correctly, and the caller successfully rolled back the earlier change. No test provider remained in the database.
