#!/usr/bin/env python3
"""Acquire curated free CC0 GLB candidates into the Godot project."""
from __future__ import annotations
import concurrent.futures, hashlib, json, sys, time, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SELECTION = ROOT / "assets" / "free-assets-selection.json"
CATALOG_URL = "https://raw.githubusercontent.com/mintdotgg/free-3d-models/cd7040e9998ce6d682a93c91bccd8d8107c3dc7e/catalog.json"
USER_AGENT = "LEGACY-CITY-Android-Asset-Acquirer/1.0"
CATEGORY_MAP = {"cars":"vehicles","buildings":"city_buildings","trees":"vegetation","plants":"vegetation","street-props":"environment_props","construction":"environment_props"}

def fetch_bytes(url: str, expected_size: int | None = None) -> bytes:
    last_error = None
    for attempt in range(4):
        try:
            request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(request, timeout=90) as response:
                data = response.read()
            if expected_size is not None and len(data) != expected_size:
                raise RuntimeError(f"size mismatch: expected {expected_size}, received {len(data)}")
            return data
        except Exception as exc:
            last_error = exc
            if attempt < 3:
                time.sleep(2 ** attempt)
    raise RuntimeError(f"download failed for {url}: {last_error}")

def main() -> int:
    if not SELECTION.is_file():
        raise RuntimeError(f"Missing selection file: {SELECTION}")
    selection = json.loads(SELECTION.read_text(encoding="utf-8"))
    catalog = json.loads(fetch_bytes(CATALOG_URL).decode("utf-8"))
    by_slug = {item["slug"]: item for item in catalog}
    selected = selection.get("assets", [])
    if not selected:
        raise RuntimeError("The curated asset selection is empty.")
    for entry in selected:
        source = by_slug.get(entry["slug"])
        if source is None:
            raise RuntimeError(f"Selected model missing from pinned catalog: {entry['slug']}")
        expected = {"glbUrl":entry["url"],"glbBytes":entry["bytes"],"triangles":entry["triangles"],"url":entry["source_url"]}
        for key, value in expected.items():
            if source.get(key) != value:
                raise RuntimeError(f"Pinned catalog metadata changed for {entry['slug']} ({key}).")
        if source.get("style") != "realistic" or int(source.get("triangles", 0)) < 18000:
            raise RuntimeError(f"Model failed style/mesh threshold: {entry['slug']}")

    print(f"Acquiring {len(selected)} curated realistic GLB models.")
    def acquire(entry: dict) -> dict:
        category = entry["category"]
        rel = Path("assets/production/mint") / category / f"{entry['slug']}.glb"
        target = ROOT / rel
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.is_file() and target.stat().st_size == int(entry["bytes"]) and target.read_bytes()[:4] == b"glTF":
            digest = hashlib.sha256(target.read_bytes()).hexdigest()
        else:
            data = fetch_bytes(entry["url"], int(entry["bytes"]))
            if data[:4] != b"glTF":
                raise RuntimeError(f"Not a binary glTF: {entry['slug']}")
            temp = target.with_suffix(".glb.part")
            temp.write_bytes(data)
            temp.replace(target)
            digest = hashlib.sha256(data).hexdigest()
        return {
            "id":entry["slug"],"name":entry["name"],"category":CATEGORY_MAP[category],
            "source_category":category,"path":"res://"+rel.as_posix(),
            "source_url":entry["source_url"],"preview_url":entry.get("preview_url",""),
            "license":"CC0-1.0","license_url":selection["license_url"],"license_verified":True,
            "author":"Mint Modeler (AI-generated Mint original)","sha256":digest,
            "size_bytes":target.stat().st_size,"triangles":int(entry["triangles"]),
            "dimensions_m":entry.get("dimensions_m",[]),"visual_reviewed":False,
            "game_ready":False,"rigged":False
        }

    results=[]
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
        futures=[pool.submit(acquire,entry) for entry in selected]
        for future in concurrent.futures.as_completed(futures):
            results.append(future.result())
            print(f"Downloaded and verified {len(results)}/{len(selected)}")
    results.sort(key=lambda item:item["id"])
    total=sum(item["size_bytes"] for item in results)
    minimum=int(selection.get("minimum_source_bytes",300_000_000))
    if total < minimum:
        raise RuntimeError(f"Source payload {total:,} bytes is below {minimum:,} bytes.")

    index={"schema_version":1,"source":"Mint free 3D models","catalog_commit":selection["catalog_commit"],
           "license":"CC0-1.0","notice":"Mint originals are AI-generated. Candidate assets require visual review and mobile optimization.",
           "asset_count":len(results),"total_bytes":total,"assets":results}
    out=ROOT/"assets/production"
    out.mkdir(parents=True,exist_ok=True)
    (out/"asset-index.json").write_text(json.dumps(index,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")

    manifest_path=ROOT/"production_assets/asset-manifest.json"
    manifest=json.loads(manifest_path.read_text(encoding="utf-8")) if manifest_path.exists() else {}
    manifest.setdefault("schema_version",1)
    manifest.setdefault("minimum_source_asset_bytes",minimum)
    manifest.setdefault("minimum_apk_bytes",250_000_000)
    manifest.setdefault("required_category_counts",{"player_character":1,"npc_characters":5,"vehicles":8,"city_buildings":12,"vegetation":10,"environment_props":20,"pbr_materials":12,"animations":25})
    manifest["assets"]=results
    manifest["acquisition_source"]="Mint CC0 catalog pinned at "+selection["catalog_commit"]
    manifest["source_asset_bytes"]=total
    manifest["release_blocked_until_visual_review"]=True
    manifest_path.write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")

    lines=["# Acquired CC0 asset register","","- Source: [Mint free 3D models](https://mint.gg/free-3d-models)",
           f"- Catalog snapshot: {selection['catalog_commit']}","- License: CC0 1.0 as stated by source catalog/model pages.",
           "- Mint originals are AI-generated; these are candidate assets, not visually approved final assets.",
           f"- Acquired: {len(results)} GLB files; {total:,} bytes ({total/1_000_000:.1f} MB).",
           "","| Category | Model | Triangles | Size (bytes) | Source |","|---|---|---:|---:|---|"]
    for item in results:
        lines.append(f"| {item['category']} | {item['name']} | {item['triangles']:,} | {item['size_bytes']:,} | [Mint]({item['source_url']}) |")
    (ROOT/"production_assets/ASSET_REGISTER.md").write_text("\n".join(lines)+"\n",encoding="utf-8")
    (out/"README.md").write_text("# Acquired production asset candidates\n\nReal downloaded GLB files, not links or placeholders. Mint originals are AI-generated CC0 candidates. SHA-256 hashes are in asset-index.json. Visual review, scale/orientation checks, LODs, collision and mobile performance checks remain required. Android release stays blocked until a rigged hero character, distinct animated NPCs, animation clips and visual approvals are added.\n",encoding="utf-8")
    print(f"ASSET ACQUISITION PASSED: {len(results)} models, {total:,} bytes.")
    return 0

if __name__=="__main__":
    try: sys.exit(main())
    except Exception as exc:
        print(f"ASSET ACQUISITION FAILED: {exc}",file=sys.stderr)
        sys.exit(1)
