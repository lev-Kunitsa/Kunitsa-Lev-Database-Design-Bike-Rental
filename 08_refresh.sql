BEGIN ISOLATION LEVEL REPEATABLE READ;
TRUNCATE mart.fact_rental, mart.dim_day, mart.dim_customer, mart.dim_station, mart.dim_bike;
INSERT INTO mart.dim_day
SELECT d::date, extract(year FROM d), extract(month FROM d)
FROM generate_series(
    (SELECT min(started_at)::date::timestamp FROM bike.rental),
    (SELECT max(started_at)::date::timestamp FROM bike.rental),
    interval '1 day') AS days(d);
INSERT INTO mart.dim_customer SELECT customer_id, full_name FROM bike.customer;
INSERT INTO mart.dim_station SELECT station_id, address FROM bike.station;
INSERT INTO mart.dim_bike
SELECT b.bike_id, b.serial_no, m.title, c.title
FROM bike.bicycle b JOIN bike.model m USING (model_id)
JOIN bike.category c USING (category_id);

INSERT INTO mart.fact_rental
SELECT r.rental_id, started_at::date, customer_id, station_id, bike_id,
       extract(epoch FROM ended_at-started_at), fee, coalesce(p.total,0)
FROM bike.rental r
LEFT JOIN (
    SELECT rental_id, sum(amount) AS total FROM bike.payment GROUP BY rental_id
) p USING (rental_id)
WHERE ended_at IS NOT NULL;
COMMIT;

SELECT category, count(*) AS trips, sum(billed) AS billed,
       sum(paid) AS paid, sum(billed-paid) AS balance
FROM mart.fact_rental JOIN mart.dim_bike USING (bike_id)
GROUP BY category ORDER BY balance DESC;
