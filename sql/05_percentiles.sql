-- 05 - What does a typical trip look like per borough, and how long is the tail?
-- Method: PERCENTILE_CONT at 50/90/99 on trip duration and distance, by pickup borough.
-- Watch: the mean is useless here; the p99 is 5x the median and pulls every average upward.
SELECT
    z.borough,
    count(*)                                                                   AS trips,
    round(quantile_cont(date_diff('minute', t.tpep_pickup_datetime, t.tpep_dropoff_datetime), 0.5), 1)  AS p50_minutes,
    round(quantile_cont(date_diff('minute', t.tpep_pickup_datetime, t.tpep_dropoff_datetime), 0.9), 1)  AS p90_minutes,
    round(quantile_cont(date_diff('minute', t.tpep_pickup_datetime, t.tpep_dropoff_datetime), 0.99), 1) AS p99_minutes,
    round(quantile_cont(t.trip_distance, 0.5), 2)                              AS p50_miles,
    round(quantile_cont(t.trip_distance, 0.9), 2)                              AS p90_miles
FROM trips t
JOIN zones z ON t.PULocationID = z.location_id
WHERE t.tpep_dropoff_datetime > t.tpep_pickup_datetime
GROUP BY 1
ORDER BY trips DESC;
