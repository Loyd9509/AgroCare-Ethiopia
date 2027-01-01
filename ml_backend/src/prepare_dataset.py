
import random
import shutil
from pathlib import Path

# Original dataset location
RAW_PATH = Path("ml_backend/data/raw/plantvillage dataset/color")

# Destination for prepared dataset
OUTPUT_PATH = Path("ml_backend/data/processed")

# Our nine disease classes
CLASSES = [
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___healthy",
    "Corn_(maize)___Common_rust_",
    "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
    "Corn_(maize)___healthy",
    "Potato___Early_blight",
    "Potato___Late_blight",
    "Potato___healthy",
]

# Reproducible random selection
random.seed(42)

# Split proportions
TRAIN_RATIO = 0.70
VAL_RATIO = 0.15

for class_name in CLASSES:

    source_folder = RAW_PATH / class_name

    images = [
        file for file in source_folder.iterdir()
        if file.suffix.lower() in [".jpg", ".jpeg", ".png"]
    ]

    random.shuffle(images)

    total = len(images)
    train_end = int(total * TRAIN_RATIO)
    val_end = train_end + int(total * VAL_RATIO)

    splits = {
        "train": images[:train_end],
        "validation": images[train_end:val_end],
        "test": images[val_end:],
    }

    for split_name, split_images in splits.items():

        destination = OUTPUT_PATH / split_name / class_name
        destination.mkdir(parents=True, exist_ok=True)

        for image in split_images:
            shutil.copy2(image, destination / image.name)

        print(f"{class_name} | {split_name}: {len(split_images)} images")

print("\nDataset preparation completed!")
