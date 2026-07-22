# Criterios de contenido

Este repositorio es una referencia técnica: qué modelo se usó, de dónde salieron los datos, y cómo reproducir el resultado. Antes de agregar un nuevo análisis, revisar esta lista.

## Qué debe incluir cada análisis nuevo

- **Modelo o técnica**: nombre exacto y librería/paquete usado (ej. `glmnet::cv.glmnet`, `stats::kmeans`, `survival::coxph`).
- **Datos reales, con fuente verificable**: dataset público o API con enlace directo, fecha de acceso, y licencia. Nada de datos inventados o sintéticos presentados como reales.
- **Metodología**: parámetros relevantes, validación usada (cross-validation, silueta, log-rank, etc.).
- **Resultado**: números reales, con matices declarados explícitamente — si un resultado no es significativo, se reporta igual; si un supuesto del modelo no se cumple, se declara; si una fuente tiene menor rigor evidencial que otra (ej. compilación histórica vs. dataset académico), se dice.
- **Instrucciones de reproducción**: comando exacto para correr el script desde su carpeta.
- **`README.md` + `REFERENCIAS.md`** por carpeta, siguiendo el mismo formato que las carpetas existentes.

## Qué NO debe incluir

- **Nada sobre cómo se produjo el contenido**: sin guiones narrativos, sin numeración de episodios, sin notas de producción para video o redes sociales.
- **Sin branding de plataforma**: nombres de archivo/carpeta no deben referirse a TikTok, YouTube, Reels, carrusel, etc. — usar términos neutrales de formato (`vertical`, `horizontal`) cuando aplique a gráficas en distintas proporciones.
- **Sin numeración de episodio** en comentarios de código, nombres de archivo o texto de documentación (ej. "Episodio 5"). El nombre de la carpeta debe describir la técnica o pregunta analítica, no un número de secuencia.
- **Sin comentarios de proceso creativo**: nada como "esto se presenta en el minuto X del video" o "ver la Escena N del guion".

## Excepción: terminología estadística legítima

Algunos términos de dominio usan la palabra "episodio" con un significado técnico ajeno a la producción de video — por ejemplo, en análisis de supervivencia, un **"episodio de liderazgo"** ("leadership spell") es el período continuo que una persona pasa en el cargo, la unidad de análisis del dataset Archigos. Esto es terminología estadística real y debe conservarse tal cual; no debe confundirse ni eliminarse al revisar contra los criterios de arriba.

## Estructura de carpeta esperada

Cada carpeta de análisis es autocontenida (scripts, datos y gráficas como archivos hermanos, sin subcarpetas de producción):

```
nombre-tecnica-descriptivo/
├── README.md              # modelo, datos, resultado, cómo reproducir
├── REFERENCIAS.md          # fuentes exactas, metodología, notas de honestidad
├── script_analisis.R       # o .py
├── datos.csv / .json       # datos de entrada y/o salida
└── graficas/                # gráficas generadas
```
