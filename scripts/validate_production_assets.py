#!/usr/bin/env python3
"""Fail closed unless production-grade, licensed game assets are present."""
from __future__ import annotations
import argparse, hashlib, json, sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "production_assets" / "asset-manifest.json"
ALLOWED_LICENSES = {"CC0-1.0", "CC-BY-3.0", "CC-BY-4.0"}
ALLOWED_EXTENSIONS = {".glb", ".gltf", ".fbx", ".png", ".jpg", ".jpeg", ".webp", ".ogg", ".wav"}

def fail(messages: list[str]) -> int:
    print("PRODUCTION ASSET GATE: BLOCKED")
    for message in messages:
        print(f"- {message}")
    return 2

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--apk", type=Path, help="Verify a finished APK against the minimum package-size requirement.")
    args = parser.parse_args()
    if args.apk:
        apk = args.apk if args.apk.is_absolute() else ROOT / args.apk
        if not apk.is_file():
            return fail([f"APK not found: {apk}"])
        try:
            manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            return fail([f"Cannot read asset manifest: {exc}"])
        minimum = int(manifest.get("minimum_apk_bytes", 250_000_000))
        actual = apk.stat().st_size
        if actual < minimum:
            return fail([f"APK is {actual:,} bytes; minimum is {minimum:,} bytes (250 MB). No artifact will be published."])
        print(f"APK size gate passed: {actual:,} bytes.")
        return 0
    if not MANIFEST.is_file():
        return fail(["production_assets/asset-manifest.json is missing."])
    try:
        manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        return fail([f"Cannot read asset manifest: {exc}"])
    errors: list[str] = []
    minimums = manifest.get("required_category_counts", {})
    assets = manifest.get("assets", [])
    if not isinstance(assets, list):
        return fail(["Manifest 'assets' must be an array."])
    counts: Counter[str] = Counter()
    total_bytes = 0
    seen_paths: set[str] = set()
    for index, asset in enumerate(assets):
        label = asset.get("name", f"asset #{index + 1}")
        category = asset.get("category", "")
        approved = asset.get("visual_reviewed") is True and asset.get("game_ready") is True

        if category == "pbr_materials":
            files = asset.get("files", [])
            found_maps: set[str] = set()
            if not isinstance(files, list) or not files:
                errors.append(f"{label}: missing PBR map file records.")
                files = []
            for file_record in files:
                rel = file_record.get("file", "")
                if not rel:
                    errors.append(f"{label}: PBR map has no file path.")
                    continue
                if rel in seen_paths:
                    errors.append(f"{label}: duplicate path {rel}.")
                    continue
                seen_paths.add(rel)
                path = (ROOT / rel).resolve()
                if ROOT not in path.parents:
                    errors.append(f"{label}: PBR path escapes the repository ({rel}).")
                    continue
                if not path.is_file():
                    errors.append(f"{label}: PBR map is missing ({rel}).")
                    continue
                if path.suffix.lower() not in ALLOWED_EXTENSIONS:
                    errors.append(f"{label}: unsupported PBR map format {path.suffix}.")
                    continue
                total_bytes += path.stat().st_size
                expected_hash = str(file_record.get("sha256", "")).lower()
                if not expected_hash:
                    errors.append(f"{label}: PBR map is missing SHA-256 ({rel}).")
                elif hashlib.sha256(path.read_bytes()).hexdigest() != expected_hash:
                    errors.append(f"{label}: PBR map SHA-256 mismatch ({rel}).")
                lower_name = path.name.lower()
                if lower_name.endswith("_color.jpg"):
                    found_maps.add("color")
                elif lower_name.endswith("_normalgl.jpg") or lower_name.endswith("_normaldx.jpg"):
                    found_maps.add("normal")
                elif lower_name.endswith("_roughness.jpg"):
                    found_maps.add("roughness")
            for required_map in ("color", "normal", "roughness"):
                if required_map not in found_maps:
                    errors.append(f"{label}: required PBR map '{required_map}' is missing.")
            if approved:
                counts[category] += 1
            for key in ("author", "source_url", "license", "license_url"):
                if not asset.get(key):
                    errors.append(f"{label}: missing provenance field '{key}'.")
            if asset.get("license") not in ALLOWED_LICENSES:
                errors.append(f"{label}: license must be CC0-1.0, CC-BY-3.0 or CC-BY-4.0.")
            if asset.get("license_verified") is not True:
                errors.append(f"{label}: exact asset license has not been verified.")
            if asset.get("visual_reviewed") is not True:
                errors.append(f"{label}: visual inspection has not been approved.")
            if asset.get("game_ready") is not True:
                errors.append(f"{label}: game-ready status is not approved.")
            continue

        rel = asset.get("path", "")
        if isinstance(rel, str) and rel.startswith("res://"):
            rel = rel[6:]
        if not rel:
            errors.append(f"{label}: missing project-relative path.")
            continue
        if rel in seen_paths:
            errors.append(f"{label}: duplicate path {rel}.")
            continue
        seen_paths.add(rel)
        path = (ROOT / rel).resolve()
        if ROOT not in path.parents:
            errors.append(f"{label}: path escapes the repository.")
            continue
        if not path.is_file():
            errors.append(f"{label}: file is missing ({rel}).")
            continue
        if path.suffix.lower() not in ALLOWED_EXTENSIONS:
            errors.append(f"{label}: unsupported asset format {path.suffix}.")
            continue
        total_bytes += path.stat().st_size
        units = int(asset.get("clip_count", 1)) if category == "animations" else 1
        if approved:
            counts[category] += max(0, units)
        for key in ("author", "source_url", "license", "license_url", "sha256"):
            if not asset.get(key):
                errors.append(f"{label}: missing provenance field '{key}'.")
        if asset.get("license") not in ALLOWED_LICENSES:
            errors.append(f"{label}: license must be CC0-1.0, CC-BY-3.0 or CC-BY-4.0.")
        if asset.get("license_verified") is not True:
            errors.append(f"{label}: exact asset license has not been verified.")
        if asset.get("visual_reviewed") is not True:
            errors.append(f"{label}: visual inspection has not been approved.")
        if asset.get("game_ready") is not True:
            errors.append(f"{label}: game-ready status is not approved.")
        expected_hash = str(asset.get("sha256", "")).lower()
        if expected_hash:
            digest = hashlib.sha256(path.read_bytes()).hexdigest()
            if digest != expected_hash:
                errors.append(f"{label}: SHA-256 does not match the manifest.")
        min_triangles = int(asset.get("minimum_triangles", 0))
        triangles = int(asset.get("triangles", 0))
        if min_triangles and triangles < min_triangles:
            errors.append(f"{label}: {triangles:,} triangles is below minimum {min_triangles:,}.")
        min_texture = int(asset.get("minimum_texture_resolution", 0))
        texture = int(asset.get("max_texture_resolution", 0))
        if min_texture and texture < min_texture:
            errors.append(f"{label}: texture resolution {texture} is below {min_texture}.")
        if asset.get("license") != "CC0-1.0" and not asset.get("attribution"):
            errors.append(f"{label}: attribution text is required for {asset.get('license')}.")
    for category, minimum in minimums.items():
        actual = counts[category]
        if actual < int(minimum):
            errors.append(f"Category '{category}': {actual}/{minimum} approved assets.")
    min_source_bytes = int(manifest.get("minimum_source_asset_bytes", 300_000_000))
    if total_bytes < min_source_bytes:
        errors.append(f"Production source assets total {total_bytes:,} bytes; at least {min_source_bytes:,} bytes are required.")
    if errors:
        return fail(errors)
    print(f"PRODUCTION ASSET GATE: PASSED ({len(assets)} assets, {total_bytes:,} source bytes).")
    print("Android export may proceed; final APK must still pass the 250 MB package-size gate.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
