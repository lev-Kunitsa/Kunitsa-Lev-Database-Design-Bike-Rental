-- История клиента с остатком по каждой аренде.
SELECT r.rental_id, c.full_name, s.address, b.serial_no, r.started_at,
       r.fee, coalesce(sum(p.amount),0) AS paid,
       r.fee-coalesce(sum(p.amount),0) AS balance
FROM bike.rental r
INNER JOIN bike.customer c USING (customer_id)
INNER JOIN bike.station s USING (station_id)
INNER JOIN bike.bicycle b USING (bike_id)
LEFT JOIN bike.payment p USING (rental_id)
WHERE r.customer_id = 1
GROUP BY r.rental_id, c.full_name, s.address, b.serial_no
ORDER BY r.started_at DESC, r.rental_id;
