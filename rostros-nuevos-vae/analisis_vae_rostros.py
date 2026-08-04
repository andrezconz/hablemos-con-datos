"""
Demo: Autoencoder Variacional (VAE) sobre rostros reales.
Datos reales: Olivetti Faces (AT&T Laboratories Cambridge, 1992-1994),
400 fotos reales de 40 personas reales, 64x64 escala de grises.
"""

import io
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from PIL import Image
from sklearn.datasets import fetch_olivetti_faces
from sklearn.model_selection import train_test_split
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers

os.makedirs("graficas", exist_ok=True)
os.makedirs("graficas/overlays", exist_ok=True)
np.random.seed(42)
tf.random.set_seed(42)

BG = "#f6f2e9"
FG = "#171b24"
ACCENT = "#1f6f6f"
ACCENT2 = "#c0392b"
plt.rcParams.update({
    "figure.facecolor": BG, "axes.facecolor": BG, "savefig.facecolor": BG,
    "axes.edgecolor": FG, "text.color": FG, "axes.labelcolor": FG,
    "xtick.color": FG, "ytick.color": FG, "font.size": 11,
})

# Overlays para edicion de video: mismas figuras, SIN titulo/subtitulo/caption
# horneados en la imagen (para que no compitan con texto agregado en edicion),
# recortadas en lienzo horizontal 16:9 fijo (1920x1080) con el mismo fondo
# crema del canal, contenido centrado.
CANVAS_W, CANVAS_H = 1920, 1080
BG_RGB = (246, 242, 233)  # equivalente RGB de BG = "#f6f2e9"

def guardar_overlay_horizontal(fig, ruta_salida, dpi=200):
    buf = io.BytesIO()
    fig.savefig(buf, format="png", dpi=dpi, bbox_inches="tight", facecolor=BG)
    buf.seek(0)
    img = Image.open(buf).convert("RGB")
    escala = min(CANVAS_W / img.width, CANVAS_H / img.height)
    nuevo_w, nuevo_h = int(img.width * escala), int(img.height * escala)
    img_reescalada = img.resize((nuevo_w, nuevo_h), Image.LANCZOS)
    lienzo = Image.new("RGB", (CANVAS_W, CANVAS_H), BG_RGB)
    x = (CANVAS_W - nuevo_w) // 2
    y = (CANVAS_H - nuevo_h) // 2
    lienzo.paste(img_reescalada, (x, y))
    lienzo.save(ruta_salida)

## ------------------------------------------------------------------
## 1) Cargar datos reales: 400 fotos reales, 40 personas reales
## ------------------------------------------------------------------
datos = fetch_olivetti_faces()
imagenes = datos.images.astype("float32")  # (400, 64, 64), ya en [0, 1]
personas = datos.target

print(f"Fotos reales totales: {imagenes.shape[0]}")
print(f"Personas reales distintas: {len(set(personas))} (10 fotos reales cada una)")

# Holdout real: 8 personas completas (80 fotos) que el modelo nunca entrena.
# Separar por PERSONA, no por foto individual, para probar generalizacion real
# a caras que el modelo jamas vio, no solo a otra foto de la misma persona.
personas_unicas = np.unique(personas)
rng = np.random.RandomState(42)
personas_holdout = rng.choice(personas_unicas, size=8, replace=False)
mascara_holdout = np.isin(personas, personas_holdout)

x_holdout = imagenes[mascara_holdout]
x_dev = imagenes[~mascara_holdout]
print(f"Personas reales en holdout (nunca entrenadas): {len(personas_holdout)} ({x_holdout.shape[0]} fotos)")
print(f"Fotos reales de desarrollo (entrenamiento): {x_dev.shape[0]}")

x_dev_flat = x_dev.reshape((x_dev.shape[0], -1))
x_holdout_flat = x_holdout.reshape((x_holdout.shape[0], -1))

x_train_flat, x_val_flat = train_test_split(x_dev_flat, test_size=0.15, random_state=42)
print(f"Entrenamiento real: {x_train_flat.shape[0]} | Validacion real: {x_val_flat.shape[0]}")

## ------------------------------------------------------------------
## 2) Arquitectura del VAE: encoder -> espacio latente -> decoder
## ------------------------------------------------------------------
DIM_ENTRADA = 4096
DIM_LATENTE = 32

class MuestreoLatente(layers.Layer):
    def call(self, inputs):
        mu, log_var = inputs
        epsilon = tf.random.normal(shape=tf.shape(mu))
        return mu + tf.exp(0.5 * log_var) * epsilon

entrada = keras.Input(shape=(DIM_ENTRADA,))
h = layers.Dense(512, activation="relu")(entrada)
h = layers.Dense(256, activation="relu")(h)
mu = layers.Dense(DIM_LATENTE, name="mu")(h)
log_var = layers.Dense(DIM_LATENTE, name="log_var")(h)
z = MuestreoLatente()([mu, log_var])
encoder = keras.Model(entrada, [mu, log_var, z], name="encoder")

entrada_latente = keras.Input(shape=(DIM_LATENTE,))
h = layers.Dense(256, activation="relu")(entrada_latente)
h = layers.Dense(512, activation="relu")(h)
salida = layers.Dense(DIM_ENTRADA, activation="sigmoid")(h)
decoder = keras.Model(entrada_latente, salida, name="decoder")

class VAE(keras.Model):
    def __init__(self, encoder, decoder, peso_kl=0.001, **kwargs):
        super().__init__(**kwargs)
        self.encoder = encoder
        self.decoder = decoder
        self.peso_kl = peso_kl
        self.perdida_total = keras.metrics.Mean(name="perdida_total")
        self.perdida_reconstruccion = keras.metrics.Mean(name="perdida_reconstruccion")
        self.perdida_kl = keras.metrics.Mean(name="perdida_kl")

    @property
    def metrics(self):
        return [self.perdida_total, self.perdida_reconstruccion, self.perdida_kl]

    def train_step(self, datos):
        with tf.GradientTape() as tape:
            mu, log_var, z = self.encoder(datos)
            reconstruccion = self.decoder(z)
            perdida_recon = tf.reduce_mean(
                tf.reduce_sum(keras.losses.binary_crossentropy(datos[:, :, None], reconstruccion[:, :, None]), axis=1)
            )
            perdida_kl = -0.5 * tf.reduce_mean(
                tf.reduce_sum(1 + log_var - tf.square(mu) - tf.exp(log_var), axis=1)
            )
            perdida = perdida_recon + self.peso_kl * perdida_kl
        grads = tape.gradient(perdida, self.trainable_weights)
        self.optimizer.apply_gradients(zip(grads, self.trainable_weights))
        self.perdida_total.update_state(perdida)
        self.perdida_reconstruccion.update_state(perdida_recon)
        self.perdida_kl.update_state(perdida_kl)
        return {m.name: m.result() for m in self.metrics}

    def test_step(self, datos):
        mu, log_var, z = self.encoder(datos)
        reconstruccion = self.decoder(z)
        perdida_recon = tf.reduce_mean(
            tf.reduce_sum(keras.losses.binary_crossentropy(datos[:, :, None], reconstruccion[:, :, None]), axis=1)
        )
        perdida_kl = -0.5 * tf.reduce_mean(
            tf.reduce_sum(1 + log_var - tf.square(mu) - tf.exp(log_var), axis=1)
        )
        perdida = perdida_recon + self.peso_kl * perdida_kl
        self.perdida_total.update_state(perdida)
        self.perdida_reconstruccion.update_state(perdida_recon)
        self.perdida_kl.update_state(perdida_kl)
        return {m.name: m.result() for m in self.metrics}

## ------------------------------------------------------------------
## 3) Entrenamiento real
## ------------------------------------------------------------------
vae = VAE(encoder, decoder, peso_kl=0.001)
vae.compile(optimizer=keras.optimizers.Adam(learning_rate=1e-3))

historia = vae.fit(
    x_train_flat,
    validation_data=(x_val_flat,),
    epochs=300, batch_size=32, verbose=0,
)

perdida_final_train = historia.history["perdida_total"][-1]
perdida_final_val = historia.history["val_perdida_total"][-1]
print(f"\nPerdida real final (entrenamiento): {perdida_final_train:.2f}")
print(f"Perdida real final (validacion): {perdida_final_val:.2f}")

## ------------------------------------------------------------------
## 4) Evaluacion real en el holdout: reconstruir personas nunca vistas
## ------------------------------------------------------------------
mu_holdout, log_var_holdout, z_holdout = encoder.predict(x_holdout_flat, verbose=0)
recon_holdout = decoder.predict(z_holdout, verbose=0)
error_reconstruccion_holdout = np.mean((x_holdout_flat - recon_holdout) ** 2)
print(f"Error real de reconstruccion (MSE) en holdout (8 personas nunca vistas): {error_reconstruccion_holdout:.4f}")

mu_train, _, z_train = encoder.predict(x_train_flat, verbose=0)
recon_train = decoder.predict(z_train, verbose=0)
error_reconstruccion_train = np.mean((x_train_flat - recon_train) ** 2)
print(f"Error real de reconstruccion (MSE) en entrenamiento: {error_reconstruccion_train:.4f}")

with open("resumen_vae.csv", "w") as f:
    f.write("metrica,valor\n")
    f.write(f"fotos_entrenamiento,{x_train_flat.shape[0]}\n")
    f.write(f"fotos_validacion,{x_val_flat.shape[0]}\n")
    f.write(f"fotos_holdout,{x_holdout_flat.shape[0]}\n")
    f.write(f"personas_holdout,{len(personas_holdout)}\n")
    f.write(f"dim_latente,{DIM_LATENTE}\n")
    f.write(f"epocas,300\n")
    f.write(f"perdida_final_entrenamiento,{perdida_final_train:.4f}\n")
    f.write(f"perdida_final_validacion,{perdida_final_val:.4f}\n")
    f.write(f"mse_reconstruccion_entrenamiento,{error_reconstruccion_train:.6f}\n")
    f.write(f"mse_reconstruccion_holdout,{error_reconstruccion_holdout:.6f}\n")

## ------------------------------------------------------------------
## 5) Grafica: curvas reales de entrenamiento (reconstruccion + KL)
## ------------------------------------------------------------------
fig, axes = plt.subplots(1, 2, figsize=(11, 4.5))
axes[0].plot(historia.history["perdida_reconstruccion"], color=ACCENT, label="Entrenamiento")
axes[0].plot(historia.history["val_perdida_reconstruccion"], color=ACCENT2, label="Validacion")
axes[0].set_title("Perdida de reconstruccion real")
axes[0].set_xlabel("Epoca"); axes[0].set_ylabel("Perdida (binary cross-entropy)")
axes[0].legend(frameon=False)

axes[1].plot(historia.history["perdida_kl"], color=ACCENT, label="Entrenamiento")
axes[1].plot(historia.history["val_perdida_kl"], color=ACCENT2, label="Validacion")
axes[1].set_title("Divergencia KL real (regularizacion del espacio latente)")
axes[1].set_xlabel("Epoca"); axes[1].set_ylabel("Perdida KL")
axes[1].legend(frameon=False)

fig.suptitle("Entrenamiento real del VAE, 300 epocas", fontsize=14, fontweight="bold")
fig.tight_layout()
fig.savefig("graficas/01_curvas_entrenamiento.png", dpi=200, bbox_inches="tight")
plt.close(fig)

# --- Version overlay: mismas curvas, sin titulo/subtitulo horneado ---
fig, axes = plt.subplots(1, 2, figsize=(11, 4.5))
axes[0].plot(historia.history["perdida_reconstruccion"], color=ACCENT, linewidth=2.2, label="Entrenamiento")
axes[0].plot(historia.history["val_perdida_reconstruccion"], color=ACCENT2, linewidth=2.2, label="Validacion")
axes[0].set_xlabel("Epoca"); axes[0].set_ylabel("Perdida de reconstruccion")
axes[0].legend(frameon=False)
axes[1].plot(historia.history["perdida_kl"], color=ACCENT, linewidth=2.2, label="Entrenamiento")
axes[1].plot(historia.history["val_perdida_kl"], color=ACCENT2, linewidth=2.2, label="Validacion")
axes[1].set_xlabel("Epoca"); axes[1].set_ylabel("Divergencia KL")
axes[1].legend(frameon=False)
fig.tight_layout()
guardar_overlay_horizontal(fig, "graficas/overlays/01_curvas_entrenamiento_horizontal.png")
plt.close(fig)

## ------------------------------------------------------------------
## 6) Grafica principal: reconstruccion real de caras del holdout
##    (personas que el modelo nunca vio durante el entrenamiento)
## ------------------------------------------------------------------
n_mostrar = 8
fig, axes = plt.subplots(2, n_mostrar, figsize=(2 * n_mostrar, 4.4))
for i in range(n_mostrar):
    axes[0, i].imshow(x_holdout[i], cmap="gray", vmin=0, vmax=1)
    axes[0, i].axis("off")
    axes[1, i].imshow(recon_holdout[i].reshape(64, 64), cmap="gray", vmin=0, vmax=1)
    axes[1, i].axis("off")
axes[0, 0].set_title("Real", loc="left", fontsize=11, color=FG)
axes[1, 0].set_title("Reconstruida por el VAE", loc="left", fontsize=11, color=FG)
fig.suptitle("Reconstruccion real de personas que el VAE NUNCA vio entrenando",
             fontsize=13, fontweight="bold")
fig.text(0.01, 0.01, "Fuente: Olivetti Faces (AT&T Laboratories Cambridge, 1992-1994)", fontsize=8, color="#6b6558")
fig.tight_layout(rect=[0, 0.03, 1, 0.95])
fig.savefig("graficas/02_reconstruccion_holdout.png", dpi=200, bbox_inches="tight")
plt.close(fig)

# --- Version overlay: mismo grid, sin titulo/subtitulo/caption horneado ---
# se conservan solo las etiquetas de fila (Real / VAE), minimas y estructurales.
fig, axes = plt.subplots(2, n_mostrar, figsize=(2 * n_mostrar, 4.4))
for i in range(n_mostrar):
    axes[0, i].imshow(x_holdout[i], cmap="gray", vmin=0, vmax=1)
    axes[0, i].axis("off")
    axes[1, i].imshow(recon_holdout[i].reshape(64, 64), cmap="gray", vmin=0, vmax=1)
    axes[1, i].axis("off")
axes[0, 0].set_title("Real", loc="left", fontsize=11, color=FG)
axes[1, 0].set_title("VAE", loc="left", fontsize=11, color=FG)
fig.tight_layout()
guardar_overlay_horizontal(fig, "graficas/overlays/02_reconstruccion_holdout_horizontal.png")
plt.close(fig)

## ------------------------------------------------------------------
## 7) Grafica: caras generadas real: muestrear el espacio latente
##    con ruido puro (N(0,1)) y decodificar -- caras que NUNCA existieron
## ------------------------------------------------------------------
n_generar = 16
z_muestreado = np.random.RandomState(7).normal(size=(n_generar, DIM_LATENTE)).astype("float32")
caras_generadas = decoder.predict(z_muestreado, verbose=0)

fig, axes = plt.subplots(2, 8, figsize=(16, 4.4))
for i, ax in enumerate(axes.flat):
    ax.imshow(caras_generadas[i].reshape(64, 64), cmap="gray", vmin=0, vmax=1)
    ax.axis("off")
fig.suptitle("16 caras reales... que nunca existieron", fontsize=14, fontweight="bold")
fig.text(0.01, 0.01, "Generadas muestreando ruido normal en el espacio latente del VAE, sin partir de ninguna foto real.",
         fontsize=8, color="#6b6558")
fig.tight_layout(rect=[0, 0.03, 1, 0.94])
fig.savefig("graficas/03_caras_generadas.png", dpi=200, bbox_inches="tight")
plt.close(fig)

# --- Version overlay: puro grid de caras generadas, sin texto horneado ---
fig, axes = plt.subplots(2, 8, figsize=(16, 4.4))
for i, ax in enumerate(axes.flat):
    ax.imshow(caras_generadas[i].reshape(64, 64), cmap="gray", vmin=0, vmax=1)
    ax.axis("off")
fig.tight_layout()
guardar_overlay_horizontal(fig, "graficas/overlays/03_caras_generadas_horizontal.png")
plt.close(fig)

## ------------------------------------------------------------------
## 8) Grafica: interpolacion real en el espacio latente entre 2 caras
##    reales del holdout -- morphing suave de una persona a otra
## ------------------------------------------------------------------
n_pasos = 8
z_a, z_b = z_holdout[0], z_holdout[1]
alphas = np.linspace(0, 1, n_pasos)
z_interp = np.array([(1 - a) * z_a + a * z_b for a in alphas], dtype="float32")
interp_decodificada = decoder.predict(z_interp, verbose=0)

fig, axes = plt.subplots(1, n_pasos, figsize=(2 * n_pasos, 2.4))
for i, ax in enumerate(axes):
    ax.imshow(interp_decodificada[i].reshape(64, 64), cmap="gray", vmin=0, vmax=1)
    ax.axis("off")
fig.suptitle("Interpolacion real en el espacio latente: de una persona real a otra",
             fontsize=12, fontweight="bold")
fig.tight_layout(rect=[0, 0, 1, 0.88])
fig.savefig("graficas/04_interpolacion_latente.png", dpi=200, bbox_inches="tight")
plt.close(fig)

# --- Version overlay: pura tira de interpolacion, sin titulo horneado ---
fig, axes = plt.subplots(1, n_pasos, figsize=(2 * n_pasos, 2.4))
for i, ax in enumerate(axes):
    ax.imshow(interp_decodificada[i].reshape(64, 64), cmap="gray", vmin=0, vmax=1)
    ax.axis("off")
fig.tight_layout()
guardar_overlay_horizontal(fig, "graficas/overlays/04_interpolacion_latente_horizontal.png")
plt.close(fig)

print("\n--- LISTO ---")
print("Grafica principal: graficas/03_caras_generadas.png")
print("Graficas de apoyo: graficas/01, 02, 04")
print("Overlays horizontales (16:9, sin texto horneado): graficas/overlays/")
print("Tabla: resumen_vae.csv")
