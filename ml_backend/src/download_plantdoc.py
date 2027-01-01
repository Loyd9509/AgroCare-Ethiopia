"""
download_plantdoc.py

Downloads ONLY the PlantDoc images that match the AgroCare classes.

Why not just use "git checkout"?
Some PlantDoc file names contain characters that Windows does not allow
(for example "?"), so Git refuses to check them out. This script reads the
list of files from the small Git clone you already have, downloads each
image directly from GitHub, and saves it with a safe file name.

It can be run again and again: files that are already downloaded are skipped.

Run it from the main project folder:
    python ml_backend\\src\\download_plantdoc.py
"""

import hashlib
import re
import subprocess
import sys
import time
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

from PIL import Image

# ----------------------------------------------------------------------
# Settings
# ----------------------------------------------------------------------
CLONE_PATH = Path("ml_backend/data/external/plantdoc")
OUTPUT_PATH = Path("ml_backend/data/external/plantdoc_selected")

REPO = "pratikkayal/PlantDoc-Dataset"

# PlantDoc folders that match our classes
WANTED_FOLDERS = [
    "Tomato Early blight leaf",
    "Tomato leaf late blight",
    "Tomato leaf",
    "Corn rust leaf",
    "Corn Gray leaf spot",
    "Potato leaf early blight",
    "Potato leaf late blight",
]
SPLITS = ["train", "test"]

IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png"}
WORKERS = 4          # downloads at the same time
RETRIES = 5          # tries per file before giving up
TIMEOUT_SECONDS = 60


# ----------------------------------------------------------------------
# Helper functions
# ----------------------------------------------------------------------
def fetch_bytes(url):
    """Download one URL and return its bytes."""
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(request, timeout=TIMEOUT_SECONDS) as response:
        return response.read()


def safe_name(split, original_path):
    """
    Make a file name that is valid on Windows and not too long.
    The short code from the original path keeps every name unique.
    """
    original_name = original_path.rsplit("/", 1)[-1]
    suffix = Path(original_name).suffix.lower()
    stem = original_name[: len(original_name) - len(suffix)] if suffix else original_name
    stem = re.sub(r'[<>:"/\\|?*\x00-\x1f%]', "_", stem)[:60].strip(" ._")
    code = hashlib.md5(original_path.encode("utf-8")).hexdigest()[:8]
    return f"{split}__{stem}_{code}{suffix}"


def list_wanted_files():
    """Ask the local Git clone for the list of files we want."""
    listing = subprocess.run(
        ["git", "-C", str(CLONE_PATH), "ls-tree", "-z", "-r", "--name-only", "HEAD"],
        capture_output=True,
        check=True,
    ).stdout.decode("utf-8")

    commit = subprocess.run(
        ["git", "-C", str(CLONE_PATH), "rev-parse", "HEAD"],
        capture_output=True,
        check=True,
    ).stdout.decode("utf-8").strip()

    prefixes = {
        f"{split}/{folder}/": (split, folder)
        for split in SPLITS
        for folder in WANTED_FOLDERS
    }

    wanted = []
    for path in listing.split("\0"):
        if not path:
            continue
        for prefix, (split, folder) in prefixes.items():
            if path.startswith(prefix):
                if Path(path).suffix.lower() in IMAGE_SUFFIXES:
                    wanted.append((split, folder, path))
                break
    return commit, wanted


def download_one(commit, split, folder, path):
    """Download and check one image. Returns (status, path, message)."""
    destination = OUTPUT_PATH / folder / safe_name(split, path)

    if destination.exists() and destination.stat().st_size > 0:
        return "skipped", path, ""

    destination.parent.mkdir(parents=True, exist_ok=True)
    url = (
        f"https://raw.githubusercontent.com/{REPO}/{commit}/"
        + urllib.parse.quote(path, safe="/")
    )

    last_error = ""
    for attempt in range(1, RETRIES + 1):
        try:
            data = fetch_bytes(url)
            temporary = destination.with_suffix(destination.suffix + ".part")
            temporary.write_bytes(data)

            # Make sure it really is an image (not an error page)
            with Image.open(temporary) as image:
                image.verify()

            temporary.replace(destination)
            return "downloaded", path, ""
        except Exception as error:  # noqa: BLE001 - we want to retry on anything
            last_error = f"{type(error).__name__}: {error}"
            time.sleep(2 * attempt)

    leftover = destination.with_suffix(destination.suffix + ".part")
    if leftover.exists():
        leftover.unlink()
    return "failed", path, last_error


def main():
    if not (CLONE_PATH / ".git").exists():
        sys.exit(f"Error: {CLONE_PATH} is not a Git clone. Run the clone step first.")

    commit, wanted = list_wanted_files()
    print(f"Images to get: {len(wanted)}")
    print(f"Saving to: {OUTPUT_PATH}")

    counts = {"downloaded": 0, "skipped": 0, "failed": 0}
    failures = []

    with ThreadPoolExecutor(max_workers=WORKERS) as pool:
        jobs = [
            pool.submit(download_one, commit, split, folder, path)
            for split, folder, path in wanted
        ]
        for number, job in enumerate(as_completed(jobs), start=1):
            status, path, message = job.result()
            counts[status] += 1
            if status == "failed":
                failures.append((path, message))
            if number % 25 == 0 or number == len(jobs):
                print(
                    f"  {number}/{len(jobs)} done  "
                    f"(new {counts['downloaded']}, already there {counts['skipped']}, "
                    f"failed {counts['failed']})"
                )

    print("\nImages per PlantDoc folder now on disk:")
    total = 0
    for folder in WANTED_FOLDERS:
        folder_path = OUTPUT_PATH / folder
        count = (
            len([f for f in folder_path.iterdir() if f.suffix.lower() in IMAGE_SUFFIXES])
            if folder_path.exists()
            else 0
        )
        total += count
        print(f"  {folder:30s} {count:4d}")
    print(f"  {'TOTAL':30s} {total:4d}")

    if failures:
        print(f"\n{len(failures)} file(s) failed. Run the script again to retry them.")
        for path, message in failures[:10]:
            print("  -", path, "|", message)
    else:
        print("\nAll files downloaded.")


if __name__ == "__main__":
    main()