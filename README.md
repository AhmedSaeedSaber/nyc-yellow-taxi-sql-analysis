# NYC yellow taxi, one quarter, in SQL

Personal project on public data. No employer involved, no employer named.

I wanted three things out of a quarter of New York yellow taxi trips: where the money comes from, when the fleet actually works, and how much of the file is junk before anyone reports on it.

**Data.** TLC trip records for January to March 2025 plus the taxi zone lookup, both public: <https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page>. Three parquet files, 11,198,026 rows, 265 zones.

**What I did.** Loaded them into DuckDB with `load.py`, then answered one question per file in `sql/`, eight files, and ran the lot with `run_queries.py`. Every number below came out of those files. None of them is typed by hand.

## What came out

- $287.4m in recorded fares and fees over 11.2m trips.
- Manhattan takes 87.8% of pickups ($217.0m). Queens takes 8.6% ($58.9m), and that is mostly the airports.
- JFK is $31.4m on its own, 10.9% of every dollar in the file, over 433,506 pickups. The five busiest zones are 28.5% of revenue.
- Busiest hour is 18:00 with 843,231 pickups. Richest single zone-hour is JFK at 16:00, $2.72m.
- Those two places are different businesses. $81 a trip at JFK against $22 for Manhattan as a whole.
- Median trip 12 minutes, 99th percentile 62. Queens: median 28, p99 83, because a Queens trip usually means an airport run.
- Quietest day was Sunday 5 January, 79,624 trips, 10.3% under its own seven day average. Busiest was Saturday 1 March, 164,226, 26.5% over.
- The file is dirty. 4.78% of rows have a negative fare, 2.63% zero or negative distance, 0.26% drop off before they pick up, and 20.2% have no passenger count at all.
- Card trips show a 22.7% tip on the fare. Cash trips show $248 in tips across 1.09m rides, which is a recording gap, not a fact about cash passengers.

## What this does not tell you

Trips are not customers. There is no rider anywhere in this file, so nothing here says who rides or why. Tips only exist where someone paid by card. Revenue is `total_amount` as the meter recorded it, before the driver's costs, and it includes refunds and reversals that land as negative rows. One quarter is winter, so the March peak says nothing about August. None of this is a statement about what a driver earns. The idle hours in `06` are hours with no recorded pickup, which is not the same thing as no cars out there.

## Running it

```bash
pip install -r requirements.txt
python fetch_data.py     # about 190 MB of parquet plus the zone lookup
python load.py           # builds taxi.db, 11.2m rows
python run_queries.py    # writes every answer to results/
```

`fetch_data.py` skips files it already has. `taxi.db` and the parquet are gitignored. The CSVs in `results/` are committed, so you can read the answers without running anything.

## Still to do

The query files are numbered in the order I wrote them, not the order anyone should read them, and I keep meaning to add a `09` that covers the cost side. The cash tip gap also needs a line under every chart built on tips, and at the moment it lives only here.

`sql/` the eight queries, `results/` their output, `load.py` the load, `run_queries.py` the runner.
