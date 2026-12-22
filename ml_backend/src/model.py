
import tensorflow as tf
from tensorflow.keras import layers, models

# Model settings
IMAGE_SIZE = 224
NUM_CLASSES = 9

# Build CNN model
def build_model():

    model = models.Sequential([

        # Input image
        layers.Input(shape=(IMAGE_SIZE, IMAGE_SIZE, 3)),

        # Normalize pixel values from 0-255 to 0-1
        layers.Rescaling(1.0 / 255),

        # First convolution block
        layers.Conv2D(16, (3, 3), activation="relu", padding="same"),
        layers.MaxPooling2D((2, 2)),

        # Second convolution block
        layers.Conv2D(32, (3, 3), activation="relu", padding="same"),
        layers.MaxPooling2D((2, 2)),

        # Third convolution block
        layers.Conv2D(64, (3, 3), activation="relu", padding="same"),
        layers.MaxPooling2D((2, 2)),

        # Convert feature maps into a vector
        layers.GlobalAveragePooling2D(),

        # Classification layer
        layers.Dense(64, activation="relu"),
        layers.Dropout(0.3),

        # Nine disease classes
        layers.Dense(NUM_CLASSES, activation="softmax")
    ])

    # Configure model training
    model.compile(
        optimizer="adam",
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"]
    )

    return model


if __name__ == "__main__":

    model = build_model()

    print("AgroCare Ethiopia CNN Model")
    print("---------------------------")

    model.summary()
