import pandas as pd
import numpy as np
from sklearn.linear_model import LassoCV
from sklearn.ensemble import RandomForestRegressor
from sklearn.model_selection import train_test_split, cross_val_score
from sklearn.preprocessing import StandardScaler
from sklearn.impute import SimpleImputer
from sklearn.pipeline import Pipeline
import json

df = pd.read_csv("desarrollo_paises_real.csv")

FEATURES = [
    "gdp_per_capita_usd", "gdp_per_capita_growth", "life_expectancy",
    "secondary_enrollment_pct", "tertiary_enrollment_pct", "adult_literacy_pct",
    "gini_index", "internet_users_pct", "co2_per_capita", "unemployment_pct",
    "urban_pop_pct", "health_exp_pct_gdp", "educ_exp_pct_gdp",
    "manufacturing_pct_gdp", "fertility_rate", "under5_mortality",
    "wgi_control_corruption", "wgi_rule_of_law", "wgi_govt_effectiveness",
    "wgi_regulatory_quality", "wgi_political_stability", "wgi_voice_accountability",
]
FEATURES = [f for f in FEATURES if f in df.columns]
TARGET = "hdi"

print("Países totales en el dataset:", len(df))
print("Variables usadas:", len(FEATURES))
missing = df[FEATURES].isna().mean().sort_values(ascending=False)
print("\n% de valores faltantes por variable:")
print((missing * 100).round(1).to_string())

# keep countries with the target and at least 60% of features present
sub = df.dropna(subset=[TARGET]).copy()
sub = sub[sub[FEATURES].notna().mean(axis=1) >= 0.5]
print(f"\nPaíses usados para el modelo (HDI real + >=50% de variables): {len(sub)}")

X = sub[FEATURES]
y = sub[TARGET]

imputer = SimpleImputer(strategy="median")
scaler = StandardScaler()
X_imp = imputer.fit_transform(X)
X_scaled = scaler.fit_transform(X_imp)

# ---- Lasso (selección de variables) ----
lasso = LassoCV(cv=5, random_state=42, max_iter=20000)
lasso.fit(X_scaled, y)
lasso_coefs = pd.Series(lasso.coef_, index=FEATURES).sort_values(key=abs, ascending=False)
print("\n=== LASSO: coeficientes (variables estandarizadas) ===")
print(lasso_coefs.to_string())
print(f"alpha elegido por CV: {lasso.alpha_:.5f}")
print(f"variables con coeficiente distinto de 0: {(lasso_coefs != 0).sum()} de {len(FEATURES)}")

# ---- Random Forest (importancia de variables + poder predictivo) ----
X_train, X_test, y_train, y_test = train_test_split(X_imp, y, test_size=0.2, random_state=42)
rf = RandomForestRegressor(n_estimators=500, max_depth=6, random_state=42, min_samples_leaf=3)
rf.fit(X_train, y_train)
r2_test = rf.score(X_test, y_test)
cv_scores = cross_val_score(RandomForestRegressor(n_estimators=500, max_depth=6, random_state=42, min_samples_leaf=3), X_imp, y, cv=5, scoring="r2")

importances = pd.Series(rf.feature_importances_, index=FEATURES).sort_values(ascending=False)
print(f"\n=== RANDOM FOREST ===")
print(f"R2 en test (20% holdout): {r2_test:.3f}")
print(f"R2 promedio, 5-fold CV: {cv_scores.mean():.3f} (+/- {cv_scores.std():.3f})")
print("\nImportancia de variables:")
print((importances * 100).round(1).to_string())

# save results for the episode script
results = {
    "n_countries_total": int(len(df)),
    "n_countries_model": int(len(sub)),
    "n_features": len(FEATURES),
    "lasso_alpha": float(lasso.alpha_),
    "lasso_coefs": lasso_coefs.round(4).to_dict(),
    "lasso_nonzero": int((lasso_coefs != 0).sum()),
    "rf_r2_test": float(r2_test),
    "rf_r2_cv_mean": float(cv_scores.mean()),
    "rf_r2_cv_std": float(cv_scores.std()),
    "rf_importances_pct": (importances * 100).round(2).to_dict(),
    "missing_pct": (missing * 100).round(1).to_dict(),
}
with open("resultados_ml.json", "w", encoding="utf-8") as f:
    json.dump(results, f, ensure_ascii=False, indent=1)

# quick correlation of GDP alone vs HDI, to make the "PIB no basta" point with a real number
corr_gdp = sub[["gdp_per_capita_usd", TARGET]].corr().iloc[0, 1]
print(f"\nCorrelación simple GDP per cápita <-> HDI: {corr_gdp:.3f} (r2={corr_gdp**2:.3f})")
with open("resultados_ml.json") as f:
    r = json.load(f)
r["corr_gdp_hdi"] = float(corr_gdp)
r["r2_gdp_hdi_simple"] = float(corr_gdp**2)
with open("resultados_ml.json", "w", encoding="utf-8") as f:
    json.dump(r, f, ensure_ascii=False, indent=1)
