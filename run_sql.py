import sqlite3
import pandas as pd

con = sqlite3.connect("sales.db")
raw = pd.read_csv("messy_sales_data.csv", dtype=str,
                  keep_default_na=False, encoding="utf-8-sig")
raw.to_sql("raw_sales", con, index=False, if_exists="replace")

with open("clean.sql", encoding="utf-8") as f:
    con.executescript(f.read())

result = pd.read_sql("SELECT * FROM clean_sales", con)
print(result.head(10))
print("Qatorlar:", len(result))
con.close()
