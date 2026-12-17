-- 06 - Where does supply disappear? Consecutive hours with no pickups, in zones that normally have them.
-- Method: build a complete zone x hour grid for the quarter, mark the empty hours, then group
--         consecutive empty hours into islands with the row_number difference trick.
-- Watch: quiet zones produce one island for the whole quarter, which says nothing. The filter
--        below keeps only zones that carried at least 1,000 pickups in the quarter.
WITH hours AS (
    SELECT unnest(generate_series(TIMESTAMP '2025-01-01 00:00', TIMESTAMP '2025-03-31 23:00', INTERVAL 1 HOUR)) AS h
),
grid AS (
    SELECT z.location_id, z.zone, h.h
    FROM zones z CROSS JOIN hours h
),
pickups AS (
    SELECT PULocationID AS location_id, date_trunc('hour', tpep_pickup_datetime) AS h, count(*) AS n
    FROM trips
    GROUP BY 1, 2
),
zone_totals AS (
    SELECT location_id, sum(n) AS quarter_pickups FROM pickups GROUP BY 1
),
marked AS (
    SELECT g.location_id, g.zone, g.h, COALESCE(p.n, 0) AS n
    FROM grid g
    LEFT JOIN pickups p ON p.location_id = g.location_id AND p.h = g.h
),
islands AS (
    SELECT
        location_id, zone, h, n,
        row_number() OVER (PARTITION BY location_id ORDER BY h)
      - row_number() OVER (PARTITION BY location_id, (n = 0) ORDER BY h) AS grp
    FROM marked
),
idle AS (
    SELECT location_id, zone, min(h) AS gap_start, max(h) AS gap_end, count(*) AS gap_hours
    FROM islands
    WHERE n = 0
    GROUP BY location_id, zone, grp
)
SELECT
    i.zone,
    i.gap_start,
    i.gap_end,
    i.gap_hours,
    t.quarter_pickups
FROM idle i
JOIN zone_totals t ON t.location_id = i.location_id
WHERE i.gap_hours >= 6
  AND t.quarter_pickups >= 1000
ORDER BY i.gap_hours DESC, i.zone
LIMIT 25;
