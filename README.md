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

## Current source status
The graybox prototype currently includes:
- Procedural city blockout and third-person capsule controller.
- Follow camera, keyboard movement, jump, and Android touch HUD.
- Starter sedan with arcade driving and enter/exit interaction.
- Six AI traffic cars patrolling two opposing lanes.
- Eight generic pedestrians on four sidewalk routes, plus one signal-gated crosswalk pedestrian.
- Pedestrian player-awareness, close-range yielding, turning to face the player, endpoint pauses, and lightweight separation steering.
- Basic central north-south traffic signal and same-lane headway braking.
- Data-driven mission board with courier delivery (250 credits), mechanic parts run (400 credits), and city photo tour (350 credits).
- Three procedural NPC mission givers with distinct outfit colors, floating status labels and simple idle sway.
- Version-2 JSON persistence for mission states, active mission ID and credits, with migration from the previous version-1 courier save.
- Basic five-star wanted level and a procedural police cruiser pursuit triggered by high-speed pedestrian or traffic collisions; higher alert levels can spawn a second cruiser.

This remains an early graybox. Police behavior is a direct-steering prototype without line-of-sight, road pathfinding, arrest, siren audio or advanced tactics. Pedestrian steering does not yet provide full static-obstacle navigation or schedules. Mission givers are stationary contacts. Player/vehicle save state, district streaming, final quality assets and Android export remain incomplete.

## Verification status
Source changes are committed, but Godot editor/headless validation and Android export have not been run in the current environment. No APK or physical-device test is claimed. See [the roadmap](docs/ROADMAP.md), [implementation log](docs/IMPLEMENTATION_LOG.md), [technical architecture](docs/TECHNICAL_ARCHITECTURE.md), and [asset policy](docs/ASSET_POLICY.md).
