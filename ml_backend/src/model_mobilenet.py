import tensorflow as tf
from tensorflow.keras import layers, models

# Model settings
IMAGE_SIZE = 224
NUM_CLASSES = 9


def build_model(augment=True, learning_rate=0.001):
    """
    MobileNetV2 transfer-learning model.

    The pre-trained MobileNetV2 body is frozen (it is not changed).
    Only the small classifier on top is trained.
    """

    # Pre-trained MobileNetV2 (learned from millions of ImageNet photos)
    base_model = tf.keras.applications.MobileNetV2(
        input_shape=(IMAGE_SIZE, IMAGE_SIZE, 3),
        include_top=False,
        weights="imagenet"
    )
    base_model.trainable = False

    # Input image: raw pixel values from 0 to 255
    inputs = layers.Input(shape=(IMAGE_SIZE, IMAGE_SIZE, 3))
    x = inputs

    # Data augmentation (only active during training, not when predicting)
    if augment:
        x = layers.RandomFlip("horizontal_and_vertical")(x)
        x = layers.RandomRotation(0.1)(x)
        x = layers.RandomZoom(0.1)(x)
        x = layers.RandomBrightness(0.1)(x)
        x = layers.RandomContrast(0.1)(x)

    # MobileNetV2 expects values from -1 to 1 instead of 0 to 255
    x = layers.Rescaling(1.0 / 127.5, offset=-1)(x)

    # Pre-trained body
    x = base_model(x, training=False)

    # New classifier for our nine classes
    x = layers.GlobalAveragePooling2D()(x)
    x = layers.Dropout(0.3)(x)
    outputs = layers.Dense(NUM_CLASSES, activation="softmax")(x)

    model = models.Model(inputs, outputs)

    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=learning_rate),
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"]
    )

    return model


if __name__ == "__main__":

    model = build_model()

    print("AgroCare Ethiopia MobileNetV2 Model")
    print("-----------------------------------")

    model.summary()