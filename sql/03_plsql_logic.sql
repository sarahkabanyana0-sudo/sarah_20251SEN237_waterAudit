-- Function: Calculate water loss (supplied minus billed) for a record
CREATE OR REPLACE FUNCTION fn_calculate_water_loss (
    p_supplied IN NUMBER,
    p_billed   IN NUMBER
) RETURN NUMBER IS
BEGIN
    RETURN NVL(p_supplied, 0) - NVL(p_billed, 0);
END fn_calculate_water_loss;
/

-- Audit summary log table for PL/SQL runs
CREATE TABLE audit_run_log (
    log_id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    run_timestamp  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    total_records  NUMBER NOT NULL,
    date_anomalies NUMBER NOT NULL,
    total_loss     NUMBER(14, 2) NOT NULL
);

-- Procedure: Summarize audit metrics and record a run in audit_run_log
CREATE OR REPLACE PROCEDURE sp_log_audit_summary IS
    v_total_records  NUMBER;
    v_date_anomalies NUMBER;
    v_total_loss     NUMBER(14, 2);
BEGIN
    SELECT COUNT(*),
           NVL(SUM(fn_calculate_water_loss(volume_supplied, volume_billed)), 0)
    INTO v_total_records, v_total_loss
    FROM meter_audit_records;

    SELECT COUNT(*)
    INTO v_date_anomalies
    FROM meter_audit_records
    WHERE audit_date < reading_date;

    INSERT INTO audit_run_log (total_records, date_anomalies, total_loss)
    VALUES (v_total_records, v_date_anomalies, v_total_loss);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Logged audit run -> Records: ' || v_total_records ||
                         ', Date anomalies: ' || v_date_anomalies ||
                         ', Total loss: ' || v_total_loss);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error in sp_log_audit_summary: ' || SQLERRM);
        RAISE;
END sp_log_audit_summary;
/
