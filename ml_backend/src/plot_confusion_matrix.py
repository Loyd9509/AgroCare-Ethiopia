
import matplotlib.pyplot as plt
import seaborn as sns
import numpy as np
import tensorflow as tf

from sklearn.metrics import confusion_matrix
from data_loader import test_dataset, CLASSES


# Load the trained model
MODEL_PATH = "ml_backend/models/agrocare_cnn.keras"

print("Loading AgroCare model...")
model = tf.keras.models.load_model(MODEL_PATH)


# Get actual labels
actual_labels = np.concatenate([
    labels.numpy() for images, labels in test_dataset
])


# Predict test images
print("Predicting test images...")
predictions = model.predict(test_dataset)

predicted_labels = np.argmax(predictions, axis=1)


# Create confusion matrix
matrix = confusion_matrix(
    actual_labels,
    predicted_labels,
    labels=list(range(len(CLASSES)))
)


# Plot confusion matrix
plt.figure(figsize=(15, 12))

sns.heatmap(
    matrix,
    annot=True,
    fmt="d",
    cmap="Blues",
    xticklabels=CLASSES,
    yticklabels=CLASSES
)

plt.title("AgroCare Ethiopia - Confusion Matrix")
plt.xlabel("Predicted Disease")
plt.ylabel("Actual Disease")

plt.xticks(rotation=90)
plt.yticks(rotation=0)

plt.tight_layout()


# Save image
OUTPUT_PATH = "ml_backend/models/confusion_matrix.png"

plt.savefig(OUTPUT_PATH, dpi=300)

print("\nConfusion matrix saved at:", OUTPUT_PATH)

plt.show()
