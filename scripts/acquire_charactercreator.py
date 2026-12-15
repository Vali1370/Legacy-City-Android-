#!/usr/bin/env python3
"""Acquire a CC0 MakeHuman-derived rigged character candidate and outfit parts."""
from __future__ import annotations
import hashlib, json, sys, urllib.request
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"assets/production/characters/charactercreator"
BASE="https://raw.githubusercontent.com/kblood/CharacterCreator/master/output/"
SOURCE="https://github.com/kblood/CharacterCreator"
LICENSE_NOTES="https://raw.githubusercontent.com/kblood/CharacterCreator/master/LICENSE-NOTES.md"
ASSET_LICENSES="https://raw.githubusercontent.com/kblood/CharacterCreator/master/output/asset_licenses.json"
# Git blob SHA-1 values and exact byte sizes from the upstream public repository.
FILES={
 "base_body_anim.glb":("bdbdab04eb85903e46c56ff56c7a1ea0cbe9c78b",8212156,"player_character"),
 "clothing_tshirt.glb":("ce7966dfd52c4bc6158e1e3b21969e6a63b066da",388104,"clothing"),
 "clothing_jeans.glb":("10b38785efef7196bc9903c9d8cdf236d28dc584",428704,"clothing"),
 "clothing_boots.glb":("7fea477d6496c9ccbfc4694a06ecebe9ed80abec",696608,"clothing"),
 "hair_short02.glb":("55243e1eb018ca44bd890f9acacb8c874eeb96f8",1103288,"hair"),
}
HEADERS={"User-Agent":"LegacyCityAssetAcquirer/1.0","Accept":"*/*"}

def get(url):
 req=urllib.request.Request(url,headers=HEADERS)
 with urllib.request.urlopen(req,timeout=120) as r: return r.read()

def git_blob_sha1(data):
 return hashlib.sha1(b"blob "+str(len(data)).encode()+b"\0"+data).hexdigest()

def main():
 OUT.mkdir(parents=True,exist_ok=True)
 notes=get(LICENSE_NOTES).decode("utf-8")
 licence_register=get(ASSET_LICENSES).decode("utf-8")
 if "CC0-1.0" not in notes and "CC0" not in notes:
  raise RuntimeError("Upstream generated-file CC0 declaration missing.")
 if '"license": "CC0"' not in licence_register and '"license":"CC0"' not in licence_register:
  raise RuntimeError("Upstream per-asset CC0 license register missing CC0 entries.")
 records=[]
 for name,(expected_sha,expected_size,category) in FILES.items():
  data=get(BASE+name)
  if len(data)!=expected_size or git_blob_sha1(data)!=expected_sha:
   raise RuntimeError(f"Upstream file integrity mismatch: {name}")
  (OUT/name).write_bytes(data)
  records.append({
   "id":"charactercreator-"+name.removesuffix(".glb").replace("_","-"),
   "name":name,
   "category":category,
   "path":"res://"+(OUT/name).relative_to(ROOT).as_posix(),
   "source_url":SOURCE+"/tree/master/output",
   "license":"CC0-1.0",
   "license_url":SOURCE+"/blob/master/LICENSE-NOTES.md",
   "license_verified":True,\n   "author":"Kasper Olesen (generated CharacterCreator output; MakeHuman system assets)",
   "upstream_git_blob_sha1":expected_sha,
   "sha256":hashlib.sha256(data).hexdigest(),
   "size_bytes":len(data),
   "visual_reviewed":False,
   "game_ready":False,
   "rigged":name=="base_body_anim.glb"
  })
 (OUT/"LICENSE-NOTES.md").write_text(notes,encoding="utf-8")
 (OUT/"asset_licenses.json").write_text(licence_register,encoding="utf-8")
 index={"source":SOURCE,"license":"CC0-1.0 for generated output assets only","license_notes_url":SOURCE+"/blob/master/LICENSE-NOTES.md","asset_license_register_url":SOURCE+"/blob/master/output/asset_licenses.json","assets":records,"approval_status":"candidate_not_visually_reviewed"}
 (OUT/"asset-index.json").write_text(json.dumps(index,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
 manifest_path=ROOT/"production_assets/asset-manifest.json"
 manifest=json.loads(manifest_path.read_text(encoding="utf-8"))
 manifest["assets"]=[a for a in manifest.get("assets",[]) if not str(a.get("id","")).startswith("charactercreator-")]+records
 manifest["player_character_candidate"]="charactercreator-base-body-anim"
 manifest["release_blocked_until_visual_review"]=True
 manifest_path.write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
 print(f"Downloaded and verified {len(records)} CharacterCreator CC0 GLB files ({sum(x['size_bytes'] for x in records)} bytes). Candidate remains unapproved.")
if __name__=="__main__":
 try: sys.exit(main())
 except Exception as exc:
  print(f"CHARACTER ACQUISITION FAILED: {exc}",file=sys.stderr); sys.exit(1)
