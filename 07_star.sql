BEGIN;
CREATE SCHEMA mart;
CREATE TABLE mart.dim_day (
    day_id date PRIMARY KEY,
    year_no int NOT NULL,
    month_no int NOT NULL CHECK (month_no BETWEEN 1 AND 12)
);
CREATE TABLE mart.dim_customer (customer_id int PRIMARY KEY, full_name text NOT NULL);
CREATE TABLE mart.dim_station (station_id int PRIMARY KEY, address text NOT NULL);
CREATE TABLE mart.dim_bike (
    bike_id int PRIMARY KEY, serial_no text NOT NULL,
    model text NOT NULL, category text NOT NULL
);
CREATE TABLE mart.fact_rental (
    rental_id bigint PRIMARY KEY,
    day_id date NOT NULL REFERENCES mart.dim_day,
    customer_id int NOT NULL REFERENCES mart.dim_customer,
    station_id int NOT NULL REFERENCES mart.dim_station,
    bike_id int NOT NULL REFERENCES mart.dim_bike,
    duration_sec numeric NOT NULL CHECK (duration_sec > 0),
    billed numeric(10,2) NOT NULL,
    paid numeric NOT NULL
);
COMMIT;
