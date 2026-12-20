BEGIN;
SET LOCAL search_path = bike, public;
INSERT INTO category VALUES (1,'Городской'),(2,'Горный'),(3,'Электрический');
INSERT INTO model VALUES (1,'Вега',1),(2,'Турист',1),(3,'Алтай',2),(4,'Импульс',3);
INSERT INTO station VALUES (1,'Набережная, 5'),(2,'Парк, 1'),(3,'Площадь Мира, 8');
INSERT INTO customer
SELECT i, 'Клиент ' || i, '+7' || (9000000000+i) FROM generate_series(1,2000) i;
INSERT INTO bicycle
SELECT i, 'ВЛ-' || i, 1+i%4 FROM generate_series(1,400) i;

-- По одной выдаче на велосипед в день, с января по октябрь.
WITH trips AS (
    SELECT i, d, timestamp '2025-01-01 08:00' + d*interval '1 day'
           + (i*13+d*7)%600*interval '1 minute' AS t
    FROM generate_series(0,299) d CROSS JOIN generate_series(1,400) i
)
INSERT INTO rental (bike_id,customer_id,station_id,started_at,ended_at,fee)
SELECT i, 1+(i-1+397*d)%2000, 1+(i+d)%3, t,
       t+(30+(i+d)%90)*interval '1 minute', 100+25*(i%4)+5*((i+d)%30)
FROM trips ORDER BY d,i;

-- Каждая десятая поездка без платежа, часть счетов оплачена в два приёма.
INSERT INTO payment (rental_id,paid_at,amount)
SELECT rental_id, ended_at, CASE WHEN rental_id%3=0 THEN fee/2 ELSE fee END
FROM rental WHERE rental_id%10<>0
UNION ALL
SELECT rental_id, ended_at+interval '5 minutes', fee/2
FROM rental WHERE rental_id%10<>0 AND rental_id%3=0 AND rental_id%7<>0;

INSERT INTO rental (bike_id,customer_id,station_id,started_at)
VALUES (1,1,1,'2025-10-28 09:00');
COMMIT;
ANALYZE bike.rental;
ANALYZE bike.payment;
