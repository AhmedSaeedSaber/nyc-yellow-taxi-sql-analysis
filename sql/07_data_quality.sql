-- 07 - What is wrong with the raw file before anyone reports on it?
-- Method: count each known fault separately, then the trips that pass every rule.
-- Watch: negative fares and zero-distance trips are mostly refunds and cancellations,
--        so they must be excluded from revenue rather than deleted from the file.
WITH flagged AS (
    SELECT
        *,
        (total_amount < 0)                                            AS neg_total,
        (fare_amount  < 0)                                            AS neg_fare,
        (trip_distance <= 0)                                          AS zero_distance,
        (tpep_dropoff_datetime <= tpep_pickup_datetime)                AS bad_times,
        (passenger_count IS NULL)                                     AS missing_passengers,
        (tpep_pickup_datetime < TIMESTAMP '2025-01-01'
         OR tpep_pickup_datetime >= TIMESTAMP '2025-04-01')           AS outside_quarter,
        (PULocationID IS NULL OR DOLocationID IS NULL)                AS missing_zone
    FROM trips
)
SELECT 'negative total_amount'   AS fault, count(*) FILTER (WHERE neg_total)           AS rows_affected, round(100.0*count(*) FILTER (WHERE neg_total)/count(*),2)           AS pct FROM flagged
UNION ALL SELECT 'negative fare_amount',        count(*) FILTER (WHERE neg_fare),            round(100.0*count(*) FILTER (WHERE neg_fare)/count(*),2)            FROM flagged
UNION ALL SELECT 'zero or negative distance',   count(*) FILTER (WHERE zero_distance),       round(100.0*count(*) FILTER (WHERE zero_distance)/count(*),2)       FROM flagged
UNION ALL SELECT 'dropoff before pickup',       count(*) FILTER (WHERE bad_times),           round(100.0*count(*) FILTER (WHERE bad_times)/count(*),2)           FROM flagged
UNION ALL SELECT 'missing passenger_count',     count(*) FILTER (WHERE missing_passengers),  round(100.0*count(*) FILTER (WHERE missing_passengers)/count(*),2)  FROM flagged
UNION ALL SELECT 'pickup outside the quarter',  count(*) FILTER (WHERE outside_quarter),     round(100.0*count(*) FILTER (WHERE outside_quarter)/count(*),2)     FROM flagged
UNION ALL SELECT 'missing zone id',             count(*) FILTER (WHERE missing_zone),        round(100.0*count(*) FILTER (WHERE missing_zone)/count(*),2)        FROM flagged
UNION ALL SELECT 'clean rows (all rules pass)', count(*) FILTER (WHERE NOT (neg_total OR neg_fare OR zero_distance OR bad_times OR missing_passengers OR outside_quarter OR missing_zone)),
       round(100.0*count(*) FILTER (WHERE NOT (neg_total OR neg_fare OR zero_distance OR bad_times OR missing_passengers OR outside_quarter OR missing_zone))/count(*),2) FROM flagged;
