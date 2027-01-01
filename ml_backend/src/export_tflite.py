import argparse
import shutil
import time
from pathlib import Path

import numpy as np
import tensorflow as tf

from data_loader import validation_dataset, CLASSES


# ----------------------------------------------------------------------
# Usage:
#   python ml_backend\src\export_tflite.py ml_backend\models\mobilenet_frozen.keras
# ----------------------------------------------------------------------
parser = argparse.ArgumentParser(description="Convert a .keras model to TFLite")
parser.add_argument("model_path", help="Path to the .keras model file")
args = parser.parse_args()

MODEL_PATH = Path(args.model_path)
NAME = MODEL_PATH.stem
TFLITE_FOLDER = Path("ml_backend/models/tflite")
TFLITE_FOLDER.mkdir(parents=True, exist_ok=True)

# Layers that only matter during training
TRAINING_ONLY_LAYERS = (
    tf.keras.layers.InputLayer,
    tf.keras.layers.RandomFlip,
    tf.keras.layers.RandomRotation,
    tf.keras.layers.RandomZoom,
    tf.keras.layers.RandomBrightness,
    tf.keras.layers.RandomContrast,
)

# ----------------------------------------------------------------------
# Step 1: load the model and build an inference-only copy
# ----------------------------------------------------------------------
print("\nLoading model:", MODEL_PATH)
model = tf.keras.models.load_model(MODEL_PATH)

inputs = tf.keras.layers.Input(shape=(224, 224, 3))
x = inputs
for layer in model.layers:
    if isinstance(layer, TRAINING_ONLY_LAYERS):
        continue
    x = layer(x)
inference_model = tf.keras.Model(inputs, x)

# Check that the copy gives the same answers as the original
for images, labels in validation_dataset.take(1):
    original_output = model.predict(images, verbose=0)
    copy_output = inference_model.predict(images, verbose=0)
    difference = float(np.max(np.abs(original_output - copy_output)))
    print(f"Largest difference between original and inference copy: {difference:.8f}")

# ----------------------------------------------------------------------
# Step 2: convert to TFLite in three ways
# ----------------------------------------------------------------------
def convert(keras_model, mode):
    """mode: 'float32', 'float16' or 'dynamic' (8-bit weights)."""

    def configure(converter):
        if mode == "float16":
            converter.optimizations = [tf.lite.Optimize.DEFAULT]
            converter.target_spec.supported_types = [tf.float16]
        elif mode == "dynamic":
            converter.optimizations = [tf.lite.Optimize.DEFAULT]

    try:
        converter = tf.lite.TFLiteConverter.from_keras_model(keras_model)
        configure(converter)
        return converter.convert()
    except Exception as error:
        print(f"  Direct conversion failed ({error}). Trying the SavedModel route...")
        export_folder = TFLITE_FOLDER / "saved_model_temp"
        if export_folder.exists():
            shutil.rmtree(export_folder)
        keras_model.export(str(export_folder))
        converter = tf.lite.TFLiteConverter.from_saved_model(str(export_folder))
        configure(converter)
        return converter.convert()


tflite_files = {}

for mode in ["float32", "float16", "dynamic"]:
    print(f"\nConverting ({mode}) ...")
    tflite_bytes = convert(inference_model, mode)
    path = TFLITE_FOLDER / f"{NAME}_{mode}.tflite"
    path.write_bytes(tflite_bytes)
    tflite_files[mode] = path
    print(f"  Saved {path}  ({path.stat().st_size / 1_000_000:.2f} MB)")

# Save the class names, in the order the model uses
labels_path = TFLITE_FOLDER / "labels.txt"
labels_path.write_text("\n".join(CLASSES) + "\n", encoding="utf-8")
print("\nClass names saved to:", labels_path)

# ----------------------------------------------------------------------
# Step 3: test every TFLite file on the validation images
# ----------------------------------------------------------------------
print("\nLoading validation images ...")
all_images = []
all_labels = []
for images, labels in validation_dataset:
    all_images.append(images.numpy())
    all_labels.append(labels.numpy())
all_images = np.concatenate(all_images).astype(np.float32)
all_labels = np.concatenate(all_labels)

keras_predictions = np.argmax(
    inference_model.predict(all_images, batch_size=16, verbose=0), axis=1
)
keras_accuracy = float(np.mean(keras_predictions == all_labels))


def run_tflite(path):
    interpreter = tf.lite.Interpreter(model_path=str(path))
    interpreter.allocate_tensors()
    input_index = interpreter.get_input_details()[0]["index"]
    output_index = interpreter.get_output_details()[0]["index"]

    predictions = []
    start = time.time()
    for image in all_images:
        interpreter.set_tensor(input_index, image[np.newaxis, ...])
        interpreter.invoke()
        scores = interpreter.get_tensor(output_index)[0]
        predictions.append(int(np.argmax(scores)))
    milliseconds = 1000.0 * (time.time() - start) / len(all_images)
    return np.array(predictions), milliseconds


print("\n=========== TFLITE CHECK (validation images) ===========")
print(f"Keras model accuracy: {keras_accuracy * 100:.2f}%")
print(f"{'File':34s} {'Size MB':>8s} {'Accuracy':>9s} {'Same as Keras':>14s} {'ms/image (PC)':>14s}")

for mode, path in tflite_files.items():
    predictions, milliseconds = run_tflite(path)
    accuracy = float(np.mean(predictions == all_labels))
    same = float(np.mean(predictions == keras_predictions))
    size_mb = path.stat().st_size / 1_000_000
    print(
        f"{path.name:34s} {size_mb:8.2f} {accuracy * 100:8.2f}% "
        f"{same * 100:13.2f}% {milliseconds:14.1f}"
    )

# Remove the temporary folder if the fallback route was used
temp_folder = TFLITE_FOLDER / "saved_model_temp"
if temp_folder.exists():
    shutil.rmtree(temp_folder)

print("\nExport finished.")