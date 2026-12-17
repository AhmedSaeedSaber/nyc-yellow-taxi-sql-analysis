-- 01 - Do the trips join to the zone lookup, and where does the money come from?
-- Method: LEFT JOIN trips to zones on the pickup zone, then group by borough.
-- Watch: any trip with a NULL borough is a zone id the lookup does not know about.
SELECT
    COALESCE(z.borough, 'UNMATCHED')            AS borough,
    count(*)                                    AS trips,
    round(100.0 * count(*) / sum(count(*)) OVER (), 2) AS pct_of_trips,
    round(sum(t.total_amount) / 1e6, 2)         AS revenue_musd,
    round(avg(t.total_amount), 2)               AS avg_fare_usd
FROM trips t
LEFT JOIN zones z ON t.PULocationID = z.location_id
GROUP BY 1
ORDER BY trips DESC;
