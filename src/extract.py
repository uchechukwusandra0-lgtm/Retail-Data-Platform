import pandas as pd
from sqlalchemy import text
from logger import log

def get_tables(engine):
    query = text("""
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'shop'
        ORDER BY table_name
    """)
    with engine.connect() as conn:
        result = conn.execute(query)
        tables = [row[0] for row in result]
    log.info(f"Found tables: {tables}")
    return tables

def extract_table(engine, table_name):
    log.info(f"Extracting {table_name}...")
    df = pd.read_sql(f'SELECT * FROM shop."{table_name}"', engine)
    log.info(f"{table_name}: {len(df)} rows")
    return df

def extract_all(engine):
    tables = get_tables(engine)
    data = {}
    for table in tables:
        data[table] = extract_table(engine, table)
    return data