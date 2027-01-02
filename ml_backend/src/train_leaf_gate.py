from pathlib import Path
import random
import numpy as np
import tensorflow as tf
from PIL import Image, ImageOps

random.seed(42)
tf.keras.utils.set_random_seed(42)
ROOT = Path("ml_backend")
EXTERNAL = ROOT / "data/external"
SUFFIXES = {".jpg", ".jpeg", ".png", ".webp"}

def files(folder):
    return sorted(p for p in folder.rglob("*") if p.suffix.lower() in SUFFIXES)

def subfolders(folder):
    found = sorted(p for p in folder.iterdir() if p.is_dir())
    if not found:
        raise SystemExit(f"No folders inside {folder}")
    return found

def load(path):
    image = ImageOps.exif_transpose(Image.open(path)).convert("RGB")
    return np.asarray(image.resize((224, 224), Image.BILINEAR), dtype="float32")

# ---- Leaf photos (label 1) ----
lab_train, lab_test = [], []
for folder in subfolders(ROOT / "data/processed/train"):
    found = files(folder)
    lab_train += random.sample(found, min(200, len(found)))
for folder in subfolders(ROOT / "data/processed/test"):
    found = files(folder)
    lab_test += random.sample(found, min(100, len(found)))

# Half of PlantDoc is for training, the other half only for testing
field_train, field_test = [], []
for folder in subfolders(EXTERNAL / "plantdoc_selected"):
    found = files(folder)
    random.shuffle(found)
    field_train += found[:len(found) // 2]
    field_test += found[len(found) // 2:]

# ---- Non-leaf photos (label 0) ----
categories = subfolders(EXTERNAL / "101_ObjectCategories")
random.shuffle(categories)
other_train, other_test = [], []
for folder in categories[20:]:
    found = files(folder)
    other_train += random.sample(found, min(40, len(found)))
for folder in categories[:20]:          # object types never seen in training
    found = files(folder)
    other_test += random.sample(found, min(30, len(found)))

base = tf.keras.applications.MobileNetV2(
    input_shape=(224, 224, 3), include_top=False,
    weights="imagenet", pooling="avg")

def features(paths, flip=False):
    result = []
    for i in range(0, len(paths), 32):
        batch = np.stack([load(p) for p in paths[i:i + 32]]) / 127.5 - 1
        if flip:
            batch = batch[:, :, ::-1]
        result.append(base.predict(batch, verbose=0))
    return np.concatenate(result)

print("Reading training photos...")
x = np.concatenate([features(lab_train), features(field_train),
                    features(field_train, flip=True), features(other_train)])
leaf_count = len(lab_train) + 2 * len(field_train)
y = np.concatenate([np.ones(leaf_count), np.zeros(len(other_train))])
# Real field photos are few, so they count more
weight = np.concatenate([np.ones(len(lab_train)),
                         np.full(2 * len(field_train), 2.0),
                         np.ones(len(other_train))])

order = np.random.permutation(len(x))
x, y, weight = x[order], y[order], weight[order]

head = tf.keras.layers.Dense(
    1, activation="sigmoid",
    kernel_regularizer=tf.keras.regularizers.l2(1e-4))
classifier = tf.keras.Sequential([
    tf.keras.layers.Input(shape=(x.shape[1],)),
    tf.keras.layers.Dropout(0.3),
    head])
classifier.compile(optimizer=tf.keras.optimizers.Adam(1e-3),
                   loss="binary_crossentropy", metrics=["accuracy"])
print("Training the small leaf / not-leaf layer...")
classifier.fit(x, y, sample_weight=weight, epochs=15, batch_size=32, verbose=2)

# ---- Build the full model (input: pixels 0-255, same as the app) ----
inputs = tf.keras.layers.Input(shape=(224, 224, 3), batch_size=1)
z = tf.keras.layers.Rescaling(1.0 / 127.5, offset=-1)(inputs)
gate = tf.keras.Model(inputs, head(base(z)))

saved = ROOT / "models/leaf_gate_saved"
gate.export(str(saved))
converter = tf.lite.TFLiteConverter.from_saved_model(str(saved))
converter.optimizations = [tf.lite.Optimize.DEFAULT]
converter.target_spec.supported_types = [tf.float16]
output = ROOT / "models/tflite/leaf_gate_float16.tflite"
output.parent.mkdir(parents=True, exist_ok=True)
output.write_bytes(converter.convert())
print(f"\nSaved {output} ({output.stat().st_size / 1e6:.1f} MB)")

# ---- Test the saved TFLite file ----
interpreter = tf.lite.Interpreter(model_path=str(output))
interpreter.allocate_tensors()
in_index = interpreter.get_input_details()[0]["index"]
out_index = interpreter.get_output_details()[0]["index"]

def score(path):
    interpreter.set_tensor(in_index, load(path)[np.newaxis])
    interpreter.invoke()
    return float(interpreter.get_tensor(out_index)[0][0])

groups = {
    "Dataset test leaves": lab_test,
    "PlantDoc test leaves": field_test,
    "Unseen Caltech objects": other_test,
    "Your leaf photos": files(ROOT / "gate_test/leaves"),
    "Your unrelated photos": files(ROOT / "gate_test/unrelated"),
}
print("\n===== RESULTS (score 0.5 or more = accepted as leaf) =====")
for name, paths in groups.items():
    if not paths:
        print(f"{name}: no photos found")
        continue
    s = np.array([score(p) for p in paths])
    print(f"{name}: {len(s)} photos, accepted {(s >= 0.5).sum()}, "
          f"rejected {(s < 0.5).sum()}")
