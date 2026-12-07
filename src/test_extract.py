print("START TEST")

from db import make_engine
from config import SOURCE
from extract import extract_all

engine = make_engine(SOURCE)
data = extract_all(engine)

print("--- EXTRACT RESULT ---")
for table, df in data.items():
    print(f"{table}: {len(df)} rows")
print("DONE")