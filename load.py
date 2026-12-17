"""Build taxi.db (DuckDB) from the downloaded parquet files and the zone lookup.

Tables:
  trips  - one row per yellow taxi trip, Q1 2025
  zones  - taxi zone lookup (LocationID -> Borough, Zone, service_zone)
"""
from pathlib import Path
import duckdb

DB = Path("taxi.db")
DATA = Path("data")


def main() -> None:
    if DB.exists():
        DB.unlink()
    con = duckdb.connect(str(DB))
    con.execute("""
        CREATE TABLE zones AS
        SELECT LocationID AS location_id,
               Borough     AS borough,
               Zone        AS zone,
               service_zone
        FROM read_csv_auto('data/taxi_zone_lookup.csv', header=true)
    """)
    con.execute("""
        CREATE TABLE trips AS
        SELECT *
        FROM read_parquet('data/yellow_tripdata_2025-*.parquet')
    """)
    n_trips = con.execute("SELECT count(*) FROM trips").fetchone()[0]
    n_zones = con.execute("SELECT count(*) FROM zones").fetchone()[0]
    print(f"trips: {n_trips:,} rows")
    print(f"zones: {n_zones:,} rows")
    con.close()


if __name__ == "__main__":
    main()
