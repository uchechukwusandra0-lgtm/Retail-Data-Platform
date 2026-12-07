import time
from sqlalchemy import create_engine, text
from config import SOURCE, WAREHOUSE
from logger import log

def make_engine(cfg):
    url = (
        f"postgresql+psycopg2://{cfg['user']}:{cfg['password']}"
        f"@{cfg['host']}:{cfg['port']}/{cfg['name']}"
    )
    return create_engine(url, pool_pre_ping=True)

def connect_with_retry(cfg, attempts=3, wait_seconds=5):
    engine = make_engine(cfg)
    for attempt in range(1, attempts + 1):
        try:
            with engine.connect() as conn:
                conn.execute(text("select 1"))
            return engine
        except Exception as error:
            log.error(f"Connection attempt {attempt} failed: {error}")
            if attempt == attempts:
                raise
            time.sleep(wait_seconds)