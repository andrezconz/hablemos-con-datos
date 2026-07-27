# ¿Cómo "ve" una imagen una red neuronal? Reconocimiento de dígitos

**Modelo:** red neuronal de una capa oculta (`nnet`, R), 40 neuronas ocultas, softmax para 10 clases.
**Datos:** 70.000 dígitos reales escritos a mano (MNIST — NIST / Yann LeCun), 28×28 píxeles reales por imagen.

## Resultado

- Exactitud real en entrenamiento: **100.0%** — la red memorizó perfectamente los 6.000 ejemplos que vio.
- Exactitud real en prueba (imágenes nunca vistas): **91.5%** — la brecha entre ambos números es sobreajuste real y medible: ~31.810 pesos entrenables para memorizar apenas 6.000 ejemplos.
- Confusiones más frecuentes reales: **4 → 9** (13 casos), **6 → 8** (8 casos), **3 → 8** (6 casos) — errores con sentido visual real, no aleatorios.
- Varios errores reales son genuinamente ambiguos incluso para un ojo humano (ver `graficas/03_errores_reales.png`).

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| MNIST (NIST / Yann LeCun), vía OpenML (dataset id 554) | 70.000 imágenes reales de dígitos escritos a mano, 784 píxeles por imagen | Descarga directa: `https://www.openml.org/data/v1/download/52667/mnist_784.arff` |

Detalle completo en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 Rscript analisis_red_neuronal.R
```

El dataset original (~122MB) no se versiona en este repositorio (GitHub bloquea archivos de más de 100MB sin Git LFS) — el script lo descarga y convierte automáticamente desde la fuente real (OpenML) en la primera corrida. El entrenamiento completo toma aproximadamente 10-13 minutos en un portátil (`nnet` en R base no está vectorizado para esta escala). El modelo ya entrenado está guardado en `modelo_nnet.rds` para quien solo quiera inspeccionar resultados sin reentrenar.

## Contenido de esta carpeta

- `analisis_red_neuronal.R` — script completo: descarga, muestra, entrenamiento, evaluación, gráficas.
- `modelo_nnet.rds` — modelo entrenado guardado.
- `resumen_modelo.csv`, `matriz_confusion.csv`, `confusiones_top.csv` — resultados numéricos reales.
- `graficas/` — 4 gráficas: dígitos reales de muestra, matriz de confusión, confusiones más frecuentes, errores reales del modelo.

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
