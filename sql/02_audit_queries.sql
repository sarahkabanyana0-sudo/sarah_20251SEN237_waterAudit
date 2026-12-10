-- Estimated water loss by district and zone
SELECT
    d.district_name,
    z.zone_name,
    COUNT(r.record_id) AS audit_count,
    SUM(NVL(r.volume_supplied, 0)) AS total_supplied,
    SUM(NVL(r.volume_billed, 0)) AS total_billed,
    SUM(NVL(r.volume_supplied, 0) - NVL(r.volume_billed, 0)) AS estimated_loss
FROM meter_audit_records r
JOIN meters m ON r.meter_code = m.meter_code
JOIN zones z ON m.zone_id = z.zone_id
JOIN districts d ON z.district_id = d.district_id
GROUP BY d.district_name, z.zone_name
ORDER BY estimated_loss DESC;

-- Flag records where audit_date precedes reading_date
SELECT record_id, meter_code, reading_date, audit_date
FROM meter_audit_records
WHERE audit_date < reading_date;

-- PL/SQL check for total audit rows and anomalous dates
SET SERVEROUTPUT ON
DECLARE
    v_total_records NUMBER;
    v_date_anomalies NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total_records FROM meter_audit_records;
    SELECT COUNT(*) INTO v_date_anomalies
    FROM meter_audit_records
    WHERE audit_date < reading_date;

    DBMS_OUTPUT.PUT_LINE('Total audit records: ' || v_total_records);
    DBMS_OUTPUT.PUT_LINE('Date anomalies: ' || v_date_anomalies);
END;
/
