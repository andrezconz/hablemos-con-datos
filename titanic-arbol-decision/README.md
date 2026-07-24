# ¿Quién sobrevivió al Titanic? Árbol de decisión

**Modelo:** árbol de decisión de clasificación (`rpart`, R).
**Datos:** 1.309 pasajeros reales del RMS Titanic (hundimiento del 15 de abril de 1912), con desenlace documentado.

## Resultado

- Ser mujer multiplicó por casi 4 la probabilidad real de sobrevivir: **73%** de las mujeres sobrevivieron, frente a **19%** de los hombres.
- El árbol entrenado predice correctamente al **81%** de los pasajeros en datos de prueba que nunca vio (holdout del 25%).
- Estructura real del árbol: primero pregunta por sexo; si es mujer, decide la clase del boleto; si es hombre, decide la tarifa pagada.
- La variable más determinante es, por lejos, el sexo (importancia 127.0); le siguen tarifa (36.7) y clase (33.4). La edad es la variable individual **menos** determinante (2.9) — pese a la intuición de "mujeres y niños primero", la tarifa pagada (proxy de estatus socioeconómico) pesa más que la edad exacta en este modelo.

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| `titanic3` — Vanderbilt University, Dept. of Biostatistics (compilado por Thomas Cason, datos de Encyclopedia Titanica) | 1.309 pasajeros reales: clase, sexo, edad, tarifa, familiares a bordo, desenlace | Descarga directa: `https://hbiostat.org/data/repo/titanic3.csv` |

Detalle completo en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_arbol.R
```

## Contenido de esta carpeta

- `titanic3.csv` — dataset original, descargado directo de la fuente.
- `analisis_arbol.R` — entrenamiento del árbol, evaluación y generación de gráficas.
- `importancia_variables.csv`, `matriz_confusion.csv` — resultados numéricos del modelo.
- `graficas/` — 4 gráficas: el árbol completo, supervivencia por sexo, supervivencia por clase, e importancia de variables.

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
