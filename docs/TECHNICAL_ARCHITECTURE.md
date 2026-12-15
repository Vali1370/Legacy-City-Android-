# Technical Architecture — First Playable Slice

## Engine and renderer
- Godot 4.x, GDScript, 3D.
- Mobile renderer / Vulkan is the initial target.
- Compatibility renderer remains a fallback after physical-device testing.
- No C# runtime dependency in the first Android prototype.

## Scene layout
- `scenes/main.tscn`: world root and procedural district creation.
- `scenes/player.tscn`: CharacterBody3D, capsule collision, camera pivot, spring arm, camera.
- `scenes/mobile_hud.tscn`: touch controls for movement, jump and vehicle interaction.
- `scenes/vehicle.tscn`: player-controlled starter sedan graybox.
- `scenes/traffic_vehicle.tscn`: lightweight AI traffic car.
- `scenes/traffic_signal_controller.tscn`: signal controller and visible signal lamps.
- `scenes/pedestrian.tscn`: capsule pedestrian following a sidewalk route.
- `scripts/world.gd`: lighting, road grid, blockout buildings, player vehicle, traffic, pedestrians, mission manager, player and HUD spawn.
- `scripts/mission_manager.gd`: courier mission state machine, proximity acceptance, destination marker, completion, credits, HUD and persistent save/load.
- `scripts/player.gd`: movement, jump, camera orbit, vehicle enter/exit, keyboard and touch input.
- `scripts/vehicle.gd`: arcade driving, steering, acceleration, reverse and braking.
- `scripts/traffic_vehicle.gd`: lane patrol, signal-aware braking and same-lane headway control.
- `scripts/traffic_signal_controller.gd`: timed north-south vehicle phases, all-red clearance and pedestrian walk phase.
- `scripts/pedestrian.gd`: sidewalk waypoint walking plus optional signal-gated crosswalk behavior.

## Mission persistence
The first courier mission stores a small versioned JSON document at `user://legacy_city_save.json`. The save includes the save schema version, mission identifier, mission state and player credits. The manager writes after accepting and completing the mission, and loads before creating the mission UI and markers. Missing, malformed, incompatible or invalid fields fall back to safe defaults. This is currently a single-slot local save; encryption, cloud sync, multiple profiles, migration between future schema versions and broader world/player state are not implemented.

## Current prototype scope
The environment remains a procedural graybox. The courier mission requires approaching the contact marker, pressing MISSION (or M on desktop), reaching the drop-off marker and receiving 250 prototype credits. The player can walk and jump, enter/exit the starter sedan, and drive using movement controls. Six lightweight traffic cars patrol two opposing lanes; eight capsule pedestrians walk along four sidewalk corridors. Traffic obeys a basic north-south signal and same-lane headway braking. One pedestrian uses a signal-gated crosswalk. These are deterministic prototypes, not a full traffic or navigation simulation.

## Controls
- Desktop: WASD / arrow keys to move or drive, Space to jump on foot, E to enter/exit the player car, mouse to orbit camera, Escape to release the mouse, M to accept the courier mission near its contact.
- Android: lower-left directional buttons to walk/steer, lower-right jump button, ENTER / EXIT button near the player car, MISSION button near the contact; drag in the upper screen area to orbit the camera.

## Performance plan
- Keep the first slice to six traffic agents and eight pedestrians; add distance-based activation before scaling population.
- Add visibility ranges and LODs before expanding geometry density.
- Keep material count, physics bodies and draw calls under review.
- Profile sustained frame time, memory and thermal behavior on the actual target phone before raising population or visual settings.

## Verification status
The repository contains source files only. Godot editor/headless validation, save/load runtime tests and Android export have not yet been run in this environment. All new gameplay behavior remains unverified in-engine and on the target phone.
