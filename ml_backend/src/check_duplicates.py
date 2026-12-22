"""
check_duplicates.py

Looks for identical or very similar images that appear in more than one
split (train / validation / test). If the same leaf is in both train and
test, the test score looks better than it really is ("data leakage").

This script is READ-ONLY. It does not move, change or delete any image.
It only prints a summary and writes a report file.

Run it from the main project folder:
    python ml_backend\\src\\check_duplicates.py
"""

import csv
import hashlib
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image

# ----------------------------------------------------------------------
# Settings
# ----------------------------------------------------------------------
DATA_PATH = Path("ml_backend/data/processed")
REPORT_PATH = Path("ml_backend/models/duplicate_report.csv")

IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png"}

# Each image becomes a 16 x 16 = 256-bit "fingerprint".
HASH_SIZE = 16

# Two images whose fingerprints differ in this many bits (or fewer)
# are listed in the report as "very similar".
NEAR_LIMIT = 20

RESAMPLE = getattr(Image, "Resampling", Image).LANCZOS

# Lookup table: how many 1-bits are in each number from 0 to 255.
POPCOUNT = np.array([bin(i).count("1") for i in range(256)], dtype=np.uint8)


# ----------------------------------------------------------------------
# Helper functions
# ----------------------------------------------------------------------
def list_images(split):
    """Return a list of (class_name, file_path) for one split."""
    items = []
    split_folder = DATA_PATH / split
    for class_folder in sorted(split_folder.iterdir()):
        if not class_folder.is_dir():
            continue
        for file in sorted(class_folder.iterdir()):
            if file.suffix.lower() in IMAGE_SUFFIXES:
                items.append((class_folder.name, file))
    return items


def file_md5(path):
    """Fingerprint of the exact file bytes (finds byte-identical copies)."""
    return hashlib.md5(path.read_bytes()).hexdigest()


def difference_hash(gray_image):
    """
    Make a 256-bit fingerprint of a grayscale PIL image.
    It records, for each pixel of a tiny 17 x 16 version of the image,
    whether it is brighter than its left neighbour.
    """
    small = gray_image.resize((HASH_SIZE + 1, HASH_SIZE), RESAMPLE)
    pixels = np.asarray(small, dtype=np.int16)
    bits = pixels[:, 1:] > pixels[:, :-1]
    return np.packbits(bits.flatten())  # 32 bytes


def fingerprints(path, all_orientations):
    """
    Return fingerprints for one image.
    If all_orientations is True, return 8 fingerprints: the image rotated
    by 0/90/180/270 degrees, with and without a mirror flip. This lets us
    catch copies of the same leaf that were rotated or flipped.
    """
    with Image.open(path) as img:
        gray = img.convert("L").resize((64, 64), RESAMPLE)

    base = np.asarray(gray)

    if not all_orientations:
        return difference_hash(Image.fromarray(base))[None, :]  # shape (1, 32)

    versions = []
    for flipped in (False, True):
        start = np.fliplr(base) if flipped else base
        for turns in range(4):
            versions.append(np.ascontiguousarray(np.rot90(start, turns)))

    return np.stack([difference_hash(Image.fromarray(v)) for v in versions])


def nearest_reference(query_variants, reference_hashes):
    """
    Compare one image (8 orientations) with every reference image.
    Returns (smallest bit difference, index of the closest reference image).
    """
    xor = np.bitwise_xor(query_variants[:, None, :], reference_hashes[None, :, :])
    distance = POPCOUNT[xor].sum(axis=2, dtype=np.int32)  # shape (8, N)
    best_per_reference = distance.min(axis=0)  # shape (N,)
    best_index = int(best_per_reference.argmin())
    return int(best_per_reference[best_index]), best_index


def bucket_name(distance):
    if distance == 0:
        return "0 (same picture)"
    if distance <= 10:
        return "1-10"
    if distance <= NEAR_LIMIT:
        return f"11-{NEAR_LIMIT}"
    if distance <= 40:
        return f"{NEAR_LIMIT + 1}-40"
    return "over 40 (different)"


BUCKET_ORDER = [
    "0 (same picture)",
    "1-10",
    f"11-{NEAR_LIMIT}",
    f"{NEAR_LIMIT + 1}-40",
    "over 40 (different)",
]


# ----------------------------------------------------------------------
# Step 1: read all images and compute fingerprints
# ----------------------------------------------------------------------
splits = ["train", "validation", "test"]
images = {}      # split -> list of (class_name, path)
md5s = {}        # split -> list of md5 strings
orig_hash = {}   # split -> array (N, 32)
variant_hash = {}  # split -> array (N, 8, 32)  (only validation and test)

for split in splits:
    images[split] = list_images(split)
    print(f"Reading {split}: {len(images[split])} images ...")

    md5s[split] = []
    originals = []
    variants = []
    for class_name, path in images[split]:
        md5s[split].append(file_md5(path))
        if split == "train":
            originals.append(fingerprints(path, all_orientations=False)[0])
        else:
            eight = fingerprints(path, all_orientations=True)
            variants.append(eight)
            originals.append(eight[0])  # orientation 0 = the image as it is
    orig_hash[split] = np.array(originals)
    if split != "train":
        variant_hash[split] = np.array(variants)

# ----------------------------------------------------------------------
# Step 2: byte-identical files that appear in more than one split
# ----------------------------------------------------------------------
print("\n=== Exact copies (same file content) ===")
where = {}
for split in splits:
    for (class_name, path), digest in zip(images[split], md5s[split]):
        where.setdefault(digest, []).append((split, class_name, path))

across_splits = 0
label_conflicts = 0
for digest, places in where.items():
    split_names = {p[0] for p in places}
    class_names = {p[1] for p in places}
    if len(split_names) > 1:
        across_splits += 1
    if len(class_names) > 1:
        label_conflicts += 1

print(f"Files that appear in more than one split: {across_splits}")
print(f"Files that appear under more than one class name: {label_conflicts}")

# ----------------------------------------------------------------------
# Step 3: very similar images (including rotated / flipped copies)
# ----------------------------------------------------------------------
comparisons = [
    ("validation", "train"),
    ("test", "train"),
    ("test", "validation"),
]

report_rows = []

for query_split, reference_split in comparisons:
    print(f"\n=== {query_split} images compared with {reference_split} images ===")

    total = len(images[query_split])
    buckets = Counter()
    near_by_class = Counter()
    count_by_class = Counter()
    label_mismatch = 0

    for i, (class_name, path) in enumerate(images[query_split]):
        distance, j = nearest_reference(
            variant_hash[query_split][i], orig_hash[reference_split]
        )
        buckets[bucket_name(distance)] += 1
        count_by_class[class_name] += 1

        if distance <= NEAR_LIMIT:
            ref_class, ref_path = images[reference_split][j]
            near_by_class[class_name] += 1
            if ref_class != class_name:
                label_mismatch += 1
            report_rows.append(
                [
                    query_split,
                    reference_split,
                    class_name,
                    str(path),
                    ref_class,
                    str(ref_path),
                    distance,
                ]
            )

    print("How close is the closest match? (difference in bits out of 256)")
    for name in BUCKET_ORDER:
        print(f"  {name:22s}: {buckets[name]:5d} images")

    near_total = sum(near_by_class.values())
    print(
        f"Very similar (difference <= {NEAR_LIMIT}): {near_total} of {total} "
        f"({100.0 * near_total / max(total, 1):.1f}%)"
    )
    print(f"  ...of those, matched with a DIFFERENT class name: {label_mismatch}")

    print("Per class (very similar / total):")
    for class_name in sorted(count_by_class):
        print(
            f"  {class_name:55s} {near_by_class[class_name]:4d} / "
            f"{count_by_class[class_name]:4d}"
        )

# ----------------------------------------------------------------------
# Step 4: save the report
# ----------------------------------------------------------------------
REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
report_rows.sort(key=lambda row: row[-1])

with open(REPORT_PATH, "w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow(
        [
            "image_split",
            "matched_split",
            "image_class",
            "image_file",
            "matched_class",
            "matched_file",
            "bit_difference",
        ]
    )
    writer.writerows(report_rows)

print(f"\nReport saved to: {REPORT_PATH}")
print("Rows are sorted with the closest matches first.")