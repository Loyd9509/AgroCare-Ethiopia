import json
from pathlib import Path

import numpy as np
import tensorflow as tf

from data_loader import validation_dataset, CLASSES

TFLITE_FOLDER = Path("ml_backend/models/tflite")
KERAS_PATH = "ml_backend/models/mobilenet_frozen.keras"
RESULTS_PATH = Path("ml_backend/results/tflite_validation_check.json")

# 1. The label order must match the training order
labels = (TFLITE_FOLDER / "labels.txt").read_text(encoding="utf-8").splitlines()
print("labels.txt matches training order:", labels == CLASSES)

# 2. Load all validation images and their true answers
images = np.concatenate([x.numpy() for x, y in validation_dataset]).astype(np.float32)
truth = np.concatenate([y.numpy() for x, y in validation_dataset])

# 3. Answers from the original Keras model
model = tf.keras.models.load_model(KERAS_PATH)
keras_answers = np.argmax(model.predict(images, batch_size=16, verbose=0), axis=1)
results = {"keras_accuracy": float(np.mean(keras_answers == truth))}
print(f"Keras accuracy: {results['keras_accuracy'] * 100:.2f}%")

# 4. Answers from each TFLite file, one image at a time (like on a phone)
for path in sorted(TFLITE_FOLDER.glob("*.tflite")):
    interpreter = tf.lite.Interpreter(model_path=str(path))
    interpreter.allocate_tensors()
    input_index = interpreter.get_input_details()[0]["index"]
    output_index = interpreter.get_output_details()[0]["index"]

    answers = []
    for image in images:
        interpreter.set_tensor(input_index, image[np.newaxis, ...])
        interpreter.invoke()
        answers.append(np.argmax(interpreter.get_tensor(output_index)[0]))
    answers = np.array(answers)

    accuracy = float(np.mean(answers == truth))
    same = float(np.mean(answers == keras_answers))
    size_mb = path.stat().st_size / 1_000_000
    results[path.name] = {"accuracy": accuracy, "same_as_keras": same, "size_mb": size_mb}
    print(f"{path.name}: accuracy {accuracy * 100:.2f}%, "
          f"same as Keras {same * 100:.2f}%, size {size_mb:.2f} MB")

# 5. Save a record for the report and defense
RESULTS_PATH.write_text(json.dumps(results, indent=2), encoding="utf-8")
print("Saved:", RESULTS_PATH)