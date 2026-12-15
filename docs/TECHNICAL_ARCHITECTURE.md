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
- `scenes/traffic_signal_controller.tscn`: two-phase signal controller and visible signal lamps.
- `scenes/pedestrian.tscn`: capsule pedestrian following a sidewalk route.
- `scripts/world.gd`: lighting, road grid, blockout buildings, player vehicle, traffic, pedestrians, mission manager, player and HUD spawn.\n- `scripts/mission_manager.gd`: first courier mission state machine, proximity acceptance, destination marker, completion radius, credits reward and objective HUD.
- `scripts/player.gd`: movement, jump, camera orbit, vehicle enter/exit, keyboard and touch input.
- `scripts/vehicle.gd`: arcade driving, steering, acceleration, reverse and braking.
- `scripts/traffic_vehicle.gd`: lane patrol, signal-aware braking and same-lane headway control.
- `scripts/traffic_signal_controller.gd`: timed north-south vehicle phases, all-red clearance and pedestrian walk phase with visible lamps.
- `scripts/pedestrian.gd`: sidewalk waypoint walking plus optional signal-gated crosswalk behavior.

## Current prototype scope
The environment is still a procedural graybox. A first courier mission is now authored: approach the contact marker, press MISSION (or M on desktop), reach the drop-off marker and receive 250 prototype credits. Mission state and credits are currently session-only and are not saved. The player can walk and jump, enter/exit the starter sedan, and drive using the movement controls. Six lightweight traffic cars patrol two opposing lanes on the main north-south road. Eight capsule pedestrians walk back and forth along four sidewalk corridors. These are deterministic prototype agents, not a full traffic simulation or navigation system: traffic cars now obey a simple north-south signal at the central junction and brake when a same-lane vehicle is too close. This is not yet a full four-way intersection: east-west traffic, pedestrian crossing signals, general obstacle avoidance, player reactions and route rerouting remain absent.

## Controls
- Desktop: WASD / arrow keys to move or drive, Space to jump on foot, E to enter/exit the player car, mouse to orbit camera, Escape to release the mouse.
- Android: lower-left directional buttons to walk/steer, lower-right jump button, ENTER / EXIT button near the player car; drag in the upper screen area to orbit the camera.

## Performance plan
- Keep the first slice to six traffic agents and eight pedestrians; add distance-based activation before scaling population.
- Add visibility ranges and LODs before expanding geometry density.
- Keep material count, physics bodies and draw calls under review.
- Profile sustained frame time, memory and thermal behavior on the actual target phone before raising population or visual settings.

## Verification status
The repository contains source files only. Godot editor/headless validation and Android export have not yet been run in this environment. Traffic and pedestrian behavior is implemented in source but remains unverified in-engine and on the target phone.
