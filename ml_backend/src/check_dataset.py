from pathlib import Path
from PIL import Image

DATASET_PATH = Path(
    "ml_backend/data/raw/plantvillage dataset/color"
)

FOLDERS = [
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

VALID_EXTENSIONS = {".jpg", ".jpeg", ".png"}

for folder in FOLDERS:
    folder_path = DATASET_PATH / folder

    valid = 0
    corrupted = 0

    for file in folder_path.iterdir():
        if file.suffix.lower() not in VALID_EXTENSIONS:
            continue

        try:
            with Image.open(file) as image:
                image.verify()
            valid += 1
        except Exception:
            corrupted += 1

    print(f"\n{folder}")
    print(f"Valid images: {valid}")
    print(f"Corrupted images: {corrupted}")

print("\nDataset inspection completed!")