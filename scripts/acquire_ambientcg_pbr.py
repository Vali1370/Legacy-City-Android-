#!/usr/bin/env python3
"""Download twelve distinct ambientCG CC0 PBR material sets for the city project.

Uses ambientCG's public v3 API. Downloads 2K-JPG map archives, verifies ZIP
integrity, extracts only texture maps, records per-file SHA-256 and keeps every
material unapproved until visual/mobile review.
"""
from __future__ import annotations
import hashlib, json, re, sys, time, urllib.error, urllib.parse, urllib.request, zipfile
from io import BytesIO
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/production/pbr"
MANIFEST = ROOT / "production_assets/asset-manifest.json"
API = "https://ambientcg.com/api/v3/assets"
LICENSE = "https://creativecommons.org/publicdomain/zero/1.0/"
USER_AGENT = "LegacyCityAndroidAssetPipeline/1.0 (CC0 game asset acquisition)"
PINNED_ASPHALT = ("Asphalt033", "Asphalt 033")

TARGETS = [
    ("asphalt", "asphalt"),
    ("concrete", "concrete"),
    ("brick", "bricks"),
    ("building_facade", "facade"),
    ("sidewalk_paving", "paving stones"),
    ("weathered_metal", "metal"),
    ("wood", "wood"),
    ("soil", "ground soil"),
    ("grass", "grass"),
    ("gravel", "gravel"),
    ("stone", "stone"),
    ("plaster", "plaster"),
]

def get(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    last_error = None
    for attempt in range(5):
        try:
            with urllib.request.urlopen(req, timeout=240) as response:
                return response.read()
        except (urllib.error.URLError, TimeoutError, OSError) as exc:
            last_error = exc
            if attempt == 4:
                break
            delay = min(5 * (2 ** attempt), 60)
            print(f"Network retry {attempt + 1}/4 in {delay}s for {url}: {exc}", flush=True)
            time.sleep(delay)
    raise RuntimeError(f"Download failed after five attempts: {url}: {last_error}")

def fetch_candidates(query: str):
    params = urllib.parse.urlencode({
        "type": "material", "q": query, "limit": 30,
        "sort": "popular", "include": "title,tags,downloads"
    })
    payload = json.loads(get(API + "?" + params).decode("utf-8"))
    return payload.get("assets", [])

def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    old = [x for x in manifest.get("assets", []) if not str(x.get("id", "")).startswith("ambientcg-pbr-")]
    records, used = [], set()
    previous_pbr = [x for x in manifest.get("assets", []) if x.get("category") == "pbr_materials"]
    previous_by_role = {x.get("material_role"): x for x in previous_pbr}
    for slot, query in TARGETS:
        # Keep already committed, hash-verified sets for unchanged material roles.
        # This avoids re-querying and re-downloading hundreds of megabytes on every CI run.
        previous = previous_by_role.get(slot)
        if slot != "asphalt" and previous:
            valid_files = previous.get("files", [])
            valid = bool(valid_files)
            found = set()
            for item in valid_files:
                rel = item.get("file", "")
                path = ROOT / rel
                if not rel or not path.is_file():
                    valid = False
                    break
                if hashlib.sha256(path.read_bytes()).hexdigest() != str(item.get("sha256", "")).lower():
                    valid = False
                    break
                low = path.name.lower()
                if low.endswith("_color.jpg"): found.add("color")
                if low.endswith("_normalgl.jpg") or low.endswith("_normaldx.jpg"): found.add("normal")
                if low.endswith("_roughness.jpg"): found.add("roughness")
            if valid and {"color", "normal", "roughness"}.issubset(found):
                records.append(previous)
                used.add(str(previous.get("source_url", "")).rstrip("/").split("/")[-1])
                print(f"Reused verified {slot} material: {previous.get('name')}", flush=True)
                continue

        chosen = None
        if slot == "asphalt":
            chosen = (
                {"id": PINNED_ASPHALT[0], "title": PINNED_ASPHALT[1]},
                {"url": "https://ambientcg.com/get?file=Asphalt033_2K-JPG.zip"}
            )
        for candidate in ([] if chosen else fetch_candidates(query)):
            asset_id = candidate.get("id")
            if not asset_id or asset_id in used:
                continue
            downloads = candidate.get("downloads", [])
            item = next((d for d in downloads if d.get("attributes") == "2K-JPG" and d.get("extension") == "zip"), None)
            if item and item.get("url"):
                chosen = (candidate, item)
                break
        if not chosen:
            raise RuntimeError(f"No unique 2K-JPG CC0 PBR material found for slot '{slot}' ({query})")
        candidate, download = chosen
        asset_id = candidate["id"]
        archive = get(download["url"])
        if len(archive) < 100_000:
            raise RuntimeError(f"Unexpectedly small archive for {asset_id}")
        try:
            zf = zipfile.ZipFile(BytesIO(archive))
            bad = zf.testzip()
            if bad:
                raise RuntimeError(f"Corrupt ZIP member {bad} in {asset_id}")
        except zipfile.BadZipFile as exc:
            raise RuntimeError(f"Invalid ZIP for {asset_id}") from exc
        dest = OUT / asset_id
        dest.mkdir(parents=True, exist_ok=True)
        files = []
        for info in zf.infolist():
            if info.is_dir():
                continue
            name = Path(info.filename).name
            if not name.lower().endswith((".jpg", ".jpeg", ".png")):
                continue
            if not re.search(r"_(Color|NormalGL|NormalDX|Roughness|Displacement|AmbientOcclusion|AO)(?:_|\.)", name, re.I):
                continue
            data = zf.read(info)
            if not data:
                continue
            path = dest / name
            path.write_bytes(data)
            files.append({"file": str(path.relative_to(ROOT)), "sha256": hashlib.sha256(data).hexdigest(), "size_bytes": len(data)})
        kinds = set()
        for f in files:
            n = Path(f["file"]).name.lower()
            if "_color" in n: kinds.add("color")
            if "_normalgl" in n or "_normaldx" in n: kinds.add("normal")
            if "_roughness" in n: kinds.add("roughness")
        if not {"color", "normal", "roughness"}.issubset(kinds):
            raise RuntimeError(f"{asset_id} lacks required Color/Normal/Roughness maps; found {sorted(kinds)}")
        used.add(asset_id)
        records.append({
            "id": "ambientcg-pbr-" + slot,
            "name": candidate.get("title", asset_id),
            "category": "pbr_materials",
            "material_role": slot,
            "source_url": "https://ambientcg.com/a/" + asset_id,
            "download_url": download["url"],
            "author": "ambientCG contributors",
            "license": "CC0-1.0",
            "license_url": LICENSE,
            "license_verified": True,
            "resolution": "2K-JPG",
            "maps": sorted(kinds),
            "files": files,
            "archive_sha256": hashlib.sha256(archive).hexdigest(),
            "archive_size_bytes": len(archive),
            "visual_reviewed": False,
            "game_ready": False
        })
        print(f"Verified {asset_id}: {len(files)} map files, {len(archive):,} archive bytes")
    new_file_paths = {f["file"] for record in records for f in record["files"]}
    for previous in previous_pbr:
        for old_file in previous.get("files", []):
            old_rel = old_file.get("file", "")
            if old_rel and old_rel not in new_file_paths:
                stale_path = ROOT / old_rel
                if stale_path.is_file():
                    stale_path.unlink()
                try:
                    stale_path.parent.rmdir()
                except OSError:
                    pass
    manifest["assets"] = old + records
    manifest["pbr_material_note"] = "Twelve distinct ambientCG CC0 2K PBR sets imported; each includes Color, Normal and Roughness maps. All remain unapproved pending visual, UV-scale and Android performance review."
    manifest["release_blocked_until_visual_review"] = True
    MANIFEST.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Imported {len(records)} unique CC0 PBR material sets.")
    return 0

if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as exc:
        print(f"PBR MATERIAL ACQUISITION FAILED: {exc}", file=sys.stderr)
        sys.exit(1)
