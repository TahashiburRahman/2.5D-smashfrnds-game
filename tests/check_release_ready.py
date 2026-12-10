#!/usr/bin/env python3
"""Explicit beta gate; deliberately not required for legacy development smoke tests."""
import json
import struct
from pathlib import Path

root = Path(__file__).resolve().parents[1]
anim = root / "assets/characters/animations"
meta = json.loads((anim / "animations.json").read_text(encoding="utf-8"))
issues = []
hd = 0
ids = set()
for item in meta["fighters"]:
    ids.add(item["id"])
    data = (anim / item["sheet"]).read_bytes()
    grid = item.get("grid", meta["grid"])
    width, height = struct.unpack_from(">II", data, 16)
    if width >= 1024 and height >= 1024 and data[25] == 6 and (width, height) == (grid["columns"] * grid["cell_width"], grid["rows"] * grid["cell_height"]):
        hd += 1
    else:
        issues.append(f'{item["id"]}: HD atlas not integrated ({width}x{height})')
if len(ids) != 10 or len(meta["fighters"]) != 10:
    issues.append("Expected 10 unique fighter atlases")
if 'config/version="1.5.0-beta"' not in (root / "project.godot").read_text(encoding="utf-8"):
    issues.append("Beta project version not set")
if 'SmashFrnds-v1.5.0-beta.exe' not in (root / "export_presets.cfg").read_text(encoding="utf-8"):
    issues.append("Beta export filename not set")
print(f"HD atlas gate: {hd}/10")
for issue in issues:
    print("BLOCKED:", issue)
if issues:
    raise SystemExit(1)
print("PASS structural beta gates; verify actual asset checks, Windows export and manual acceptance separately")
