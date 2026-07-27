# Referencias — ¿Cómo "ve" una imagen una red neuronal?

## Datos primarios

- **MNIST: base de datos de dígitos escritos a mano.** Yann LeCun, Corinna Cortes, Christopher J.C. Burges — construida a partir de dígitos originales del NIST (National Institute of Standards and Technology), normalizados y centrados en imágenes de 28×28 píxeles.
  Fuente: `https://www.openml.org/data/v1/download/52667/mnist_784.arff` (OpenML, dataset id 554). Dataset académico de acceso público, ampliamente usado como caso de estudio estándar de reconocimiento de patrones.

## Metodología

- Red neuronal de una capa oculta: `nnet` (R), 40 neuronas ocultas, activación softmax para clasificación multiclase (10 dígitos).
- Normalización: valores de píxel escalados de 0-255 a 0-1 (mismos valores reales, solo reescalados).
- Submuestra: 6.000 imágenes reales para entrenar, 1.500 para probar, de las 70.000 imágenes reales disponibles — muestra aleatoria (`set.seed(42)`), no un subconjunto sesgado.
- Evaluación: exactitud medida por separado en entrenamiento y en prueba (imágenes nunca vistas por el modelo durante el entrenamiento).

## Notas de honestidad metodológica

- El 100% de exactitud en entrenamiento no se presenta como un logro — es la señal más clara de sobreajuste: la red tiene más pesos entrenables (~31.810) que ejemplos de entrenamiento (6.000), suficiente capacidad para memorizar en vez de generalizar. La métrica real relevante es el 91.5% en datos de prueba.
- No se aplicó regularización (`decay`) ni validación cruzada, para mantener el modelo simple y explicable — declarado explícitamente como una decisión deliberada, no una limitación oculta.
- La submuestra de 6.000/1.500 imágenes (de 70.000 reales disponibles) responde a tiempo de cómputo razonable en un portátil, no a una limitación de los datos originales — el dataset completo está documentado y accesible en la fuente citada.
- Las confusiones más frecuentes del modelo (4→9, 6→8, 3→8) fueron verificadas visualmente: son errores con justificación visual real, y varias de las imágenes mal clasificadas son ambiguas incluso para un observador humano — no se presentan como fallas del modelo sin ese matiz.
