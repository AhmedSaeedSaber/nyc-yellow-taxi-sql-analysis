# data/

The parquet files and the zone lookup are downloaded by `python fetch_data.py` from the NYC TLC
public trip record page and are not committed here (about 190 MB):

- `yellow_tripdata_2025-01.parquet`, `-02`, `-03` - monthly yellow taxi trip records
- `taxi_zone_lookup.csv` - official zone id to borough and zone name lookup

Source: <https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page>
