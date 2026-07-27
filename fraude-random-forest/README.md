# ¿Puede un modelo detectar fraude sin generar demasiadas falsas alarmas?

**Modelo:** Random Forest de clasificación (`randomForest`, R) — dos versiones comparadas (sin ajustar el desbalance de clases, y balanceando clases), más ajuste del umbral de decisión.
**Datos:** 284.807 transacciones reales con tarjeta de crédito, titulares europeos, septiembre de 2013.

## Resultado

- Solo el **0.173%** de las transacciones reales (492 de 284.807) son fraude confirmado — un problema real de clases extremadamente desbalanceadas.
- Un Random Forest **sin ningún ajuste especial** ya detecta el **83.1%** del fraude real, con **91.1%** de precisión.
- Balancear las clases sube la detección a **91.2%**... pero la precisión se hunde a **13.1%** — de cada 8 alertas, 7 son falsas.
- **La salida barata:** sin reentrenar nada, subir el umbral de decisión de 0.5 a 0.7 multiplica la precisión casi por 4 (12.8% → 50.0%) y solo cuesta 3 fraudes de 148 (recall 91.2% → 89.2%).
- No hay un "modelo ganador" objetivo — es una decisión de negocio real: ¿qué cuesta más, un fraude no detectado o una alerta falsa que molesta a un cliente legítimo?

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| Worldline / ULB Machine Learning Group, vía OpenML (dataset id 1597) | 284.807 transacciones reales, 492 fraudes confirmados, 28 componentes de PCA anonimizados + monto | Descarga directa: `https://www.openml.org/data/v1/download/1673544/creditcard.arff` |

Detalle completo en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_random_forest.R
```

El dataset original (~144MB) no se versiona en este repositorio (GitHub bloquea archivos de más de 100MB sin Git LFS) — el script lo descarga y convierte automáticamente desde la fuente real (OpenML) en la primera corrida. El entrenamiento completo (dos Random Forest sobre 284.807 filas) toma aproximadamente 2 minutos.

## Contenido de esta carpeta

- `analisis_random_forest.R` — script completo: descarga, entrenamiento de ambos modelos, curva de umbral, gráficas.
- `comparacion_modelos.csv`, `importancia_variables.csv`, `matriz_confusion_*.csv`, `curva_precision_recall.csv` — resultados numéricos reales.
- `graficas/00_estructura_random_forest.png` — cómo se ve el bosque por dentro (300 árboles, variables, observaciones).
- `graficas/01_desbalance_clases.png` — la escala real del problema.
- `graficas/02_recall_vs_precision.png` — el intercambio real entre detectar más fraude y las falsas alarmas.
- `graficas/03_importancia_variables.png` — qué variables (anonimizadas) más pesan en el modelo.
- `graficas/04_matriz_confusion.png` — matriz de confusión real del modelo balanceado.
- `graficas/05_curva_precision_recall.png` — cómo cambia precisión/recall real al mover el umbral de decisión.

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
