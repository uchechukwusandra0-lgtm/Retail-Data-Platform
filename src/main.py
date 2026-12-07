import json
import os
import pandas as pd
from sqlalchemy import text
from db import connect_with_retry
from config import SOURCE, WAREHOUSE
from logger import log

FULL_LOAD = {"categories": "category_id", "products": "product_id"}
INCREMENTAL = {
    "customers": "customer_id",
    "addresses": "address_id",
    "orders": "order_id",
    "order_items": "order_item_id",
    "payments": "payment_id",
}
CHUNK_SIZE = 10000
WATERMARK_FILE = "watermark.json"


def read_watermarks():
    if os.path.exists(WATERMARK_FILE):
        with open(WATERMARK_FILE) as f:
            return json.load(f)
    return {}


def save_watermarks(marks):
    with open(WATERMARK_FILE, "w") as f:
        json.dump(marks, f)


def upsert_chunk(conn, table, pk, df):
    cols = list(df.columns)
    col_list = ", ".join(cols)
    value_list = ", ".join(f":{c}" for c in cols)
    updates = ", ".join(f"{c} = excluded.{c}" for c in cols if c != pk)
    sql = text(
        f"insert into staging.{table} ({col_list}) values ({value_list}) "
        f"on conflict ({pk}) do update set {updates}"
    )
    df = df.astype(object).where(df.notna(), None)
    conn.execute(sql, df.to_dict(orient="records"))


def load_table(src, wh, table, pk, since):
    query = f"select * from shop.{table}"
    params = {}
    if since:
        query += " where updated_at > :since"
        params["since"] = since
    query += " order by updated_at"

    rows_read = 0
    newest = since
    with src.connect() as src_conn:
        chunks = pd.read_sql(
            text(query), src_conn, params=params, chunksize=CHUNK_SIZE
        )
        for chunk in chunks:
            rows_read += len(chunk)
            with wh.begin() as wh_conn:
                upsert_chunk(wh_conn, table, pk, chunk)
            chunk_max = chunk["updated_at"].max()
            if newest is None or str(chunk_max) > str(newest):
                newest = str(chunk_max)
    return rows_read, newest


def main():
    log.info("Run started")
    marks = read_watermarks()
    try:
        src = connect_with_retry(SOURCE)
        wh = connect_with_retry(WAREHOUSE)

        for table, pk in FULL_LOAD.items():
            rows, _ = load_table(src, wh, table, pk, since=None)
            log.info(f"{table}: full load, rows read and loaded = {rows}")

        for table, pk in INCREMENTAL.items():
            rows, newest = load_table(
                src, wh, table, pk, since=marks.get(table)
            )
            log.info(f"{table}: incremental, rows read and loaded = {rows}")
            if newest:
                marks[table] = newest
                save_watermarks(marks)

        src.dispose()
        wh.dispose()
        log.info("Run finished successfully")
    except Exception as error:
        log.error(f"Run failed: {error}")
        raise


if __name__ == "__main__":
    main()
