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

## Automated Android build
The repository now includes:
- `export_presets.cfg`: a debug Android export preset targeting 64-bit ARM devices.
- `.github/workflows/android.yml`: GitHub Actions workflow that installs Java 17, Android SDK/NDK dependencies, Godot 4.4.1 and its export templates; imports the project, attempts a debug APK export, and uploads the APK as a workflow artifact if successful.

To start a build, push to `main` or run **Actions → Godot Android CI → Run workflow**. Download a successful APK from the run's **Artifacts** section. The workflow currently produces an unsigned-for-release debug build intended for testing, not a Play Store release. A successful workflow run is still required before an APK can be claimed as built. Godot editor and Android export validation have not yet been confirmed by a completed Actions run.

## Current source status
The graybox prototype currently includes:
- Procedural city blockout and third-person controller with a separate humanoid visual host, procedural animation fallback, and an optional imported rigged-character scene slot with configurable AnimationPlayer clip mapping for idle/walk/run/jump/fall/landing.
- Procedural facade windows, rooftop HVAC details, ground-floor storefront glass/doors/sign panels/awnings, dashed road center markings, repeated streetlights and sidewalk trees using batched MultiMesh geometry.
- Follow camera, keyboard movement, jump, and Android touch HUD.
- Starter sedan with arcade driving and enter/exit interaction, plus procedural hood/trunk, bumpers, grille, mirrors, tire/hub assemblies and emissive lamps.
- Six AI traffic cars patrolling two opposing lanes.
- Eight generic pedestrians on four sidewalk routes, plus one signal-gated crosswalk pedestrian.
- Pedestrian player-awareness, close-range yielding, turning to face the player, endpoint pauses, and lightweight separation steering.
- Basic central north-south traffic signal and same-lane headway braking.
- Data-driven mission board with courier delivery (250 credits), mechanic parts run (400 credits), and city photo tour (350 credits).
- Three procedural NPC mission givers with distinct outfit colors, floating status labels and simple idle sway.
- Version-2 JSON persistence for mission states, active mission ID and credits, with migration from the previous version-1 courier save.
- Five-star wanted level and police pursuit with direct visibility checks, last-known-position searching, alternating emergency lights and proximity arrest.

This remains an early graybox. The player and environment visuals are original procedural placeholders, not final realistic assets. The player humanoid is not a rigged production character and uses scripted pose changes. Quaternius Universal Base Characters and Universal Animation Library remain CC0 candidates; an optional rigged-scene integration hook and a controlled import checklist are now present, but neither archive has been downloaded or bundled and imported animation playback is not active until a model, AnimationPlayer, and verified clip names are assigned. Police behavior uses direct steering rather than road graph navigation and has no siren audio, dispatch system or arrest animation. Pedestrian steering does not yet provide full static-obstacle navigation or schedules. Mission givers are stationary contacts. Player/vehicle save state, district streaming, licensed final assets and Android device validation remain incomplete.

## Verification status
Source changes and CI configuration are committed. The new GitHub Actions workflow must complete successfully before the project can be considered Godot-imported or APK-exported. No successful workflow run or physical-device test is claimed yet. See [the roadmap](docs/ROADMAP.md), [implementation log](docs/IMPLEMENTATION_LOG.md), [technical architecture](docs/TECHNICAL_ARCHITECTURE.md), [character integration guide](docs/CHARACTER_ASSET_INTEGRATION.md), and [asset policy](docs/ASSET_POLICY.md).
