from config import SOURCE, WAREHOUSE
from db import connect_with_retry
from logger import log

def test():
    source_engine = connect_with_retry(SOURCE)
    print("SOURCE OK")
    log.info("SOURCE OK")

    warehouse_engine = connect_with_retry(WAREHOUSE)
    print("WAREHOUSE OK")
    log.info("WAREHOUSE OK")

if __name__ == "__main__":
    test()