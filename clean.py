import pandas as pd

df = pd.read_csv("messy_sales_data.csv", dtype=str, keep_default_na=False, encoding="utf-8-sig")

# 1. Bo'shliq va bo'sh qiymatlar
df = df.apply(lambda s: s.str.strip()).replace(["", "N/A", "-", "null"], pd.NA)
# 2. Dublikatlar
df = df.drop_duplicates()
# 3. Harflar
for c in ["customer_name", "product", "category", "payment", "city"]:
    df[c] = df[c].str.lower().str.capitalize()
df["customer_name"] = df["customer_name"].str.title()
# 4. Shahar nomlari
df["city"] = df["city"].replace({"Tashkent": "Toshkent", "Тошкент": "Toshkent", "Tosh.": "Toshkent",
    "Samarkand": "Samarqand", "Bukhara": "Buxoro", "Andijan": "Andijon",
    "Fargona": "Farg'ona", "Fergana": "Farg'ona"})
# 5. Sanalar
d = pd.Series(pd.NaT, index=df.index)
for f in ["%Y-%m-%d", "%d.%m.%Y", "%d/%m/%Y", "%d-%b-%Y"]:
    d = d.fillna(pd.to_datetime(df["order_date"], format=f, errors="coerce"))
df["order_date"] = d
# 6. Sonlar, manfiy va outlier
q = df["quantity"].str.replace("dona", "").str.strip().replace({"bir": "1", "ikki": "2", "uch": "3"})
q = pd.to_numeric(q, errors="coerce").abs()
df["quantity"] = q.where(q <= 100).astype("Int64")
df["price_usd"] = pd.to_numeric(df["price_usd"].str.replace(r"\$|USD", "", regex=True), errors="coerce")
# 7. Email va telefon
df["email"] = df["email"].str.lower()
df["email"] = df["email"].where(df["email"].str.match(r"^[^@]+@[^@]+\.com$", na=False))
p = df["phone"].str.replace(r"\D", "", regex=True)
p = p.mask(p.str.len() == 9, "998" + p)
df["phone"] = ("+" + p).where(p.str.match(r"^998\d{9}$", na=False))

df = df.sort_values("order_id")
df.to_csv("clean_sales_data.csv", index=False, encoding="utf-8-sig")
print("Qatorlar:", len(df))
print("Bo'sh qiymatlar:\n", df.isna().sum())
