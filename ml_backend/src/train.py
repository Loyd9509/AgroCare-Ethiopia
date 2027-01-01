import argparse
import json
import re
import time
from pathlib import Path

import matplotlib
matplotlib.use("Agg")  # draw plots straight into files, no pop-up window
import matplotlib.pyplot as plt
import numpy as np
import tensorflow as tf

from data_loader import (
    train_dataset,
    validation_dataset,
    CLASSES
)


# ----------------------------------------------------------------------
# Settings you can choose when you run the script
#
# Example:
#   python ml_backend\src\train.py --name baseline_seeded
#   python ml_backend\src\train.py --name no_weights --class-weights none
#   python ml_backend\src\train.py --name mobilenet_frozen --model mobilenetv2
# ----------------------------------------------------------------------
parser = argparse.ArgumentParser(description="Train the AgroCare CNN")

parser.add_argument(
    "--name",
    required=True,
    help="Name for this experiment. The model is saved as <name>.keras"
)
parser.add_argument(
    "--model",
    choices=["custom_cnn", "mobilenetv2"],
    default="custom_cnn",
    help="custom_cnn = your own small CNN (model.py), "
         "mobilenetv2 = transfer learning (model_mobilenet.py)"
)
parser.add_argument(
    "--class-weights",
    choices=["balanced", "sqrt", "none"],
    default="balanced",
    help="balanced = your current setting, sqrt = milder, none = no weights"
)
parser.add_argument(
    "--epochs",
    type=int,
    default=15,
    help="Maximum number of epochs (default 15, same as before)"
)

args = parser.parse_args()

if not re.fullmatch(r"[A-Za-z0-9_-]+", args.name):
    raise SystemExit("Error: --name may only use letters, numbers, _ and -")

# Choose which model to build
if args.model == "mobilenetv2":
    from model_mobilenet import build_model
else:
    from model import build_model


# ----------------------------------------------------------------------
# Paths
# ----------------------------------------------------------------------
TRAIN_PATH = Path("ml_backend/data/processed/train")
MODEL_PATH = Path(f"ml_backend/models/{args.name}.keras")
RESULTS_FOLDER = Path("ml_backend/results")

# Safety: never overwrite a model that already exists
if MODEL_PATH.exists():
    raise SystemExit(
        f"Error: {MODEL_PATH} already exists. "
        "Choose a different --name so nothing is overwritten."
    )

# ----------------------------------------------------------------------
# Fix the random seed so runs are as repeatable as possible
# ----------------------------------------------------------------------
SEED = 42
tf.keras.utils.set_random_seed(SEED)

# ----------------------------------------------------------------------
# Class weights
# ----------------------------------------------------------------------
class_counts = {}

for class_index, class_name in enumerate(CLASSES):
    folder = TRAIN_PATH / class_name

    image_count = len([
        file for file in folder.iterdir()
        if file.is_file()
    ])

    class_counts[class_index] = image_count

total_images = sum(class_counts.values())
number_of_classes = len(class_counts)

balanced_weights = {
    index: total_images / (number_of_classes * count)
    for index, count in class_counts.items()
}

if args.class_weights == "balanced":
    class_weights = balanced_weights
elif args.class_weights == "sqrt":
    class_weights = {
        index: weight ** 0.5 for index, weight in balanced_weights.items()
    }
else:
    class_weights = None  # no class weights at all

print(f"Model type: {args.model}")
print(f"Class weights mode: {args.class_weights}")
if class_weights is not None:
    for index, weight in class_weights.items():
        print(f"  {CLASSES[index]}: {weight:.2f}")

# ----------------------------------------------------------------------
# Create model
# ----------------------------------------------------------------------
model = build_model()

MODEL_PATH.parent.mkdir(parents=True, exist_ok=True)
RESULTS_FOLDER.mkdir(parents=True, exist_ok=True)

# Training callbacks
early_stopping = tf.keras.callbacks.EarlyStopping(
    monitor="val_loss",
    patience=4,
    restore_best_weights=True
)

reduce_lr = tf.keras.callbacks.ReduceLROnPlateau(
    monitor="val_loss",
    factor=0.5,
    patience=2,
    min_lr=0.00001
)

checkpoint = tf.keras.callbacks.ModelCheckpoint(
    filepath=str(MODEL_PATH),
    monitor="val_loss",
    save_best_only=True
)

# ----------------------------------------------------------------------
# Train model
# ----------------------------------------------------------------------
print(f"\nStarting AgroCare model training: {args.name}")

start_time = time.time()

history = model.fit(
    train_dataset,
    validation_data=validation_dataset,
    epochs=args.epochs,
    class_weight=class_weights,
    callbacks=[
        early_stopping,
        reduce_lr,
        checkpoint
    ]
)

training_minutes = (time.time() - start_time) / 60

print("\nTraining completed!")

# ----------------------------------------------------------------------
# Save the training history (numbers for every epoch)
# ----------------------------------------------------------------------
history_data = {
    key: [float(value) for value in values]
    for key, values in history.history.items()
}

epochs_run = len(history_data["loss"])
best_epoch = int(np.argmin(history_data["val_loss"])) + 1

summary = {
    "name": args.name,
    "model_type": args.model,
    "model_file": str(MODEL_PATH),
    "seed": SEED,
    "class_weights_mode": args.class_weights,
    "class_weights": (
        None if class_weights is None
        else {CLASSES[i]: float(w) for i, w in class_weights.items()}
    ),
    "max_epochs": args.epochs,
    "epochs_run": epochs_run,
    "best_epoch": best_epoch,
    "best_val_loss": history_data["val_loss"][best_epoch - 1],
    "val_accuracy_at_best_epoch": history_data["val_accuracy"][best_epoch - 1],
    "train_accuracy_at_best_epoch": history_data["accuracy"][best_epoch - 1],
    "training_minutes": round(training_minutes, 1),
    "history": history_data,
}

history_path = RESULTS_FOLDER / f"{args.name}_training.json"
with open(history_path, "w", encoding="utf-8") as file:
    json.dump(summary, file, indent=2)

# ----------------------------------------------------------------------
# Save a picture of the training curves
# ----------------------------------------------------------------------
epoch_numbers = range(1, epochs_run + 1)

figure, (loss_axis, accuracy_axis) = plt.subplots(1, 2, figsize=(11, 4))

loss_axis.plot(epoch_numbers, history_data["loss"], label="training")
loss_axis.plot(epoch_numbers, history_data["val_loss"], label="validation")
loss_axis.axvline(best_epoch, linestyle="--", color="gray", label="best epoch")
loss_axis.set_title("Loss (lower is better)")
loss_axis.set_xlabel("Epoch")
loss_axis.legend()

accuracy_axis.plot(epoch_numbers, history_data["accuracy"], label="training")
accuracy_axis.plot(epoch_numbers, history_data["val_accuracy"], label="validation")
accuracy_axis.axvline(best_epoch, linestyle="--", color="gray", label="best epoch")
accuracy_axis.set_title("Accuracy (higher is better)")
accuracy_axis.set_xlabel("Epoch")
accuracy_axis.legend()

figure.suptitle(f"Training curves: {args.name}")
figure.tight_layout()

curves_path = RESULTS_FOLDER / f"{args.name}_curves.png"
figure.savefig(curves_path, dpi=120)
plt.close(figure)

# ----------------------------------------------------------------------
# Final message
# ----------------------------------------------------------------------
print(f"\nEpochs run: {epochs_run} of {args.epochs} maximum")
if epochs_run < args.epochs:
    print("Training stopped early (validation loss stopped improving).")
else:
    print("Training used ALL epochs (it may still have been improving).")
print(f"Best epoch: {best_epoch}")
print(f"Training time: {training_minutes:.1f} minutes")
print("Best model saved at:", MODEL_PATH)
print("Training numbers saved at:", history_path)
print("Training curves saved at:", curves_path)
print("\nNext, check it on the validation images with:")
print(f"  python ml_backend\\src\\evaluate.py {MODEL_PATH} --split validation")