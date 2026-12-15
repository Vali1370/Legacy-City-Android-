#!/usr/bin/env python3
"""Download and verify the pinned KinemIQ CC0 humanoid animation release."""
from __future__ import annotations
import hashlib, json, struct, sys, urllib.request, zipfile, io
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/production/animations/kinemiq"
INDEX = OUT / "asset-index.json"
ARCHIVE_URLS = [
    "https://github.com/Kinemiq/free-game-animations/releases/download/v1.0/KinemIQ_Free_Animations_CC0_GLB.zip",
    "https://huggingface.co/datasets/Kinemiq/free-game-animations/resolve/main/KinemIQ_Free_Animations_CC0_GLB.zip?download=true",
]
GLB_NAME = "KinemIQ_Free_Animations_CC0_GLB.zip"
EXPECTED_SIZE = 2_224_141
EXPECTED_SHA256 = "64ca5ab4a92c9da079c5e88ca509391b0a58a24ccf2a1307b16e2f0fc6b23ffc"
LICENSE_URL = "https://creativecommons.org/publicdomain/zero/1.0/legalcode.txt"
SOURCE_URL = "https://github.com/Kinemiq/free-game-animations/releases/tag/v1.0"
HEADERS = {"User-Agent":"LEGACY-CITY-Android-Asset-Acquirer/1.0","Accept":"*/*"}

def get(url: str) -> bytes:
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=120) as response:
        return response.read()

def get_archive() -> bytes:
    errors = []
    for url in ARCHIVE_URLS:
        try:
            data = get(url)
            digest = hashlib.sha256(data).hexdigest()
            if len(data) == EXPECTED_SIZE and digest == EXPECTED_SHA256:
                print("Downloaded verified KinemIQ archive from " + url.split("?")[0])
                return data
            errors.append(f"{url}: unexpected size/hash ({len(data)} bytes, {digest})")
        except Exception as exc:
            errors.append(f"{url}: {exc}")
    raise RuntimeError("All KinemIQ archive mirrors failed: " + " | ".join(errors))

def parse_glb_animations(data: bytes) -> list[str]:
    if len(data) < 20 or data[:4] != b"glTF":
        raise RuntimeError("Downloaded file is not a valid binary glTF.")
    version, total = struct.unpack_from("<II", data, 4)
    if version != 2 or total != len(data):
        raise RuntimeError("Invalid GLB version or declared length.")
    offset = 12
    while offset + 8 <= len(data):
        chunk_len, chunk_type = struct.unpack_from("<II", data, offset)
        offset += 8
        chunk = data[offset:offset+chunk_len]
        offset += chunk_len
        if chunk_type == 0x4E4F534A:
            doc = json.loads(chunk.decode("utf-8").rstrip(" \\t\\r\\n\\0"))
            return [str(a.get("name") or f"Animation_{i+1}") for i,a in enumerate(doc.get("animations",[]))]
    raise RuntimeError("GLB JSON chunk is missing.")

def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    archive = get_archive()
    license_text = get(LICENSE_URL).decode("utf-8")
    if "CREATIVE COMMONS LEGAL CODE" not in license_text.upper() or "CC0 1.0 UNIVERSAL" not in license_text.upper():
        raise RuntimeError("Official Creative Commons CC0 legal code could not be verified.")
    extracted=[]
    with zipfile.ZipFile(io.BytesIO(archive)) as zf:
        for info in zf.infolist():
            if info.is_dir() or not info.filename.lower().endswith(".glb"):
                continue
            name=Path(info.filename).name
            if not name or name.startswith("."):
                continue
            data=zf.read(info)
            clips=parse_glb_animations(data)
            if not clips:
                continue
            target=OUT/name
            target.write_bytes(data)
            extracted.append({
                "id":"kinemiq-"+target.stem.lower().replace("_","-"),
                "name":target.stem,
                "category":"animations",
                "path":"res://"+target.relative_to(ROOT).as_posix(),
                "source_url":SOURCE_URL,
                "archive_source_url":ARCHIVE_URLS[0],
                "license":"CC0-1.0",
                "license_url":LICENSE_URL,
                "license_verified":True,
                "author":"KinemIQ (retargeted Quaternius Universal Animation Library)",
                "sha256":hashlib.sha256(data).hexdigest(),
                "size_bytes":len(data),
                "clip_count":len(clips),
                "animation_names":clips,
                "visual_reviewed":False,
                "game_ready":False,
                "rigged":True,
                "skeleton_bones":66
            })
    if not extracted:
        raise RuntimeError("No animated GLB found in the pinned KinemIQ release.")
    (OUT/"LICENSE-CC0.txt").write_text(license_text,encoding="utf-8")
    (OUT/"SOURCE-ARCHIVE-SHA256.txt").write_text(f"{EXPECTED_SHA256}  {GLB_NAME}\\n",encoding="utf-8")
    index={"source":SOURCE_URL,"archive_source_urls":ARCHIVE_URLS,"license":"CC0-1.0","license_url":LICENSE_URL,"archive_sha256":EXPECTED_SHA256,"assets":extracted}
    INDEX.write_text(json.dumps(index,indent=2,ensure_ascii=False)+"\\n",encoding="utf-8")
    manifest_path=ROOT/"production_assets/asset-manifest.json"
    manifest=json.loads(manifest_path.read_text(encoding="utf-8"))
    old=[a for a in manifest.get("assets",[]) if not str(a.get("id","")).startswith("kinemiq-")]
    manifest["assets"]=old+extracted
    manifest["animation_source"]="KinemIQ v1.0 CC0 GLB release"
    manifest["release_blocked_until_visual_review"]=True
    manifest_path.write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+"\\n",encoding="utf-8")
    print(f"Downloaded {len(extracted)} animated GLB file(s), {sum(a['clip_count'] for a in extracted)} clips; archive SHA-256 verified.")
    return 0

if __name__=="__main__":
    try: sys.exit(main())
    except Exception as exc:
        print(f"KINEMIQ ACQUISITION FAILED: {exc}",file=sys.stderr)
        sys.exit(1)
