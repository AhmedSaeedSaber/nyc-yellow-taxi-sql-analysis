"""Run every .sql file in sql/ against taxi.db and write the result to results/<name>.csv."""
from pathlib import Path
import duckdb

DB = Path("taxi.db")
SQL_DIR = Path("sql")
OUT_DIR = Path("results")


def main() -> None:
    OUT_DIR.mkdir(exist_ok=True)
    con = duckdb.connect(str(DB), read_only=True)
    for path in sorted(SQL_DIR.glob("*.sql")):
        sql = path.read_text()
        rel = con.execute(sql)
        df = rel.df()
        target = OUT_DIR / (path.stem + ".csv")
        df.to_csv(target, index=False)
        print(f"{path.name:32s} -> {target}  ({len(df):,} rows, {len(df.columns)} columns)")
        print(df.head(5).to_string(index=False))
        print()
    con.close()


if __name__ == "__main__":
    main()
