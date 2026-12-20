BEGIN;
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE SCHEMA bike;
SET LOCAL search_path = bike, public;

CREATE TABLE customer (
    customer_id int PRIMARY KEY,
    full_name text NOT NULL CHECK (trim(full_name) <> ''),
    phone text NOT NULL UNIQUE CHECK (phone ~ '^[+]7[0-9]{10}$')
);
CREATE TABLE station (
    station_id int PRIMARY KEY,
    address text NOT NULL UNIQUE
);
CREATE TABLE category (
    category_id int PRIMARY KEY,
    title text NOT NULL UNIQUE
);
CREATE TABLE model (
    model_id int PRIMARY KEY,
    title text NOT NULL UNIQUE,
    category_id int NOT NULL REFERENCES category
);
CREATE TABLE bicycle (
    bike_id int PRIMARY KEY,
    serial_no text NOT NULL UNIQUE,
    model_id int NOT NULL REFERENCES model
);
-- Время местное, все пункты в одном городе.
CREATE TABLE rental (
    rental_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bike_id int NOT NULL REFERENCES bicycle,
    customer_id int NOT NULL REFERENCES customer,
    station_id int NOT NULL REFERENCES station,
    started_at timestamp NOT NULL,
    ended_at timestamp,
    fee numeric(10,2) CHECK (fee >= 0),
    UNIQUE (bike_id, started_at),
    CHECK (ended_at > started_at),
    CHECK ((ended_at IS NULL) = (fee IS NULL)),
    EXCLUDE USING gist (bike_id WITH =, tsrange(started_at, ended_at, '[)') WITH &&)
);
CREATE TABLE payment (
    payment_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rental_id bigint NOT NULL REFERENCES rental,
    paid_at timestamp NOT NULL,
    amount numeric(10,2) NOT NULL CHECK (amount > 0)
);
CREATE INDEX payment_rental_idx ON payment (rental_id);
COMMIT;
