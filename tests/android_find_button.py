#!/usr/bin/env python3
"""Print the center of one unique OCR menu button; never guess from coordinates."""
import csv
import re
import subprocess
import sys
from collections import defaultdict
from tempfile import TemporaryDirectory
from pathlib import Path

from PIL import Image


def words(text):
    return re.sub(r"[^A-Z0-9 ]+", "", text.upper()).split()


def locate(tsv, labels):
    rows = defaultdict(list)
    for row in csv.DictReader(tsv.splitlines(), delimiter="\t"):
        token = "".join(words(row["text"]))
        if token and float(row["conf"]) >= 30:
            rows[tuple(row[k] for k in ("block_num", "par_num", "line_num"))].append((token, row))
    # Compare joined tokens, to handle OCR's ambiguous split of “WI-FI”.
    labels = {"".join(words(label)) for label in labels}
    hits = []
    for line in rows.values():
        if "".join(word for word, _ in line) not in labels:
            continue
        left = min(int(r["left"]) for _, r in line)
        top = min(int(r["top"]) for _, r in line)
        right = max(int(r["left"]) + int(r["width"]) for _, r in line)
        bottom = max(int(r["top"]) + int(r["height"]) for _, r in line)
        hits.append(((left + right) // 2, (top + bottom) // 2))
    return hits[0] if len(hits) == 1 else None


# The gold prompts are occasionally invisible to whole-frame sparse OCR.
# These are bounded search regions, not tap coordinates; a recognized label
# is still required. Ratio bounds cover authored and centered wide layouts.
SEARCH_REGION = {
    "START": (0.35, 0.82, 0.65, 0.93),
    "READY": (0.10, 0.74, 0.49, 0.87),
}


def ocr(image, labels, modes):
    for mode in modes:
        tsv = subprocess.check_output(
            ["tesseract", str(image), "stdout", "--psm", mode, "tsv"],
            text=True, stderr=subprocess.DEVNULL)
        result = locate(tsv, labels)
        if result:
            return result
    return None


def find_button(image, labels):
    result = ocr(image, labels, ("11", "12", "6"))
    if result:
        return result
    if len(labels) != 1 or labels[0] not in SEARCH_REGION:
        return None
    with Image.open(image) as full, TemporaryDirectory() as temp:
        lr, tr, rr, br = SEARCH_REGION[labels[0]]
        left, top, right, bottom = (int(lr*full.width), int(tr*full.height),
                                    int(rr*full.width), int(br*full.height))
        crop = Path(temp) / "button.png"
        full.crop((left, top, right, bottom)).save(crop)
        result = ocr(crop, labels, ("7", "11"))
        if result:
            return result[0] + left, result[1] + top
    return None


if __name__ == "__main__":
    image, *labels = sys.argv[1:]
    result = find_button(image, labels)
    if result:
        print(*result)
    sys.exit(0 if result else 1)
