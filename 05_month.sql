WITH monthly AS (
    SELECT station_id, date_trunc('month',started_at)::date AS month_start,
           sum(fee) AS billed
    FROM bike.rental WHERE ended_at IS NOT NULL
    GROUP BY 1,2
)
SELECT s.address, month_start, billed,
       billed-lag(billed) OVER w AS change_from_previous,
       sum(billed) OVER (w ROWS UNBOUNDED PRECEDING) AS cumulative
FROM monthly JOIN bike.station s USING (station_id)
WINDOW w AS (PARTITION BY station_id ORDER BY month_start)
ORDER BY station_id, month_start;
