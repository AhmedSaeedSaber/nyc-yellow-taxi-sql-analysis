-- 02 - Which zone and hour combinations actually carry the revenue?
-- Method: join to zones, bucket pickups by hour of day, aggregate revenue, keep the top 20.
-- Watch: airport zones dominate single hours; the interesting column is revenue per trip, not the total.
WITH zone_hour AS (
    SELECT
        z.zone,
        z.borough,
        extract(hour FROM t.tpep_pickup_datetime) AS pickup_hour,
        count(*)                                  AS trips,
        sum(t.total_amount)                       AS revenue
    FROM trips t
    JOIN zones z ON t.PULocationID = z.location_id
    GROUP BY 1, 2, 3
)
SELECT
    zone, borough, pickup_hour, trips,
    round(revenue / 1e6, 3)          AS revenue_musd,
    round(revenue / trips, 2)        AS revenue_per_trip
FROM zone_hour
ORDER BY revenue DESC
LIMIT 20;
