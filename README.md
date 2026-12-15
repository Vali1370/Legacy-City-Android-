# LEGACY CITY — Open World

An original third-person open-world action game for Android, developed with Godot 4.

## Target
- Platform: Android APK
- Initial reference device: Xiaomi Poco F4 (6 GB RAM, Snapdragon 870 / Adreno 650)
- Initial performance goal: stable 30 FPS, subject to real-device profiling
- Rendering: Godot Mobile renderer (Vulkan) first; Compatibility renderer as a fallback if device testing requires it
- World: medium-sized, streamed by districts

## First playable milestone
A vertical slice containing one compact city district, third-person player movement, one drivable vehicle, basic traffic/NPCs, and one short mission.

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
- Starter sedan with arcade driving and enter/exit interaction.
- Six AI traffic cars patrolling two opposing lanes.
- Eight pedestrians walking along four sidewalk waypoint routes.

Traffic and pedestrian agents are simple deterministic prototypes. They now include a basic central north-south signal cycle and same-lane headway braking. The signal system is still a one-axis prototype: cross-traffic phases, multiple coordinated crosswalks, general obstacle avoidance, navigation meshes and player reactions are not implemented. A single central crosswalk now has a signal-gated pedestrian prototype. All newly added gameplay code still requires Godot editor validation and testing on a physical Android device. A first courier mission prototype is now included with a contact marker, mission acceptance, destination marker and 250-credit completion reward. Mission persistence, additional mission types, final quality assets, district streaming, Android export and physical-device verification remain incomplete.

See [the roadmap](docs/ROADMAP.md), [technical architecture](docs/TECHNICAL_ARCHITECTURE.md), and [asset policy](docs/ASSET_POLICY.md).
