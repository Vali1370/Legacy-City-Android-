# LEGACY CITY — Open World

An original third-person open-world action game for Android, developed with Godot 4.

## Target
- Platform: Android APK
- Initial reference device: Xiaomi Poco F4 (6 GB RAM, Snapdragon 870 / Adreno 650)
- Initial performance goal: stable 30 FPS, subject to real-device profiling
- Rendering: Godot Mobile renderer (Vulkan) first; Compatibility renderer as a fallback if device testing requires it
- World: medium-sized, streamed by districts

## First playable milestone
A vertical slice containing one compact city district, third-person player movement, one drivable vehicle, basic traffic/NPC placeholders, and one short mission.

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

## Current status
Godot starter project committed: procedural city blockout, third-person capsule controller, follow camera, keyboard controls, and Android touch HUD. This is an early graybox prototype; final 3D assets, vehicles, traffic, missions, save system, Android export, and physical-device verification are not complete.

See [the roadmap](docs/ROADMAP.md) and [asset policy](docs/ASSET_POLICY.md).
