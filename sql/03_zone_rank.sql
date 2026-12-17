-- 03 - How concentrated is the market? Rank zones by revenue, overall and inside their borough.
-- Method: RANK for the overall standing, DENSE_RANK inside the borough, plus a running share.
-- Watch: a zone with a high rank in a small borough can still be a rounding error overall.
WITH zone_rev AS (
    SELECT
        z.borough,
        z.zone,
        count(*)                    AS trips,
        sum(t.total_amount)         AS revenue
    FROM trips t
    JOIN zones z ON t.PULocationID = z.location_id
    GROUP BY 1, 2
)
SELECT
    borough,
    zone,
    trips,
    round(revenue / 1e6, 2)                                                  AS revenue_musd,
    RANK()       OVER (ORDER BY revenue DESC)                                AS revenue_rank_overall,
    DENSE_RANK() OVER (PARTITION BY borough ORDER BY revenue DESC)           AS rank_in_borough,
    round(100.0 * revenue / sum(revenue) OVER (), 2)                         AS pct_of_all_revenue,
    round(100.0 * sum(revenue) OVER (ORDER BY revenue DESC
          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) / sum(revenue) OVER (), 1) AS cumulative_pct
FROM zone_rev
ORDER BY revenue DESC
LIMIT 25;
