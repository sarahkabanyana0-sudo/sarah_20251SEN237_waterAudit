CREATE TABLE districts (
    district_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    district_name VARCHAR2(100) NOT NULL UNIQUE
);

CREATE TABLE zones (
    zone_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    district_id   NUMBER NOT NULL REFERENCES districts(district_id),
    zone_name     VARCHAR2(100) NOT NULL,
    CONSTRAINT uq_zone_district UNIQUE (district_id, zone_name)
);

CREATE TABLE meters (
    meter_code    VARCHAR2(30) PRIMARY KEY,
    zone_id       NUMBER NOT NULL REFERENCES zones(zone_id),
    installed_date DATE
);

CREATE TABLE meter_audit_records (
    record_id       VARCHAR2(30) PRIMARY KEY,
    meter_code      VARCHAR2(30) NOT NULL REFERENCES meters(meter_code),
    reading_date    DATE NOT NULL,
    audit_date      DATE NOT NULL,
    volume_supplied NUMBER(12, 2) CHECK (volume_supplied >= 0),
    volume_billed   NUMBER(12, 2) CHECK (volume_billed >= 0),
    status_flag     VARCHAR2(50)
);
