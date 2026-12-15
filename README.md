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
Source-level graybox prototype committed:
- Procedural city blockout and third-person capsule controller.
- Follow camera, keyboard movement, jump, and Android touch HUD.
- Starter sedan scene with arcade throttle, reverse, steering, and collision.
- Player enter/exit interaction (E on desktop; ENTER / EXIT on touch HUD).

The vehicle and player interaction code has been committed but not yet validated in the Godot editor or on a device. Final quality assets, traffic, pedestrians, missions, save/load, district streaming, Android export, and physical-device verification remain incomplete.

See [the roadmap](docs/ROADMAP.md), [technical architecture](docs/TECHNICAL_ARCHITECTURE.md), and [asset policy](docs/ASSET_POLICY.md).
