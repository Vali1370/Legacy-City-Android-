# Development Roadmap

## Phase 0 — Project foundation
- [x] Connect the GitHub repository
- [x] Record the Android target and rendering strategy
- [x] Define the first vertical-slice acceptance criteria
- [x] Add Godot 4 project configuration and main scene
- [ ] Verify the project opens and runs in the Godot editor (pending CI result)
- [x] Add a pinned Godot 4.4.1 Android CI workflow and arm64 debug export preset (workflow execution pending)

## Phase 1 — Playable vertical slice
- [ ] One small, optimized city district with streaming boundaries
- [x] Third-person character controller and camera (source committed; runtime verification pending)
- [ ] Touch UI with multi-touch movement, camera, and action controls (basic buttons committed; multi-touch verification pending)
- [x] One drivable vehicle with enter/exit interaction (source committed; runtime verification pending)
- [x] Basic traffic and pedestrian agents (source committed; runtime verification pending)
- [x] First courier mission with accept interaction, destination marker, completion and credits reward (source committed; runtime verification pending)
- [x] Versioned JSON save/load for mission states and credits, including migration from save version 1 (source committed; runtime verification pending)
- [x] Three visible procedural mission-giver NPCs with mission-state labels and idle animation (source committed; runtime verification pending)
- [ ] Save/load for player position, vehicle state and broader world progress

## Phase 2 — Core open-world systems
- [ ] District streaming and spawn/despawn rules
- [x] Basic north-south traffic signal cycle and same-lane headway braking (source committed; runtime verification pending)
- [ ] Full intersection phases, cross-traffic routing and robust obstacle avoidance
- [x] Basic pedestrian walk phase and signal-gated crossing prototype (source committed; runtime verification pending)
- [x] Pedestrian player-awareness, close-range yielding, endpoint pauses and lightweight crowd separation (source committed; runtime verification pending)
- [ ] Navigation around static obstacles, pedestrian schedules and richer reactions
- [x] Basic wanted-level and police pursuit prototype (source committed; runtime verification pending)
- [x] Police line-of-sight, last-known-position search, emergency light animation and proximity arrest prototype (source committed; runtime verification pending)
- [ ] Police road graph navigation, audio siren, arrest animation and advanced pursuit tactics
- [ ] Combat and interaction systems
- [x] Data-driven mission board with three mission contacts, distinct objectives/rewards, one active job at a time and persistent progression (source committed; runtime verification pending)
- [ ] Map, pause, settings, and accessibility UI

## Phase 3 — Environment art and optimization
- [x] Add procedural facade windows, rooftop equipment, road markings, streetlights and sidewalk trees using batched geometry (source committed; runtime verification pending)
- [x] Add ground-floor storefront glass, doors, sign panels and awnings with MultiMesh batching (source committed; runtime verification pending)
- [x] Add an original procedural humanoid player placeholder with scripted gait and basic motion states (source committed; runtime verification pending)
- [x] Add optional rigged-character PackedScene hook, procedural fallback, configurable AnimationPlayer clip bridge, and licensed-asset import checklist (source committed; no external model imported yet)
- [ ] Acquire and import a licensed rigged player character and retarget locomotion animations
- [ ] Replace primitive architecture with modular licensed building kits
- [ ] Add PBR material variation, storefronts, signage and street furniture
- [ ] Replace hero vehicle with a quality licensed/original asset
- [ ] LOD/HLOD and occlusion-culling passes
- [ ] Texture, mesh, shader, audio, and memory budgets
- [ ] Thermal and sustained-performance profiling on target hardware

## Phase 4 — Android release candidate
- [x] Add reproducible CI configuration for Godot Android debug APK export (first successful run pending)
- [ ] Confirm Godot import and Android APK export through a successful GitHub Actions run
- [ ] Install and smoke-test on physical Android devices
- [ ] Test pause/resume, app backgrounding, storage, and save recovery
- [ ] Verify controls across common aspect ratios
- [ ] Final crash, performance, and package-size audit

## Acceptance rule
A task is complete only after its implementation and relevant verification evidence are recorded. Planned or authored code is not described as device-tested until it has actually been tested on a device.
