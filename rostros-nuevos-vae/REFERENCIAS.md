# Referencias — Caras que nunca existieron: Autoencoder Variacional (VAE)

## Datos primarios

- **Olivetti Faces (base de datos ORL de rostros)** — AT&T Laboratories Cambridge, fotografiada entre abril de 1992 y abril de 1994. 400 fotos reales de 40 personas reales (10 fotos por persona), variando iluminación, expresión facial (ojos abiertos/cerrados, sonriendo o no) y detalles (lentes o no), sobre fondo oscuro homogéneo, en posición frontal.
  Acceso: `sklearn.datasets.fetch_olivetti_faces()`, que descarga automáticamente desde `https://ndownloader.figshare.com/files/5976027` (espejo mantenido por scikit-learn). Términos de uso originales: "When using these images, please give credit to AT&T Laboratories Cambridge" — dataset académico clásico (también conocido como ORL Database of Faces), de uso amplio y consolidado en investigación de reconocimiento facial y modelos generativos desde los años 90.

## Nota ética sobre el dataset

- Este es un dataset de rostros de personas reales, publicado originalmente por AT&T Laboratories Cambridge para investigación académica en reconocimiento facial, con más de 30 años de uso consolidado en la literatura de machine learning bajo esos términos. No se recolectó ni se procesó ningún dato biométrico nuevo para este análisis — se usa el archivo público tal como lo distribuye scikit-learn.
- El propósito de este video es estrictamente educativo (ilustrar cómo funciona un autoencoder variacional), no reconocimiento facial ni identificación de personas — el holdout se construyó deliberadamente separando personas completas (no fotos individuales) para evaluar generalización, nunca para intentar identificar a alguien.

## Metodología

- Arquitectura: VAE con encoder denso (4096 → 512 → 256 → μ/log-varianza de 32 dimensiones) y decoder denso simétrico (32 → 256 → 512 → 4096, activación sigmoide), implementado como subclase de `keras.Model` con `train_step` propio (sin usar una librería de VAEs preconstruida, para que el mecanismo —pérdida de reconstrucción + divergencia KL— quede visible en el código).
- Función de pérdida: entropía cruzada binaria de reconstrucción + divergencia KL con peso `β=0.001` (ponderación baja, priorizando fidelidad de reconstrucción sobre regularización estricta del espacio latente, dado el tamaño pequeño del dataset).
- División real: 8 de las 40 personas (80 fotos) separadas por completo como holdout **antes** de cualquier entrenamiento — nunca vistas ni en entrenamiento ni en validación. Las 32 personas restantes (320 fotos) se dividen 85%/15% en entrenamiento (272 fotos) y validación (48 fotos).
- Entrenamiento: 300 épocas, Adam (`learning_rate=1e-3`), batch size 32, semilla fija (`seed=42`) para reproducibilidad.
- Generación: se muestrean vectores de ruido normal estándar N(0,1) de 32 dimensiones directamente (no derivados de ninguna foto real) y se decodifican — el proceso genuino de generación de un VAE.

## Notas de honestidad metodológica

- **Sobreajuste real y declarado:** el error de reconstrucción en entrenamiento (MSE 0.0014) es 9.3 veces menor que en el holdout (MSE 0.0129) — con solo 272 imágenes de entrenamiento para un espacio de 4.096 píxeles, cierto grado de memorización es inevitable y se reporta explícitamente, no se oculta ni se disfraza con una cifra única de "precisión".
- **Variabilidad real entre corridas:** aunque el script fija semillas (`np.random.seed(42)`, `tf.random.set_seed(42)`), el entrenamiento en TensorFlow no es perfectamente determinista entre ejecuciones (paralelismo interno de operaciones en CPU) — dos corridas del mismo script dieron MSE de holdout de 0.0133 y 0.0129, una variación de ~3%. Se reporta el número de la corrida más reciente y se declara esta variabilidad, en vez de presentar una cifra como si fuera exacta hasta el último decimal.
- **Las caras generadas son borrosas**, una limitación real y conocida de los VAE (a diferencia de las GAN, que pueden producir imágenes más nítidas pero con entrenamiento mucho menos estable) — se declara como propiedad esperada del método, no como una falla inesperada.
- **Dataset pequeño (400 fotos, 40 personas):** un dataset de este tamaño no permite ningún tipo de generalización a poblaciones distintas a las 40 personas fotografiadas (mismo estudio, mismas condiciones de laboratorio, década de los 90) — no se presenta como representativo de la diversidad de rostros humanos en general.
- **El peso β=0.001 de la divergencia KL se eligió por experimentación**, no por una búsqueda sistemática (a diferencia de la validación cruzada real hecha en `validacion-cruzada-knn/`) — se declara como una limitación de alcance de este demo específico, enfocado en ilustrar el concepto y no en optimizar exhaustivamente el modelo.
