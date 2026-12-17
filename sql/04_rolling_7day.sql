-- 04 - What does a normal week look like, and which days break it?
-- Method: daily trip counts, then a 7-day moving average with an explicit window frame,
--         and the day-over-day change against that average.
-- Watch: the first six days have a short frame, so their average is not comparable yet.
WITH daily AS (
    SELECT date_trunc('day', tpep_pickup_datetime)::DATE AS trip_date, count(*) AS trips
    FROM trips
    WHERE tpep_pickup_datetime >= TIMESTAMP '2025-01-01'
      AND tpep_pickup_datetime <  TIMESTAMP '2025-04-01'
    GROUP BY 1
)
SELECT
    trip_date,
    trips,
    round(avg(trips) OVER (ORDER BY trip_date
          ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 0)       AS moving_avg_7d,
    trips - lag(trips) OVER (ORDER BY trip_date)              AS change_vs_prev_day,
    round(100.0 * (trips - avg(trips) OVER (ORDER BY trip_date
          ROWS BETWEEN 6 PRECEDING AND CURRENT ROW))
          / avg(trips) OVER (ORDER BY trip_date
          ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 1)       AS pct_vs_7d_avg
FROM daily
ORDER BY trip_date;
