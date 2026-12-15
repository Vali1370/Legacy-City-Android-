# Development Roadmap

## Phase 0 — Project foundation
- [x] Connect the GitHub repository
- [x] Record the Android target and rendering strategy
- [x] Define the first vertical-slice acceptance criteria
- [x] Add Godot 4 project configuration and main scene
- [x] Add a pinned Godot 4.4.1 Android CI workflow and arm64 debug export preset
- [x] Confirm a successful Godot import and Android debug export in GitHub Actions (graybox technical build only)

## Phase 1 — Playable vertical slice
- [ ] One small, optimized city district with streaming boundaries
- [x] Third-person character controller and camera (source committed; runtime verification pending)
- [ ] Touch UI with multi-touch movement, camera, and action controls (basic buttons committed; multi-touch verification pending)
- [x] One drivable vehicle with enter/exit interaction (source committed; runtime verification pending)
- [x] Basic traffic and pedestrian agents (source committed; runtime verification pending)
- [x] First courier mission with accept interaction, destination marker, completion and credits reward (source committed; runtime verification pending)
- [x] Versioned JSON save/load for mission states and credits, including migration from save version 1 (source committed; runtime verification pending)
- [ ] Save/load for player position, vehicle state and broader world progress

## Phase 2 — Core open-world systems
- [ ] District streaming and spawn/despawn rules
- [x] Basic traffic signal cycle and same-lane headway braking (source committed; runtime verification pending)
- [ ] Full intersection phases, cross-traffic routing and robust obstacle avoidance
- [x] Pedestrian signal crossing, player awareness, yielding and lightweight separation (source committed; runtime verification pending)
- [ ] Navigation around static obstacles, pedestrian schedules and richer reactions
- [x] Basic wanted-level and police pursuit prototype (source committed; runtime verification pending)
- [ ] Police road graph navigation, audio siren, arrest animation and advanced pursuit tactics
- [ ] Combat and interaction systems
- [x] Data-driven mission board with three mission contacts and persistent progression (source committed; runtime verification pending)
- [ ] Map, pause, settings, and accessibility UI

## Phase 3 — Production art (current blocking phase)
- [x] Research high-quality free model and animation sources; record license/quality caveats
- [x] Curate 122 realistic CC0 GLB candidates and add automated download/verification/commit workflow (acquisition run pending)
- [x] Define an automated production-asset and package-size gate
- [ ] Import and visually approve a production-quality rigged player with a real face and detailed clothing
- [ ] Import at least five distinct human NPCs
- [x] Add pinned KinemIQ CC0 animation-pack acquisition and checksum/license verification to the asset workflow (download pending next workflow run)
- [ ] Import, inspect and retarget KinemIQ clips onto the final approved humanoid skeleton
- [ ] Replace the primitive starter car and traffic with complete detailed vehicles
- [ ] Replace cube buildings with modular detailed city architecture and PBR materials
- [ ] Replace sphere-canopy trees with varied, branch/leaf-detailed vegetation
- [ ] Add street furniture, industrial/harbor props, road details and high-quality PBR materials
- [ ] Create LODs, collision proxies, mobile texture variants and memory budgets
- [ ] Pass the production asset manifest, visual review and checksum validation

## Phase 4 — Android visual test and release candidate
- [x] Configure Godot Android debug export
- [x] Confirm the previous graybox APK export (not accepted for visual testing)
- [ ] Re-enable APK export only after production asset gate passes
- [ ] Require final APK size of at least 250,000,000 bytes without artificial padding
- [ ] Install and visually smoke-test on Xiaomi Poco F4
- [ ] Profile sustained frame rate, memory, heat, loading and save recovery
- [ ] Verify controls across common aspect ratios
- [ ] Final crash, performance, license and package-size audit

## Acceptance rule
A task is complete only after implementation and relevant verification evidence are recorded. Planned or authored code is not described as device-tested until it has actually been tested on a device. No test APK is to be published before the production art gate passes.
