import requests, json, time, sys

INDICATORS = {
    "NY.GDP.PCAP.CD": "gdp_per_capita_usd",
    "NY.GDP.PCAP.KD.ZG": "gdp_per_capita_growth",
    "SP.DYN.LE00.IN": "life_expectancy",
    "SE.SEC.ENRR": "secondary_enrollment_pct",
    "SE.TER.ENRR": "tertiary_enrollment_pct",
    "SE.ADT.LITR.ZS": "adult_literacy_pct",
    "SI.POV.GINI": "gini_index",
    "IT.NET.USER.ZS": "internet_users_pct",
    "EN.GHG.CO2.PC.CE.AR5": "co2_per_capita",
    "SL.UEM.TOTL.ZS": "unemployment_pct",
    "SP.URB.TOTL.IN.ZS": "urban_pop_pct",
    "SH.XPD.CHEX.GD.ZS": "health_exp_pct_gdp",
    "SE.XPD.TOTL.GD.ZS": "educ_exp_pct_gdp",
    "NV.IND.MANF.ZS": "manufacturing_pct_gdp",
    "SP.DYN.TFRT.IN": "fertility_rate",
    "SH.DYN.MORT": "under5_mortality",
    "SP.POP.TOTL": "population",
    "GOV_WGI_CC_EST": "wgi_control_corruption",
    "GOV_WGI_RL_EST": "wgi_rule_of_law",
    "GOV_WGI_GE_EST": "wgi_govt_effectiveness",
    "GOV_WGI_RQ_EST": "wgi_regulatory_quality",
    "GOV_WGI_PV_EST": "wgi_political_stability",
    "GOV_WGI_VA_EST": "wgi_voice_accountability",
}

BASE = "https://api.worldbank.org/v2/country/all/indicator/{code}?format=json&per_page=20000&mrv=8"

def fetch(code):
    url = BASE.format(code=code)
    for attempt in range(3):
        try:
            r = requests.get(url, timeout=30)
            r.raise_for_status()
            data = r.json()
            if len(data) < 2 or data[1] is None:
                return []
            return data[1]
        except Exception as e:
            print(f"  retry {code}: {e}", file=sys.stderr)
            time.sleep(2)
    return []

all_data = {}
for code, name in INDICATORS.items():
    rows = fetch(code)
    # keep only the most recent non-null value per country
    best = {}
    for row in rows:
        iso3 = row["countryiso3code"]
        if not iso3 or row.get("value") is None:
            continue
        year = int(row["date"])
        if iso3 not in best or year > best[iso3][0]:
            best[iso3] = (year, row["value"], row.get("country", {}).get("value", ""))
    print(f"{code} ({name}): {len(rows)} raw rows -> {len(best)} countries with a value")
    for iso3, (year, val, region) in best.items():
        all_data.setdefault(iso3, {"country": region})[name] = val
        all_data[iso3][name + "_year"] = year
    time.sleep(0.3)

with open("wdi_raw.json", "w", encoding="utf-8") as f:
    json.dump(all_data, f, ensure_ascii=False, indent=1)

print("Total entities:", len(all_data))

# fetch real country metadata to filter out region/income aggregates
r = requests.get("https://api.worldbank.org/v2/country?format=json&per_page=400", timeout=30)
countries_meta = r.json()[1]
real_countries = {c["id"]: c for c in countries_meta if c["region"]["id"] != "NA"}
with open("countries_meta.json", "w", encoding="utf-8") as f:
    json.dump(real_countries, f, ensure_ascii=False, indent=1)
print("Real countries (non-aggregate):", len(real_countries))
