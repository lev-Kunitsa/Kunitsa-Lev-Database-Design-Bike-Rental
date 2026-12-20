-- До пяти моделей с максимальной суммой начислений за сентябрь.
CREATE OR REPLACE VIEW bike.september_top AS
WITH totals AS (
    SELECT b.model_id, count(*) AS trips, sum(r.fee) AS billed
    FROM bike.rental r
    JOIN bike.bicycle b USING (bike_id)
    WHERE r.started_at >= '2025-09-01' AND r.started_at < '2025-10-01'
      AND r.ended_at IS NOT NULL
    GROUP BY b.model_id
)
SELECT m.title, t.trips, t.billed,
       round(100 * t.billed / NULLIF(sum(t.billed) OVER (), 0), 2) AS share_pct
FROM totals t JOIN bike.model m USING (model_id)
ORDER BY billed DESC, m.model_id
LIMIT 5;

SELECT * FROM bike.september_top;
