"""Download three months of NYC TLC yellow taxi trip records and the taxi zone lookup.

Source: NYC Taxi & Limousine Commission trip record data (public domain).
https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page
"""
from pathlib import Path
import urllib.request

BASE = "https://d37ci6vzurychx.cloudfront.net"
MONTHS = ["2025-01", "2025-02", "2025-03"]
DATA = Path("data")


def fetch(url: str, target: Path) -> None:
    if target.exists() and target.stat().st_size > 0:
        print(f"already have {target} ({target.stat().st_size:,} bytes)")
        return
    print(f"downloading {url}")
    urllib.request.urlretrieve(url, target)
    print(f"saved {target} ({target.stat().st_size:,} bytes)")


def main() -> None:
    DATA.mkdir(exist_ok=True)
    for month in MONTHS:
        fetch(f"{BASE}/trip-data/yellow_tripdata_{month}.parquet", DATA / f"yellow_tripdata_{month}.parquet")
    fetch(f"{BASE}/misc/taxi_zone_lookup.csv", DATA / "taxi_zone_lookup.csv")


if __name__ == "__main__":
    main()
