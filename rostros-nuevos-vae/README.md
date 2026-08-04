# Caras que nunca existieron: Autoencoder Variacional (VAE)

**Modelo:** Autoencoder Variacional (VAE), implementado desde cero en Keras/TensorFlow (Python) — encoder y decoder densos, espacio latente de 32 dimensiones, entrenado 300 épocas.
**Datos:** 400 fotos reales de 40 personas reales (Olivetti Faces, AT&T Laboratories Cambridge, 1992-1994), 64×64 píxeles en escala de grises.

## Nota sobre el lenguaje

A diferencia del resto del repositorio (R primero, Python como réplica), este análisis es **Python primero**: ni R ni Python tenían un framework de deep learning instalado al iniciar este proyecto, y se optó por Keras/TensorFlow por ser el ecosistema más maduro para autoencoders variacionales. `nnet` (usado en `digitos-red-neuronal/`) no tiene la capacidad de construir esta arquitectura.

## Resultado

- El error real de reconstrucción (MSE) en el conjunto de entrenamiento fue **0.0014**, frente a **0.0129** en un holdout de **8 personas completas que el modelo nunca vio entrenando** — 9.3 veces más alto, una brecha real de sobreajuste, esperable con solo 272 fotos de entrenamiento para reconstruir imágenes de 4.096 píxeles.
- Muestreando ruido puro (N(0,1)) en el espacio latente y decodificándolo, el modelo genera caras nuevas, reconocibles como rostros humanos, que no corresponden a ninguna foto real del dataset — borrosas, como es típico en un VAE, pero con rasgos coherentes (ojos, nariz, boca, a veces lentes).
- La interpolación real entre los códigos latentes de dos personas reales del holdout produce una transición suave y continua de un rostro a otro — evidencia de que el espacio latente aprendido es continuo, no una simple memorización de 320 puntos aislados.
- Al reconstruir personas nunca vistas, el VAE captura pose y orientación general, pero tiende a "promediar" rasgos distintivos (por ejemplo, dientes visibles en una sonrisa se vuelven un borrón) — la limitación real y esperada de comprimir una cara a solo 32 números.

## Datos de entrada

| Fuente | Qué mide | Acceso |
|---|---|---|
| Olivetti Faces — AT&T Laboratories Cambridge (1992-1994) | 400 fotos reales, 40 personas reales, 10 fotos por persona, variando iluminación, expresión y accesorios (lentes) | `sklearn.datasets.fetch_olivetti_faces()` (descarga automática desde el repositorio de scikit-learn) |

Detalle completo, incluida la nota sobre uso ético de este dataset, en [REFERENCIAS.md](REFERENCIAS.md).

## Reproducir

```bash
pip install tensorflow scikit-learn matplotlib numpy
python3 analisis_vae_rostros.py
```

Tiempo real de entrenamiento: ~47 segundos en CPU (sin GPU).

## Contenido de esta carpeta

- `analisis_vae_rostros.py` — script completo: carga de datos, arquitectura del VAE, entrenamiento, evaluación en holdout por persona, generación y gráficas.
- `resumen_vae.csv` — resultados numéricos reales (tamaños de muestra, pérdidas finales, error de reconstrucción).
- `graficas/01_curvas_entrenamiento.png` — pérdida real de reconstrucción y divergencia KL por época.
- `graficas/02_reconstruccion_holdout.png` — reconstrucción real de personas nunca vistas durante el entrenamiento.
- `graficas/03_caras_generadas.png` — gráfica principal: 16 caras generadas desde ruido puro, ninguna corresponde a una foto real.
- `graficas/04_interpolacion_latente.png` — transición real de una persona real a otra, en el espacio latente.
- `graficas/overlays/` — las mismas 4 gráficas, recortadas en lienzo horizontal 16:9 (1920×1080), sin título/subtítulo/caption horneado, listas para usarse como overlay en edición de video.

Ver [REFERENCIAS.md](REFERENCIAS.md) para citas completas y notas de honestidad metodológica.
