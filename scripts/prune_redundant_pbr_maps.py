#!/usr/bin/env python3
"""CI-only PBR import diet: remove redundant DirectX normal maps when GL maps exist.

The runtime material library explicitly loads NormalGL. This script edits only the
ephemeral GitHub Actions checkout and its manifest; it does not change repository
assets, licenses, visual-review flags, or game-ready approvals.
"""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
manifest_path = root / "production_assets/asset-manifest.json"
manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
removed = []
kept = 0

for asset in manifest.get("assets", []):
    if asset.get("category") != "pbr_materials":
        continue
    files = asset.get("files", [])
    names = {Path(item.get("file", "")).name.lower() for item in files}
    has_gl = any(name.endswith("_normalgl.jpg") for name in names)
    has_dx = any(name.endswith("_normaldx.jpg") for name in names)
    if has_dx and not has_gl:
        raise SystemExit(f"Refusing to prune {asset.get('name')}: no NormalGL replacement exists")
    if not has_dx:
        continue
    kept_files = []
    for item in files:
        rel = item.get("file", "")
        if Path(rel).name.lower().endswith("_normaldx.jpg"):
            path = root / rel
            if path.is_file():
                path.unlink()
            removed.append(rel)
        else:
            kept_files.append(item)
    asset["files"] = kept_files
    kept += 1

manifest["ci_import_note"] = (
    "CI-only checkout optimization: redundant NormalDX maps removed where NormalGL "
    "maps exist; source repository and runtime assets remain unchanged."
)
manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
print(f"PBR CI prune complete: removed {len(removed)} redundant NormalDX maps across {kept} materials.")
print("No visual_reviewed or game_ready flags were modified.")
