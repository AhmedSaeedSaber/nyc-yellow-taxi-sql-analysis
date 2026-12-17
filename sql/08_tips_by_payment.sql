-- 08 - Who tips, and when? Tip share by payment type and part of day.
-- Method: tip_amount as a percentage of fare_amount, grouped by payment type and hour band.
-- Watch: payment_type 2 is cash, and a cash tip is simply not in the file - that is a
--        recording limit, not a finding about cash passengers.
SELECT
    CASE payment_type
        WHEN 0 THEN '0 flex fare'
        WHEN 1 THEN '1 credit card'
        WHEN 2 THEN '2 cash'
        WHEN 3 THEN '3 no charge'
        WHEN 4 THEN '4 dispute'
        WHEN 5 THEN '5 unknown'
        ELSE 'other' END AS payment,
    CASE
        WHEN extract(hour FROM tpep_pickup_datetime) BETWEEN 6 AND 9   THEN 'morning 06-09'
        WHEN extract(hour FROM tpep_pickup_datetime) BETWEEN 10 AND 15 THEN 'day 10-15'
        WHEN extract(hour FROM tpep_pickup_datetime) BETWEEN 16 AND 19 THEN 'evening 16-19'
        WHEN extract(hour FROM tpep_pickup_datetime) BETWEEN 20 AND 23 THEN 'night 20-23'
        ELSE 'overnight 00-05' END AS part_of_day,
    count(*)                                     AS trips,
    round(sum(tip_amount), 0)                    AS tips_usd,
    round(100.0 * sum(tip_amount) / sum(fare_amount), 1) AS tip_pct_of_fare
FROM trips
WHERE fare_amount > 0
GROUP BY 1, 2
ORDER BY payment, part_of_day;
