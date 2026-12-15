# Technical Architecture — First Playable Slice

## Engine and renderer
- Godot 4.x, GDScript, 3D.
- Mobile renderer / Vulkan is the initial target.
- Compatibility renderer remains a fallback after physical-device testing.
- No C# runtime dependency in the first Android prototype.

## Scene layout
- `scenes/main.tscn`: world root and procedural district creation.
- `scenes/player.tscn`: CharacterBody3D, capsule collision, separate humanoid visual child, camera pivot, spring arm and camera.
- `scenes/humanoid_visual.tscn` / `scripts/humanoid_visual.gd`: visual-only character host with an optional imported rigged `PackedScene` slot; uses the original low-poly procedural humanoid fallback when no imported scene is assigned.
- `scenes/mobile_hud.tscn`: touch controls for movement, jump and vehicle interaction.
- `scenes/vehicle.tscn`: player-controlled starter sedan graybox with bodywork, cabin, four tire/hub assemblies, bumpers, grille, mirrors, headlamps and tail lamps.
- `scenes/traffic_vehicle.tscn`: lightweight AI traffic car.
- `scenes/traffic_signal_controller.tscn`: signal controller and visible signal lamps.
- `scenes/pedestrian.tscn`: capsule pedestrian following a sidewalk route.
- `scripts/world.gd`: lighting, road grid, blockout buildings, player vehicle, traffic, pedestrians, mission manager, wanted manager, player and HUD spawn.
- `scripts/mission_manager.gd`: data-driven mission definitions, contact markers, NPC spawning, active objective, rewards, HUD and persistent mission progression.
- `scripts/wanted_manager.gd`: wanted level, incident cooldown, pursuit spawning, line-of-sight checks, escape timer and arrest handling.
- `scripts/police_unit.gd`: procedural graybox police cruiser with last-known-position pursuit, visibility checks and alternating emergency light meshes.
- `scripts/mission_giver.gd`: procedural mission-contact character, floating mission label and lightweight idle animation.
- `scripts/player.gd`: movement, jump, camera orbit, vehicle enter/exit, keyboard and touch input; turns the visual child toward travel direction.
- `scripts/vehicle.gd`: arcade driving, steering, acceleration, reverse, braking and collision-based crime reports.
- `scripts/traffic_vehicle.gd`: lane patrol, signal-aware braking and same-lane headway control.
- `scripts/traffic_signal_controller.gd`: timed north-south vehicle phases, all-red clearance and pedestrian walk phase.
- `scripts/pedestrian.gd`: sidewalk waypoint walking, player awareness, separation steering and optional signal-gated crossing.

## Player visual and animation
The player collider and movement remain on the root CharacterBody3D. A separate child scene builds an original human-shaped placeholder from low-poly capsules and spheres. The visual script derives a small animation state from speed and grounded state: idle, walk, run, jump, fall and landing recovery. Walk and run use different stride frequencies/amplitudes; arms counter-swing; the torso has subtle idle/run motion; the head leans slightly during running. The face has simple eyes and nose. The visual is hidden while driving. This remains a procedural prototype, not a rigged production character.

## Planned licensed character upgrade
The preferred next asset candidate is Quaternius Universal Base Characters (official page: https://quaternius.com/packs/universalbasecharacters), whose page describes six rigged humanoid bases, 20 hairstyles, average 13k triangles and CC0. The companion Universal Animation Library (https://quaternius.com/packs/universalanimationlibrary.html) describes 120+ humanoid clips and CC0. These are candidates only: neither archive has been downloaded, imported, or included in the repository. On acquisition, preserve the included license file, choose a glTF/GLB Godot-ready export, inspect skeleton scale/orientation, retarget locomotion clips, and profile skinning/material cost on Android before replacing the current fallback.

## Police and wanted system
The wanted manager is spawned with the world. The player sedan reports a pedestrian impact as a higher-severity incident and a traffic-vehicle impact as reckless driving when impact speed exceeds a threshold. Reports are rate-limited; wanted level is capped at five stars. One procedural police cruiser is spawned for lower alert levels and a second at three stars or above. Police use a physics ray query to check line of sight against world collision layer 1. When blocked or outside sight range, a cruiser pursues the player's last known position for a limited search interval instead of tracking the live position through walls. Red/blue emergency light meshes alternate while the cruiser is active. If a cruiser reaches arrest distance with direct sight, the player is returned to the starting station position and the alert is cleared. The prototype still lacks road graph navigation, actual siren audio, arrest animation, police dispatch, and advanced tactics.

## Mission framework and persistence
Mission definitions are data-driven and currently include courier delivery, a mechanic parts run and a city photo tour. Each definition supplies a stable ID, contact position, destination, reward, objective and marker colors. Three distinct procedural NPC mission givers are spawned at the contact positions. Their floating labels show AVAILABLE, JOB IN PROGRESS or THANK YOU based on mission state. Each character has a simple idle sway; these mission givers are static contacts, not walking AI. The player can accept the nearest available contact within interaction range; only one job may be active at once. Completing a job marks it completed and awards its reward once.

The local save is stored at `user://legacy_city_save.json`. Schema version 2 stores credits, the active mission ID and a dictionary of mission states. A migration path imports the earlier version-1 courier save. Missing or invalid data falls back to safe defaults. This is a local single-slot save; cloud sync, multiple profiles, save encryption and broader player/vehicle/world state are not implemented.

## Current prototype scope
The environment remains a procedural graybox. The player can walk and jump, enter/exit the starter sedan, and drive. Six lightweight traffic cars patrol two opposing lanes; eight capsule pedestrians walk along four sidewalk corridors. Traffic obeys a basic north-south signal and same-lane headway braking. One pedestrian uses a signal-gated crosswalk. Pedestrian reactions and police pursuit are lightweight prototypes, not a full navigation or law-enforcement simulation.

## Controls
- Desktop: WASD / arrow keys to move or drive, Space to jump on foot, E to enter/exit the player car, mouse to orbit camera, Escape to release the mouse, M to accept the nearest available mission.
- Android: lower-left directional buttons to walk/steer, lower-right jump button, ENTER / EXIT button near the player car, MISSION button to accept a nearby job; drag in the upper screen area to orbit the camera.

## Performance plan
- Keep the first slice to six traffic agents and eight pedestrians; add distance-based activation before scaling population.
- Add visibility ranges and LODs before expanding geometry density.
- Keep material count, physics bodies and draw calls under review.
- Profile sustained frame time, memory and thermal behavior on the actual target phone before raising population or visual settings.

## Verification status
The repository contains source files only. Godot editor/headless validation, NPC display checks, save migration/runtime tests, pursuit behavior and Android export have not yet been run in this environment. All new gameplay behavior remains unverified in-engine and on the target phone.


## Rigged character integration hook
The humanoid visual host now supports an optional imported character scene through its `rigged_character_scene` export. A valid Node3D scene is instanced beneath the existing visual root, so player collision, camera, movement, and vehicle visibility remain unchanged. If the property is empty or the instance is not a Node3D, the procedural fallback is built. The visual host can discover an AnimationPlayer under the imported scene or use an explicit NodePath, then map configured clip names for idle/walk/run/jump/fall/landing. It checks clip existence and falls back to the configured idle clip; actual clip names and skeleton compatibility still must be inspected before configuration. See [Rigged Player Character Integration](CHARACTER_ASSET_INTEGRATION.md) for the controlled import procedure and acceptance checklist.
