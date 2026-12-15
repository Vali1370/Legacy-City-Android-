# LEGACY CITY — Open World

An original third-person open-world action game for Android, developed with Godot 4.

## Target
- Platform: Android APK
- Initial reference device: Xiaomi Poco F4 (6 GB RAM, Snapdragon 870 / Adreno 650)
- Initial performance goal: stable 30 FPS, subject to real-device profiling
- Rendering: Godot Mobile renderer (Vulkan) first; Compatibility renderer as a fallback if device testing requires it
- World: medium-sized, streamed by districts

## First playable milestone
A vertical slice containing one compact city district, third-person player movement, one drivable vehicle, basic traffic/NPCs, short missions and persistent progress.

## Planned districts
1. Downtown
2. Residential
3. Industrial / harbor
4. Suburbs and countryside

## Engineering principles
- Original characters, locations, missions, audio, and branding; no ripped GTA assets.
- Stream world sectors instead of loading the entire city at once.
- Use LOD/HLOD, visibility ranges, occlusion culling, and texture budgets.
- Keep an asset register with source, author, license, modifications, and in-project path.
- Treat Android performance and touch controls as first-class requirements.

## Android build policy
The Godot Android export workflow is configured, and the previous graybox debug APK was successfully exported. That APK is not an approved visual test build. Android APK export is now blocked until the production art gate is passed. The workflow checks real asset files, exact licensing, visual approval, category coverage, checksums and package size before it can publish an APK.

The target is a real game package of at least 250,000,000 bytes, achieved through actual production models, textures, animations and environment content—not dummy files or padding. No test APK will be uploaded while the required production assets are missing.

## Current source status
Gameplay systems remain an early graybox prototype: player controller/camera, vehicle interaction, traffic, pedestrians, traffic lights, missions, persistence and basic police pursuit are present in source. The current player, city, trees and vehicles still use procedural primitive placeholder art. They are explicitly not final art and must be replaced before a visual test build is approved.

A production asset acquisition plan and automated release gate are now committed. Candidate sources include Poly Haven (hand-crafted CC0 PBR models/materials), 3D Valley's MakeHuman-based character creator, KinemIQ (CC0 humanoid animation clips), and Mint's CC0 realistic GLB catalog. A separate GitHub Actions acquisition workflow downloads and commits 122 selected Mint GLB models (about 307.7 MB expected) for vehicles, buildings, trees, plants, street props and construction equipment. Mint originals are AI-generated and remain candidates until visual review. Catalogs are not treated as blanket license grants: each individual file must be inspected and recorded. Low-poly city packs and static posed characters are not accepted as hero assets.

## Verification status
- GitHub Actions previously completed a successful Godot 4.4.1 Android debug export and uploaded a 26.8 MB ZIP artifact.
- That old APK is a graybox build and should not be used as the game's visual acceptance build.
- The current workflow blocks APK export until the production asset gate is satisfied.
- 122 real GLB model files have been downloaded and committed into `assets/production/mint/` (307,697,748 source bytes). A pinned KinemIQ CC0 animation acquisition step has now been added to the asset workflow; it verifies the official release archive checksum, extracts actual GLB animation clips, preserves the license and records clip names. Its download is pending the next acquisition workflow run. They cover 24 vehicles, 27 buildings, 31 trees, 10 plants, 20 street props and 10 construction/industrial assets. Their import/load validation runs separately from Android export. Mint originals are AI-generated candidates and still need visual review, optimization and gameplay placement.
- The hero character, animated NPCs, animation library and PBR material set are still outstanding. No real-device visual test is claimed.

See [the roadmap](docs/ROADMAP.md), [implementation log](docs/IMPLEMENTATION_LOG.md), [technical architecture](docs/TECHNICAL_ARCHITECTURE.md), [character integration guide](docs/CHARACTER_ASSET_INTEGRATION.md), [asset policy](docs/ASSET_POLICY.md), and [asset research](docs/ART_ASSET_RESEARCH.md).
