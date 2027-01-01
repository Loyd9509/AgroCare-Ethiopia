CLASSES = [
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Healthy",

    "Maize___Common_rust",
    "Maize___Gray_leaf_spot",
    "Maize___Healthy",

    "Potato___Early_blight",
    "Potato___Late_blight",
    "Potato___Healthy",
]

NUM_CLASSES = len(CLASSES)

if __name__ == "__main__":
    print("AgroCare Ethiopia - Disease Classes")
    print("-----------------------------------")

    for index, disease in enumerate(CLASSES, start=1):
        print(f"{index}. {disease}")

    print(f"\nTotal classes: {NUM_CLASSES}")