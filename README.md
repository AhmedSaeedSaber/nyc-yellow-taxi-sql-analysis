# NYC yellow taxi: a quarter of trips in SQL

A personal project on public data. Nothing here comes from an employer, and no employer is named.

**The question.** Where does New York's yellow taxi revenue actually come from, when does the fleet work, and how much of the raw file is unusable before anyone reports on it?

**The data.** NYC Taxi & Limousine Commission trip records, January to March 2025, plus the official taxi zone lookup. Both are public downloads from the TLC: <https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page>. Three parquet files, 11,198,026 rows, 265 zones.

**The method.** The parquet files are loaded into a local DuckDB database by `load.py`, and every question is answered by one numbered file in `sql/`. `run_queries.py` runs them all and writes each answer to `results/`. Nothing is edited by hand between the raw file and the numbers below.

| file | question |
|---|---|
| `01_join_coverage.sql` | do the trips join to the zone lookup, and where does the money come from? |
| `02_revenue_by_zone_hour.sql` | which zone and hour combinations carry the revenue? |
| `03_zone_rank.sql` | how concentrated is the market (RANK, DENSE_RANK, running share) |
| `04_rolling_7day.sql` | what does a normal week look like (7-day moving average, window frame) |
| `05_percentiles.sql` | what does a typical trip look like, and how long is the tail |
| `06_idle_islands.sql` | consecutive hours with no pickups (gaps and islands) |
| `07_data_quality.sql` | what is wrong with the raw file |
| `08_tips_by_payment.sql` | who tips, and when |

**The result, in numbers.**

- 11.2 million trips carried **$287.4 million** in recorded fares and fees in the quarter.
- Manhattan is **87.8%** of all pickups ($217.0m); Queens is 8.6% ($58.9m) and almost all of that is the two airports.
- **JFK alone is $31.4m, 10.9% of every dollar in the file**, on 433,506 pickups. The five busiest zones are **28.5%** of all revenue.
- The busiest hour is **18:00** (843,231 pickups), and JFK at 16:00 is the single richest zone-hour at **$2.72m**. Revenue per trip separates them: $81 a trip at JFK against $22 for Manhattan as a whole.
- The median trip is **12 minutes**; the 99th percentile is **62**. Queens trips have a median of 28 minutes and a p99 of 83, because "a trip from Queens" usually means an airport run.
- The quietest day in the quarter was **Sunday 5 January** (79,624 trips, 10.3% under its own 7-day average) and the busiest was **Saturday 1 March** (164,226, 26.5% above).
- The raw file is not clean: **4.78%** of rows have a negative fare, **2.63%** have zero or negative distance, **0.26%** have a dropoff before the pickup, and **20.2%** have no passenger count at all.
- Card trips show a tip of **22.7% of fare**; cash trips show **$248 in total tips across 1.09 million rides**, which is a recording gap, not a fact about cash passengers.

**What the data does not prove.** These are trips, not customers: the file carries no passenger identity, so nothing here says who rides or why. Tips are visible only where they were paid by card. Revenue is `total_amount` as the meter recorded it, before the driver's costs, and it includes refunds and reversals that appear as negative rows. A quarter is not a year: January to March carries the winter pattern, and the March peak says nothing about August. Nothing here is a statement about driver income, and the idle hours in `06` are hours with no *recorded pickups*, which is not the same as no cars being there.

**How to run it.**

```bash
pip install -r requirements.txt
python fetch_data.py     # ~190 MB of parquet from the TLC, plus the zone lookup
python load.py           # builds taxi.db (DuckDB), about 11.2m rows
python run_queries.py    # writes every answer to results/
```

`fetch_data.py` skips files it already has, so the download happens once. `taxi.db` and `data/*.parquet` are ignored by git; the CSVs in `results/` are committed so the numbers can be read without running anything.

**Files.** `sql/` the eight queries, `results/` their output, `load.py` the load, `run_queries.py` the runner, `EXPLAINER.ar.md` a short Arabic walkthrough for talking about this in an interview.

**Arabic walkthrough:** [`EXPLAINER.ar.md`](EXPLAINER.ar.md) - the same project explained in Arabic, with the three questions an interviewer asks (what was the question, what I did, what I would do differently) and my answers to each.
