import json
import pandas as pd
import csv

with open("wdi_raw.json", encoding="utf-8") as f:
    wdi = json.load(f)
with open("countries_meta.json", encoding="utf-8") as f:
    meta = json.load(f)

# most recent HDI per country from OWID
hdi_latest = {}
with open("hdi_raw.csv", encoding="utf-8") as f:
    for row in csv.DictReader(f):
        code = row["code"]
        if not code or len(code) != 3:
            continue
        year = int(row["year"])
        val = row.get("hdi__sex_total", "")
        if val == "":
            continue
        val = float(val)
        if code not in hdi_latest or year > hdi_latest[code][0]:
            hdi_latest[code] = (year, val)

rows = []
for iso3, rec in wdi.items():
    if iso3 not in meta:
        continue  # drop region/income aggregates
    if iso3 not in hdi_latest:
        continue  # no real HDI target available
    row = {"iso3": iso3, "country": meta[iso3]["name"], "region": meta[iso3]["region"]["value"],
           "income_level": meta[iso3]["incomeLevel"]["value"]}
    row["hdi"] = hdi_latest[iso3][1]
    row["hdi_year"] = hdi_latest[iso3][0]
    for k, v in rec.items():
        if k == "country" or k.endswith("_year"):
            continue
        row[k] = v
    rows.append(row)

df = pd.DataFrame(rows)
df = df.sort_values("country").reset_index(drop=True)
df.to_csv("desarrollo_paises_real.csv", index=False)
print("Países con HDI real + indicadores WDI:", len(df))
print(df.isna().mean().sort_values().to_string())
