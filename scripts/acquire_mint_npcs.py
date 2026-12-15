#!/usr/bin/env python3
"""Acquire five distinct static, realistic CC0 human GLBs for the NPC candidate pool.

These Mint originals are static meshes (not rigged). They are registered as NPC
candidates only; visual_reviewed/game_ready remain false until inspected and rigged
or explicitly assigned a suitable static background role.
"""
from __future__ import annotations
import hashlib, json, sys, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/production/characters/mint_npcs"
MANIFEST = ROOT / "production_assets/asset-manifest.json"
CC0 = "https://creativecommons.org/publicdomain/zero/1.0/"
MODELS = [
    {
        "id": "mint-realistic-young-arab-man",
        "name": "Realistic Young Arab Man",
        "slug": "realistic-young-arab-man",
        "artifact_sha256": "15ed30fd1f5b331d3edab6b7d98c6567e0e99c2092cdd0ad16e0e539c7e86d0e",
        "triangles": 18772,
    },
    {
        "id": "mint-realistic-male-character",
        "name": "Realistic Male Character",
        "slug": "realistic-male-character",
        "artifact_sha256": "016b1561bf5632db28d07b2cb896bb3f1db6599916836ea73409f3f22215bc4b",
        "triangles": 19464,
    },
    {
        "id": "mint-realistic-young-asian-man",
        "name": "Realistic Young Asian Man",
        "slug": "realistic-young-asian-man",
        "artifact_sha256": "2b6514faa3208b8467ac367890c1b15d9246a5399dcf2d9813ba639a95f6b8f9",
        "triangles": 18950,
    },
    {
        "id": "mint-realistic-young-asian-woman",
        "name": "Realistic Young Asian Woman",
        "slug": "realistic-young-asian-woman",
        "artifact_sha256": "caddca7beec8fa18abbbeebfd8bd3b33b3da04711592e4f570311871566cfec1",
        "triangles": 19804,
    },
    {
        "id": "mint-realistic-young-black-man",
        "name": "Realistic Young Black Man",
        "slug": "realistic-young-black-man",
        "artifact_sha256": "0b6b76619b7d387795458c8d842a054d549526ba7d8f7626550691be3c62f440",
        "triangles": 19278,
    },
]

def download(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": "LegacyCityAssetAcquirer/1.0"})
    with urllib.request.urlopen(request, timeout=180) as response:
        return response.read()

def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    records = []
    for model in MODELS:
        expected = model["artifact_sha256"]
        data = download("https://cdn.mint.gg/owned-artifacts/" + expected)
        digest = hashlib.sha256(data).hexdigest()
        if digest != expected:
            raise RuntimeError(f"SHA-256 mismatch for {model['name']}: got {digest}")
        if len(data) < 100_000 or data[:4] != b"glTF":
            raise RuntimeError(f"{model['name']} is not a valid binary glTF file")
        filename = model["slug"] + ".glb"
        path = OUT / filename
        path.write_bytes(data)
        page = "https://mint.gg/free-3d-models/" + model["slug"]
        records.append({
            "id": model["id"],
            "name": model["name"],
            "category": "npc_characters",
            "source_category": "realistic_humans",
            "path": "res://" + path.relative_to(ROOT).as_posix(),
            "source_url": page,
            "license": "CC0-1.0",
            "license_url": CC0,
            "license_verified": True,
            "author": "Mint Modeler (AI-generated Mint original)",
            "sha256": digest,
            "size_bytes": len(data),
            "triangles": model["triangles"],
            "rigged": False,
            "pose_type": "static",
            "visual_reviewed": False,
            "game_ready": False,
        })
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    kept = [a for a in manifest.get("assets", []) if not str(a.get("id", "")).startswith("mint-realistic-")]
    manifest["assets"] = kept + records
    manifest["npc_character_note"] = (
        "Five distinct realistic CC0 static human GLBs are registered as NPC candidates. "
        "They are not rigged or animated; do not treat them as gameplay-ready until rigging "
        "and visual/mobile review are complete."
    )
    manifest["release_blocked_until_visual_review"] = True
    MANIFEST.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\\n", encoding="utf-8")
    print(f"Downloaded and SHA-256 verified {len(records)} distinct static CC0 human GLBs ({sum(x['size_bytes'] for x in records):,} bytes).")
    print("All NPC candidates remain unapproved and unrigged.")
    return 0

if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as exc:
        print(f"MINT NPC ACQUISITION FAILED: {exc}", file=sys.stderr)
        sys.exit(1)
