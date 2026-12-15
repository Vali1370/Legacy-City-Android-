# Implementation Log

## 2026-12-15 — Persistent mission progress and credits
- Added a version-1 JSON save at `user://legacy_city_save.json`.
- Mission acceptance and successful completion now persist immediately; credits are restored on startup.
- Added validation for JSON shape, save version, mission ID, mission state and numeric credits. Missing, unreadable, malformed or unsupported saves fall back to a new-game state with a warning.
- Mission markers now synchronize with the restored state, so an active delivery resumes with its destination marker and a completed delivery does not pay out again.
- Verification: source committed to GitHub. Godot is not installed in the current execution environment, so GDScript parsing, save/load behavior, filesystem permissions, scene integration and Android storage behavior are NOT verified.

## 2026-12-15 — First playable mission prototype
- Added a courier mission state machine with proximity-based acceptance, active objective, destination marker, completion radius and 250-credit reward.
- Added a mission HUD panel with objective distance and a mobile MISSION button; desktop can use M.
- Registered the player in a group so the mission manager can locate the active character.
- Verification: source committed to GitHub. Godot editor and physical-device validation are pending.

## 2026-12-15 — Signalized pedestrian crossing prototype
- Added a pedestrian-walk phase after vehicle yellow and all-red clearance, followed by an all-red clearance before traffic resumes.
- Added a pedestrian signal lamp, crosswalk markings and one pedestrian agent that waits for the walk phase before crossing.
- Verification: source committed to GitHub. Godot is not installed in the current environment; parsing, scene import, timing, pedestrian movement and vehicle/pedestrian safety are NOT verified.

## 2026-12-15 — Traffic signal and headway prototype
- Added a reusable signal controller scene with a timed green/yellow/all-red cycle and visible signal lamps at the central junction.
- Updated traffic cars to brake for the red/all-red phase before the stop line and resume on green.
- Added simple same-lane headway braking to reduce rear-end overlap between prototype traffic agents.
- Verification: source committed to GitHub. Godot is not installed in the current environment; parsing, scene import, timing, braking behavior and Android performance are NOT verified. This is a one-axis prototype, not a complete traffic simulation.

## 2026-12-15 — Traffic and pedestrian prototype
- Added a reusable traffic car scene and lightweight lane patrol controller.
- Spawned six traffic cars in two opposing lanes along the central north-south road.
- Added a pedestrian capsule scene with waypoint-based walking and endpoint turnaround.
- Spawned eight pedestrians along four sidewalk corridors.
- Verification: source committed to GitHub. Godot is not installed in the current environment; parsing, scene import, collision behavior, gameplay and Android export are NOT verified.

## 2026-12-15 — Vehicle interaction prototype
- Added a drivable starter sedan graybox with CharacterBody3D collision and a lightweight arcade controller.
- Added player enter/exit interaction (desktop E and on-screen ENTER / EXIT button).
- Reused movement controls for throttle, reverse and steering; player camera remains attached to the player anchor while driving.
- Spawned the vehicle beside the initial player start position.
- Verification: source committed to GitHub. Godot is not installed in the current environment; parsing, scene import, gameplay and Android export are NOT verified.
