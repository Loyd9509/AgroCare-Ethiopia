"""
evaluate_realworld.py

Tests an AgroCare model on PlantDoc photos (real-world photos from the web).
PlantDoc is used ONLY for testing. The model has never seen these images.

Only the 7 PlantDoc classes that match AgroCare classes are used.
PlantDoc has no healthy maize or healthy potato photos, so those two
AgroCare classes cannot be tested here.

Run it from the main project folder:
    python ml_backend\\src\\evaluate_realworld.py
    python ml_backend\\src\\evaluate_realworld.py ml_backend\\models\\baseline_seeded.keras
"""

import argparse
import csv
import json
from pathlib import Path

import numpy as np
import tensorflow as tf

from sklearn.metrics import classification_report, confusion_matrix

from data_loader import validation_dataset, CLASSES


# ----------------------------------------------------------------------
# Settings
# ----------------------------------------------------------------------
parser = argparse.ArgumentParser(description="Test a model on PlantDoc photos")
parser.add_argument(
    "model_path",
    nargs="?",
    default="ml_backend/models/mobilenet_frozen.keras",
    help="Path to the .keras model file"
)
args = parser.parse_args()

MODEL_PATH = Path(args.model_path)
PLANTDOC_PATH = Path("ml_backend/data/external/plantdoc_selected")
RESULTS_FOLDER = Path("ml_backend/results")
IMAGE_SIZE = (224, 224)
IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png"}

# PlantDoc folder name  ->  AgroCare class name
FOLDER_TO_CLASS = {
    "Tomato Early blight leaf": "Tomato___Early_blight",
    "Tomato leaf late blight": "Tomato___Late_blight",
    "Tomato leaf": "Tomato___healthy",
    "Corn rust leaf": "Corn_(maize)___Common_rust_",
    "Corn Gray leaf spot": "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
    "Potato leaf early blight": "Potato___Early_blight",
    "Potato leaf late blight": "Potato___Late_blight",
}

SHORT_NAMES = [
    "TomEarly", "TomLate", "TomHealthy",
    "MaizeRust", "MaizeGray", "MaizeHealthy",
    "PotEarly", "PotLate", "PotHealthy",
]

healthy_indexes = [i for i, name in enumerate(CLASSES) if name.endswith("healthy")]


# ----------------------------------------------------------------------
# Step 1: load the PlantDoc images (same way as the training images)
# ----------------------------------------------------------------------
def load_image(path):
    data = tf.io.read_file(str(path))
    image = tf.io.decode_image(data, channels=3, expand_animations=False)
    image = tf.image.resize(image, IMAGE_SIZE)  # bilinear, like image_dataset_from_directory
    return np.asarray(image.numpy(), dtype="float32")


print("\nLoading PlantDoc images ...")
file_paths = []
true_labels = []
images = []
unreadable = []

for folder_name, class_name in FOLDER_TO_CLASS.items():
    folder = PLANTDOC_PATH / folder_name
    for file in sorted(folder.iterdir()):
        if file.suffix.lower() not in IMAGE_SUFFIXES:
            continue
        try:
            images.append(load_image(file))
            file_paths.append(file)
            true_labels.append(CLASSES.index(class_name))
        except Exception as error:  # noqa: BLE001
            unreadable.append((file.name, str(error)[:80]))

true_labels = np.array(true_labels)
images = np.stack(images)
print(f"Images loaded: {len(images)}   (could not read: {len(unreadable)})")
for name, message in unreadable[:5]:
    print("  unreadable:", name, "|", message)

# ----------------------------------------------------------------------
# Step 2: predict
# ----------------------------------------------------------------------
print("\nLoading model:", MODEL_PATH)
model = tf.keras.models.load_model(MODEL_PATH)

probabilities = model.predict(images, batch_size=32, verbose=0)
predicted = np.argmax(probabilities, axis=1)
confidence = np.max(probabilities, axis=1)

accuracy = float(np.mean(predicted == true_labels))

print("\nPLANTDOC RESULTS (real-world photos)")
print("---------------------------")
print(f"Accuracy on {len(images)} images: {accuracy * 100:.2f}%")

present = sorted(set(true_labels.tolist()))

print("\nCLASSIFICATION REPORT")
print("(precision here only counts mistakes from these 7 classes)")
print("---------------------------")
print(classification_report(
    true_labels,
    predicted,
    labels=present,
    target_names=[CLASSES[i] for i in present],
    zero_division=0
))

matrix = confusion_matrix(true_labels, predicted, labels=list(range(len(CLASSES))))

print("CONFUSION MATRIX (rows = true class, columns = predicted class)")
print("---------------------------")
print(f"{'':12s}" + "".join(f"{name:>13s}" for name in SHORT_NAMES))
for i in present:
    print(f"{SHORT_NAMES[i]:12s}" + "".join(f"{value:13d}" for value in matrix[i]))

# Safety check
is_sick = ~np.isin(true_labels, healthy_indexes)
called_healthy = np.isin(predicted, healthy_indexes)
sick_total = int(is_sick.sum())
sick_called_healthy = int((is_sick & called_healthy).sum())

print("\nSAFETY CHECK")
print("---------------------------")
print(
    f"Sick leaves predicted as healthy: {sick_called_healthy} of {sick_total} "
    f"({100.0 * sick_called_healthy / sick_total:.1f}%)"
)

# ----------------------------------------------------------------------
# Step 3: "I'm not sure" analysis
# If the model is not confident enough, the app could ask for a new photo.
# ----------------------------------------------------------------------
print("\nPredicting PlantVillage validation images for comparison ...")
village_labels = np.concatenate([labels.numpy() for _, labels in validation_dataset])
village_probabilities = model.predict(validation_dataset, verbose=0)
village_predicted = np.argmax(village_probabilities, axis=1)
village_confidence = np.max(village_probabilities, axis=1)


def threshold_row(threshold, true, pred, conf):
    keep = conf >= threshold
    answered = float(np.mean(keep))
    right = float(np.mean(pred[keep] == true[keep])) if keep.any() else float("nan")
    return answered, right


THRESHOLDS = [0.0, 0.5, 0.7, 0.8, 0.9, 0.95]
threshold_table = []

print("\nCONFIDENCE THRESHOLD TABLE")
print("(If confidence is below the threshold, the app would say 'not sure')")
print("---------------------------")
print(f"{'Threshold':>10s} | {'PlantDoc: answered':>19s} {'correct':>8s} | "
      f"{'PlantVillage: answered':>23s} {'correct':>8s}")
for threshold in THRESHOLDS:
    doc_answered, doc_right = threshold_row(threshold, true_labels, predicted, confidence)
    vil_answered, vil_right = threshold_row(
        threshold, village_labels, village_predicted, village_confidence
    )
    threshold_table.append({
        "threshold": threshold,
        "plantdoc_answered": doc_answered,
        "plantdoc_correct": doc_right,
        "plantvillage_answered": vil_answered,
        "plantvillage_correct": vil_right,
    })
    doc_text = f"{doc_right * 100:7.1f}%" if doc_answered > 0 else "    n/a "
    vil_text = f"{vil_right * 100:7.1f}%" if vil_answered > 0 else "    n/a "
    print(f"{threshold:10.2f} | {doc_answered * 100:18.1f}% {doc_text} | "
          f"{vil_answered * 100:22.1f}% {vil_text}")

# ----------------------------------------------------------------------
# Step 4: the most confident mistakes
# ----------------------------------------------------------------------
wrong = np.where(predicted != true_labels)[0]
wrong = wrong[np.argsort(-confidence[wrong])]

print("\nMOST CONFIDENT MISTAKES (top 10)")
print("---------------------------")
for index in wrong[:10]:
    print(
        f"{confidence[index] * 100:5.1f}%  true={SHORT_NAMES[true_labels[index]]:10s} "
        f"predicted={SHORT_NAMES[predicted[index]]:10s} {file_paths[index].parent.name} / "
        f"{file_paths[index].name[:50]}"
    )

# ----------------------------------------------------------------------
# Step 5: save everything
# ----------------------------------------------------------------------
RESULTS_FOLDER.mkdir(parents=True, exist_ok=True)
stem = MODEL_PATH.stem

report = classification_report(
    true_labels, predicted, labels=present,
    target_names=[CLASSES[i] for i in present], zero_division=0, output_dict=True
)

results = {
    "model_file": str(MODEL_PATH),
    "dataset": "PlantDoc (7 matching classes)",
    "images": int(len(images)),
    "accuracy": accuracy,
    "sick_predicted_as_healthy": sick_called_healthy,
    "sick_total": sick_total,
    "per_class": {
        CLASSES[i]: {
            "precision": report[CLASSES[i]]["precision"],
            "recall": report[CLASSES[i]]["recall"],
            "f1": report[CLASSES[i]]["f1-score"],
            "images": int(report[CLASSES[i]]["support"]),
        }
        for i in present
    },
    "class_order": CLASSES,
    "confusion_matrix": matrix.tolist(),
    "confidence_thresholds": threshold_table,
}
results_path = RESULTS_FOLDER / f"{stem}_plantdoc_results.json"
with open(results_path, "w", encoding="utf-8") as file:
    json.dump(results, file, indent=2)

predictions_path = RESULTS_FOLDER / f"{stem}_plantdoc_predictions.csv"
with open(predictions_path, "w", newline="", encoding="utf-8") as file:
    writer = csv.writer(file)
    writer.writerow(["file", "true_class", "predicted_class", "confidence", "correct"])
    for index in range(len(images)):
        writer.writerow([
            str(file_paths[index]),
            CLASSES[true_labels[index]],
            CLASSES[predicted[index]],
            f"{confidence[index]:.4f}",
            int(predicted[index] == true_labels[index]),
        ])

print("\nResults saved to:", results_path)
print("Every prediction saved to:", predictions_path)
print("\nReal-world evaluation completed!")