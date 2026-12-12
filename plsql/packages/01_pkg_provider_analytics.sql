-- Project: Digital Remittance System
-- Student: Pierrine Nsabimana | ID: 26283 | Group: D
-- Course: INSY 8311 | Phase V
-- Purpose: Group provider analytics and bulk-process pricing observations.

CREATE OR REPLACE PACKAGE pkg_provider_analytics AS
    PROCEDURE prc_bulk_provider_cost_report;
END pkg_provider_analytics;
/

CREATE OR REPLACE PACKAGE BODY pkg_provider_analytics AS

    -- Private helper: not visible outside this package.
    FUNCTION fn_safe_average (
        p_total NUMBER,
        p_count NUMBER
    ) RETURN NUMBER
    IS
    BEGIN
        IF p_count = 0 THEN
            RETURN NULL;
        END IF;
        RETURN p_total / p_count;
    END fn_safe_average;

    PROCEDURE prc_bulk_provider_cost_report
    IS
        CURSOR cur_provider_cost IS
            SELECT p.provider_name,
                   pt.total_cost_percentage
            FROM provider p
            JOIN service_observation so
              ON so.provider_id = p.provider_id
            JOIN price_tier pt
              ON pt.observation_id = so.observation_id
            WHERE pt.total_cost_percentage IS NOT NULL
            ORDER BY p.provider_name;

        TYPE t_cost_rows IS TABLE OF cur_provider_cost%ROWTYPE;
        v_rows t_cost_rows;
        v_total NUMBER := 0;
        v_count NUMBER := 0;
        v_provider VARCHAR2(60);
        v_provider_total NUMBER := 0;
        v_provider_count NUMBER := 0;
    BEGIN
        OPEN cur_provider_cost;

        LOOP
            FETCH cur_provider_cost
            BULK COLLECT INTO v_rows LIMIT 500;

            EXIT WHEN v_rows.COUNT = 0;

            FOR i IN 1 .. v_rows.COUNT LOOP
                IF v_provider IS NULL THEN
                    v_provider := v_rows(i).provider_name;
                END IF;

                IF v_rows(i).provider_name <> v_provider THEN
                    DBMS_OUTPUT.PUT_LINE(
                        v_provider || ' average cost: ' ||
                        TO_CHAR(fn_safe_average(v_provider_total, v_provider_count),
                                'FM999990.0000')
                    );

                    v_provider := v_rows(i).provider_name;
                    v_provider_total := 0;
                    v_provider_count := 0;
                END IF;

                v_provider_total := v_provider_total +
                                    v_rows(i).total_cost_percentage;
                v_provider_count := v_provider_count + 1;
                v_total := v_total + v_rows(i).total_cost_percentage;
                v_count := v_count + 1;
            END LOOP;
        END LOOP;

        IF v_provider_count > 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                v_provider || ' average cost: ' ||
                TO_CHAR(fn_safe_average(v_provider_total, v_provider_count),
                        'FM999990.0000')
            );
        END IF;

        CLOSE cur_provider_cost;

        DBMS_OUTPUT.PUT_LINE('Pricing rows processed: ' || v_count);
        DBMS_OUTPUT.PUT_LINE(
            'Overall average cost: ' ||
            TO_CHAR(fn_safe_average(v_total, v_count), 'FM999990.0000')
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF cur_provider_cost%ISOPEN THEN
                CLOSE cur_provider_cost;
            END IF;
            RAISE_APPLICATION_ERROR(-20051,
                'Bulk provider cost report failed: ' || SQLERRM);
    END prc_bulk_provider_cost_report;

END pkg_provider_analytics;
/
