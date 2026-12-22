import argparse
import json
from pathlib import Path

import numpy as np
import tensorflow as tf

from sklearn.metrics import classification_report, confusion_matrix

from data_loader import test_dataset, validation_dataset, CLASSES


# ----------------------------------------------------------------------
# Settings you can choose when you run the script
#
# Test your current best model on the TEST images (normal use):
#     python ml_backend\src\evaluate.py
# Test a different model file:
#     python ml_backend\src\evaluate.py ml_backend\models\other_model.keras
# Test on the VALIDATION images instead (use this to compare experiments):
#     python ml_backend\src\evaluate.py ml_backend\models\other_model.keras --split validation
# ----------------------------------------------------------------------
DEFAULT_MODEL_PATH = "ml_backend/models/agrocare_cnn.keras"

parser = argparse.ArgumentParser(description="Evaluate an AgroCare model")
parser.add_argument(
    "model_path",
    nargs="?",
    default=DEFAULT_MODEL_PATH,
    help="Path to the .keras model file"
)
parser.add_argument(
    "--split",
    choices=["test", "validation"],
    default="test",
    help="Which images to use (default: test)"
)
args = parser.parse_args()

MODEL_PATH = args.model_path
SPLIT = args.split
dataset = test_dataset if SPLIT == "test" else validation_dataset

# Folder where the results file will be saved
RESULTS_FOLDER = Path("ml_backend/results")


print("\nLoading AgroCare trained model...")
print("Model file:", MODEL_PATH)
print("Images used:", SPLIT)

model = tf.keras.models.load_model(MODEL_PATH)

print("Model loaded successfully!")


# Evaluate the model on the chosen images
print(f"\nEvaluating model on {SPLIT} dataset...")

loss, accuracy = model.evaluate(dataset)

print(f"\n{SPLIT.upper()} RESULTS")
print("---------------------------")
print(f"Accuracy: {accuracy * 100:.2f}%")
print(f"Loss: {loss:.4f}")


# Get actual labels and model predictions
# (this data is not shuffled, so the order always matches)
actual_labels = np.concatenate([
    labels.numpy() for images, labels in dataset
])

predictions = model.predict(dataset)

predicted_labels = np.argmax(predictions, axis=1)


# Generate classification report
print("\nCLASSIFICATION REPORT")
print("---------------------------")

print(classification_report(
    actual_labels,
    predicted_labels,
    labels=list(range(len(CLASSES))),
    target_names=CLASSES,
    zero_division=0
))


# Generate confusion matrix
print("\nCONFUSION MATRIX")
print("---------------------------")

matrix = confusion_matrix(
    actual_labels,
    predicted_labels,
    labels=list(range(len(CLASSES)))
)

print(matrix)


# Safety check: sick leaves that the model called "healthy".
# This is the most dangerous kind of mistake for a farmer.
healthy_indexes = [
    index for index, name in enumerate(CLASSES)
    if name.endswith("healthy")
]

is_sick = ~np.isin(actual_labels, healthy_indexes)
called_healthy = np.isin(predicted_labels, healthy_indexes)

sick_total = int(is_sick.sum())
sick_called_healthy = int((is_sick & called_healthy).sum())

print("\nSAFETY CHECK")
print("---------------------------")
print(
    f"Sick leaves predicted as healthy: {sick_called_healthy} "
    f"of {sick_total} ({100.0 * sick_called_healthy / sick_total:.1f}%)"
)


# Save all results to a file, so we can compare experiments later
report = classification_report(
    actual_labels,
    predicted_labels,
    labels=list(range(len(CLASSES))),
    target_names=CLASSES,
    zero_division=0,
    output_dict=True
)

results = {
    "model_file": str(MODEL_PATH),
    "split": SPLIT,
    "images": int(len(actual_labels)),
    "accuracy": float(accuracy),
    "loss": float(loss),
    "macro_precision": report["macro avg"]["precision"],
    "macro_recall": report["macro avg"]["recall"],
    "macro_f1": report["macro avg"]["f1-score"],
    "sick_predicted_as_healthy": sick_called_healthy,
    "sick_total": sick_total,
    "per_class": {
        name: {
            "precision": report[name]["precision"],
            "recall": report[name]["recall"],
            "f1": report[name]["f1-score"],
            "images": int(report[name]["support"]),
        }
        for name in CLASSES
    },
    "class_order": CLASSES,
    "confusion_matrix": matrix.tolist(),
}

RESULTS_FOLDER.mkdir(parents=True, exist_ok=True)
results_path = RESULTS_FOLDER / f"{Path(MODEL_PATH).stem}_{SPLIT}_results.json"

with open(results_path, "w", encoding="utf-8") as file:
    json.dump(results, file, indent=2)

print(f"\nMacro F1-score (average over the 9 classes): {results['macro_f1']:.4f}")
print("Results saved to:", results_path)

print("\nAgroCare model evaluation completed!")