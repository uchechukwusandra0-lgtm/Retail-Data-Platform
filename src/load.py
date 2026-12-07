from sqlalchemy import create_engine, text
from config import SOURCE, WAREHOUSE
from extract import extract_all

def make_engine(cfg):
    port = cfg.get("port") or 5432
    url = f"postgresql+psycopg2://{cfg['user']}:{cfg['password']}@{cfg['host']}:{port}/{cfg['name']}"
    return create_engine(url)

def load_all():
    source_engine = make_engine(SOURCE)
    warehouse_engine = make_engine(WAREHOUSE)

    data = extract_all(source_engine)

    for table_name, df in data.items():
        print(f"Loading {table_name}: {len(df)} rows -> staging.{table_name}")
        pk = df.columns[0]

        with warehouse_engine.begin() as conn:
            conn.execute(text(f"CREATE TEMP TABLE tmp_load (LIKE staging.{table_name} INCLUDING ALL) ON COMMIT DROP"))
            df.to_sql("tmp_load", conn, if_exists="append", index=False, method="multi")

            cols = ", ".join(df.columns)
            update_cols = ", ".join([f"{c} = EXCLUDED.{c}" for c in df.columns if c != pk])

            conn.execute(text(
                f"INSERT INTO staging.{table_name} ({cols}) "
                f"SELECT {cols} FROM tmp_load "
                f"ON CONFLICT ({pk}) DO UPDATE SET {update_cols}"
            ))
        print(f"Done {table_name}")

    print("ALL LOADED TO STAGING")

if __name__ == "__main__":
    load_all()