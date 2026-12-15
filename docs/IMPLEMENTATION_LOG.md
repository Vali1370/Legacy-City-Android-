# Implementation Log

## 2026-12-16 — Acquired 122 CC0 GLB models
- Downloaded 122 actual Mint GLB files through GitHub Actions and committed them into `assets/production/mint/`; catalog-reported and verified downloaded payload: 307,697,748 bytes.
- Acquired categories: 24 vehicles, 27 buildings, 31 trees, 10 plants, 20 street props and 10 construction/industrial models. Each file has a SHA-256 entry and source URL in `assets/production/asset-index.json` and `production_assets/ASSET_REGISTER.md`.
- Added `scenes/production_asset_gallery.tscn` for local visual inspection and a dedicated headless Godot import/instantiate validation workflow. No APK is built by that workflow.
- Mint originals are AI-generated CC0 candidates; visual review, scale/orientation, material quality, LODs, collisions and mobile profiling remain pending. The animated hero character, NPCs, animations and material library are not yet complete.
- Acquisition workflow run 49645924009 succeeded and committed binaries as `6f709c7a29b223d88bf883f1f0ca0d6d4bff3c22`.

## 2026-12-16 — Production art quality gate and APK hold
- Audited the current project README, asset register, world generator and player visual setup. Confirmed that the shipped visual layer is still primitive graybox art: capsule/sphere humanoids, cube-based architecture, simple vehicle primitives and sphere-canopy trees. The previous successful 26.8 MB APK is a technical graybox export, not a visual acceptance build.
- Researched candidate sources: Poly Haven (hand-crafted CC0 hyperreal models/PBR materials), 3D Valley (per-item CC0 rigged/animated model index), KinemIQ (35 CC0 humanoid motion clips), and selective Mint static candidates. Recorded why low-poly packs and unrigged posed characters are not acceptable hero assets.
- Added docs/ART_ASSET_RESEARCH.md and updated the asset policy with the visual target, source/rights rules and rejection criteria.
- Added production_assets/asset-manifest.json, production_assets/README.md and scripts/validate_production_assets.py. The validator checks required categories, exact provenance, license verification, visual/game-ready approval, SHA-256, minimum source asset payload and final APK size.
- Updated the GitHub Actions workflow so it checks the production asset gate immediately after checkout, before installing Android dependencies or exporting. The final APK must be at least 250,000,000 bytes; the source asset payload must be at least 300,000,000 bytes. No dummy padding is accepted.
- No third-party model binaries have been downloaded or imported in this change. The manifest intentionally remains empty; therefore the asset gate blocks Android export until the real assets are acquired, inspected and integrated.
- Verification: GitHub repository files and workflow were updated. The Python validator is committed but has not been executed in a local Python/Godot environment in this turn. No new APK was produced.

## 2026-12-15 — Godot Android CI foundation
- Added a committed Android export preset targeting arm64-v8a with a debug APK output path and a unique application identifier.
- Added a GitHub Actions workflow pinned to Godot 4.4.1. It installs Java 17 and Android SDK/NDK dependencies, downloads the matching Godot editor and Android export templates, configures editor SDK paths, runs a headless editor import, exports a debug APK, and uploads it as a 14-day workflow artifact.
- Updated .gitignore so export_presets.cfg is versioned; build output and generated Godot cache remain ignored.
- Verification: GitHub Actions run 49638767588 completed successfully; Godot import, Android export, APK signing verification and artifact upload all passed. The artifact was a 26.8 MB ZIP containing the graybox debug APK. This does not verify physical-device behavior.

## 2026-12-15 — Player motion-state and facial-detail pass
- Expanded the procedural humanoid animation logic into explicit idle, walk, run, jump, fall and landing-recovery states derived from player speed and floor state.
- Added simple eyes, shirt hem and belt details to improve character readability without adding external textures or dependencies.
- Registered Quaternius Universal Base Characters and Universal Animation Library as CC0 candidates. Neither archive was downloaded or imported.
- Verification: source commits completed; visual appearance, animation, Godot runtime and Android performance were not verified.

## 2026-12-15 — Optional rigged-character scene hook
- Added an optional PackedScene hook for an imported rigged character and an AnimationPlayer clip bridge.
- Kept the procedural fallback; no external character or animation clips have yet been assigned.
- Verification: source commits completed; model import, rig retargeting and playback remain unverified.


## 2026-12-16 — KinemIQ animation acquisition pipeline
- Added a pinned downloader for the official KinemIQ v1.0 GLB release (2,224,141-byte archive; SHA-256 64ca5ab4a92c9da079c5e88ca509391b0a58a24ccf2a1307b16e2f0fc6b23ffc).
- The workflow verifies the exact archive checksum, retrieves and checks the CC0 license, inspects GLB v2 structure, extracts only GLB files containing animation clips, records actual clip names and checksums, and appends entries to the production asset manifest.
- The mannequin included in the animation release is not approved as the hero character. Clips are supplemental until retargeted and tested on the final human rig.
- The acquisition workflow will download these files on its next run and commit them to the project. This commit adds the acquisition pipeline only; it does not claim the animation binaries are already present.
