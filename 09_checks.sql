DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM mart.fact_rental f FULL JOIN (
            SELECT r.rental_id, r.fee, coalesce(sum(p.amount),0) AS paid
            FROM bike.rental r LEFT JOIN bike.payment p USING (rental_id)
            WHERE ended_at IS NOT NULL GROUP BY r.rental_id
        ) src USING (rental_id)
        WHERE (f.billed,f.paid) IS DISTINCT FROM (src.fee,src.paid)
    ) THEN RAISE EXCEPTION 'Расхождение витрины с журналом'; END IF;

    BEGIN
        INSERT INTO bike.rental (bike_id, customer_id, station_id, started_at)
        VALUES (1,2,1,'2025-10-28 10:00');
        RAISE EXCEPTION 'Принята повторная выдача';
    EXCEPTION WHEN exclusion_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO bike.payment (rental_id,paid_at,amount) VALUES (1,now(),-1);
        RAISE EXCEPTION 'Принят отрицательный платёж';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
END $$;

-- Проверяем тот же рейтинг, что и в 03_top.sql.
BEGIN;
UPDATE bike.rental SET fee = 0
WHERE started_at >= '2025-09-01' AND started_at < '2025-10-01'
  AND ended_at IS NOT NULL;

DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM bike.september_top)
       OR EXISTS (SELECT FROM bike.september_top
                  WHERE billed IS DISTINCT FROM 0 OR share_pct IS NOT NULL)
    THEN RAISE EXCEPTION 'При бесплатных арендах ожидаются нулевые начисления и NULL в доле';
    END IF;
    RAISE NOTICE 'Проверки пройдены';
END $$;
ROLLBACK;
