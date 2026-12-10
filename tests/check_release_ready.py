#!/usr/bin/env python3
"""Final v1.5.0 structural gate. Pair with asset checker and actual rendered/runtime validation."""
import hashlib
import json
import struct
from pathlib import Path

root = Path(__file__).resolve().parents[1]
anim = root / "assets/characters/animations"
meta = json.loads((anim / "animations.json").read_text(encoding="utf-8"))
manifest_path = anim / "beta_manifest.json"
manifest = json.loads(manifest_path.read_text(encoding="utf-8")) if manifest_path.exists() else {}
expected = set("aegis blaze dune frost meilin nyx shade thorn titan volt".split())
issues = []
hd = 0
ids = set()
for item in meta["fighters"]:
    id = item["id"]
    ids.add(id)
    data = (anim / item["sheet"]).read_bytes()
    grid = item.get("grid", meta["grid"])
    width, height = struct.unpack_from(">II", data, 16)
    if (width,height) == (1024,1024) and data[25] == 6 and (grid["columns"],grid["rows"],grid["cell_width"],grid["cell_height"]) == (4,4,256,256):
        hd += 1
    else:
        issues.append(f"{id}: HD atlas not integrated ({width}x{height})")
    if item.get("anchor_px") != [128,224] or item.get("display_cell_height") != (150.0 if id=="titan" else 172.8):
        issues.append(f"{id}: incorrect approved visual anchor/height")
    if manifest.get(id,{}).get("sha256") != hashlib.sha256(data).hexdigest():
        issues.append(f"{id}: approved atlas manifest/hash missing or mismatched")
if ids != expected or len(meta["fighters"]) != 10 or set(manifest) != expected:
    issues.append("Expected ten unique fighters and ten manifest entries")
if 'config/version="1.5.0"' not in (root / "project.godot").read_text(encoding="utf-8"):
    issues.append("Final 1.5.0 project version not set")
if 'SmashFrnds-v1.5.0.exe' not in (root / "export_presets.cfg").read_text(encoding="utf-8"):
    issues.append("Final export filename not set")
loading = root / "assets/ui/loading_roster.webp"
if not loading.is_file():
    issues.append("Final loading roster image missing")
else:
    data = loading.read_bytes()
    if len(data) > 300000 or data[:4] != b"RIFF" or data[8:12] != b"WEBP" or hashlib.sha256(data).hexdigest() != "0546017e1f23bbb0cece9875918792d0ef2c9b6164af508da1a6c495224d1933":
        issues.append("Loading roster asset invalid or hash mismatched")
# Only runtime image assets are allowed in assets/. Documentation captures are excluded from export.
allowed = {root/"assets/characters"/c["sprite"] for c in json.loads((root/"assets/characters/roster.json").read_text(encoding="utf-8"))["characters"]}
allowed |= {anim/c["sheet"] for c in meta["fighters"]}
allowed |= {root/"assets/maps"/n for n in ["sunset_neon_rooftop_arena.png","forest_ruins_arena.png","golden_bazaar_sunset_arena.png"]}
allowed.add(loading)
for file in (root/"assets").rglob("*"):
    if file.is_file() and file.suffix.lower() in {".png",".jpg",".jpeg",".webp",".svg",".bmp",".tga",".gif",".zip",".exe",".psd",".kra",".blend"} and file not in allowed:
        issues.append(f"Unexpected unused runtime asset: {file.relative_to(root)}")
print(f"HD atlas gate: {hd}/10")
for issue in issues:
    print("BLOCKED:", issue)
if issues:
    raise SystemExit(1)
print("PASS structural v1.5.0 gates; verify rendered and Windows export tests separately")
