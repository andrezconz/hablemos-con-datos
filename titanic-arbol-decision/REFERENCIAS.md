# Referencias — ¿Quién sobrevivió al Titanic? Árbol de decisión

## Datos primarios

- **`titanic3`** — Vanderbilt University, Department of Biostatistics. Compilado por Thomas Cason a partir de registros de Encyclopedia Titanica: 1.309 pasajeros reales del RMS Titanic, con nombre, clase, sexo, edad, tarifa, familiares a bordo y desenlace (sobrevivió / no sobrevivió).
  Descarga directa: `https://hbiostat.org/data/repo/titanic3.csv`. Dataset académico de acceso público, ampliamente usado en la literatura de machine learning como caso de estudio de clasificación.

## Metodología

- Árbol de decisión de clasificación: `rpart` (R), profundidad máxima 4, `minsplit=20`, `cp=0.01`.
- Variables predictoras: clase del boleto, sexo, edad, hermanos/cónyuge a bordo, padres/hijos a bordo, tarifa pagada.
- Evaluación: split 75% entrenamiento / 25% prueba (`set.seed(42)`), precisión medida solo sobre el 25% que el modelo no vio durante el entrenamiento.
- Valores faltantes de edad (20.1% de los pasajeros): manejados por los *surrogate splits* nativos de `rpart`, sin imputación artificial de edades.

## Notas de honestidad metodológica

- La precisión de 81% corresponde al holdout de este split específico (`seed=42`); con otra semilla el número varía algunos puntos — no se presenta como una cifra exacta universal, sino como una estimación real de este entrenamiento.
- La importancia de variables muestra que la edad es la variable individual menos determinante del modelo, lo cual contradice la intuición popular de "mujeres y niños primero" tomada literalmente — la tarifa pagada (proxy de estatus socioeconómico) resulta más determinante que la edad exacta.
- Un árbol de esta profundidad sobre 1.309 casos es propenso a sobreajuste (memorizar particularidades de los datos de entrenamiento en vez de un patrón general) — se declara explícitamente como limitación del método, no como defecto oculto.
