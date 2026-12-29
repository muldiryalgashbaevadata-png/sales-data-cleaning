import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("clean_sales_data.csv", parse_dates=["order_date"])
df["revenue"] = df["quantity"] * df["price_usd"]

city = df.groupby("city")["revenue"].sum().sort_values(ascending=False)
product = df.groupby("product")["revenue"].sum().sort_values(ascending=False)
month = df.groupby(df["order_date"].dt.to_period("M"))["revenue"].sum()

print("Umumiy tushum:", round(df["revenue"].sum(), 2))
print(city, product, sep="\n\n")

fig, ax = plt.subplots(3, 1, figsize=(10, 12))
city.plot.bar(ax=ax[0], title="Shaharlar bo‘yicha tushum, USD")
product.plot.bar(ax=ax[1], title="Mahsulotlar bo‘yicha tushum, USD")
month.plot(ax=ax[2], title="Oylik tushum, USD")
for a in ax:
    a.set_xlabel("")
plt.tight_layout()
plt.savefig("charts.png", dpi=120)