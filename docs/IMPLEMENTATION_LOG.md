# Implementation Log

## 2026-12-15 — Starter sedan visual-detail pass
- Expanded the player sedan graybox with a distinct hood and trunk, front/rear bumpers, grille, side mirrors, four low-poly tire meshes and metallic hub caps.
- Added separate emissive headlamp and tail-lamp meshes for better vehicle readability.
- Kept the existing CharacterBody3D collision shape and arcade driving script unchanged; new parts are visual children only.
- Updated the technical architecture and asset register. This remains a procedural placeholder, not a production vehicle model.
- Verification: GitHub source commits completed. Godot is not installed in the current environment; TSCN import, wheel orientation, visual alignment, collision clearance and Android rendering are NOT verified.


## 2026-12-15 — Procedural storefront facade pass
- Added ground-floor storefront detail to the generated building blocks: paired glass display panels, centered entrance doors, signboard panels and projecting awnings on all four building elevations.
- Batched repeated storefront geometry into separate MultiMesh groups for glass, doors, sign panels and awnings.
- Kept storefronts as non-colliding visual detail; the building shell remains responsible for collision.
- Updated the asset register and roadmap. Storefront geometry is an original graybox placeholder; no readable shop names, logos, or third-party marks are used.
- Verification: GitHub source commits completed. Godot is not installed in the current environment; parser, placement, visual overlap, rendering and Android performance are NOT verified.


## 2026-12-15 — Procedural city visual-detail pass
- Added instanced facade windows to all generated building shells, with separate transforms for front/back and side elevations.
- Added simple rooftop HVAC blocks to taller buildings.
- Added dashed center markings on the main north-south and east-west roads.
- Added repeated streetlight poles and lamp heads along the main road corridors.
- Added sidewalk tree trunks and canopies as batched meshes.
- Used MultiMesh batches for repeated geometry to reduce per-object scene-node and draw-call overhead compared with one MeshInstance3D per detail.
- Updated the asset register to identify these original procedural placeholders and their unverified status.
- Scope note: this is a visual graybox improvement, not final realistic art. No external models or textures were downloaded.
- Verification: GitHub source commits completed. Godot is not installed in the current environment; GDScript parsing, visual placement, MultiMesh transforms, occlusion, frame time and Android performance are NOT verified.

## 2026-12-15 — Police visibility, emergency lights and arrest prototype
- Corrected police unit instantiation to use CharacterBody3D, matching the police controller's base class.
- Added physics ray-query line-of-sight checks against world collision layer 1 and a configurable sight range.
- Police now pursue the last known player position while sight is blocked, then stop searching after a bounded interval.
- Added alternating red/blue emissive emergency light meshes.
- Added proximity arrest when a police unit reaches the player with direct sight; the player and active vehicle are returned to the starting station position and the alert is cleared.
- Scope note: direct steering is still not road/path navigation; there is no siren audio, arrest animation, dispatch system or advanced police tactics.
- Verification: GitHub source commits completed. Godot is not installed in the current environment; GDScript parsing, ray-query behavior, collision layers, arrest state, visual animation and Android performance are NOT verified.

## 2026-12-15 — Wanted level and police pursuit prototype
- Added a wanted manager with a five-star alert level, incident cooldown, status HUD and escape timer.
- Added collision-based incident reporting from the player sedan: pedestrian impacts at sufficient speed raise a higher alert; traffic-vehicle impacts register reckless driving.
- Added a procedural graybox police cruiser that steers toward the player's live position. A second cruiser is spawned at higher alert levels.
- The player escapes when all spawned police units remain beyond the escape radius for the configured duration; units are then removed and the alert is cleared.
- Scope note: no line-of-sight, navigation around buildings, arrest, siren audio, flashing light animation or advanced tactics yet.
- Verification: GitHub source commits completed. Godot is not installed in the current environment; GDScript parsing, collision-layer interactions, pursuit stability, UI layout and Android performance are NOT verified.

## 2026-12-15 — Reactive pedestrian behavior prototype
- Upgraded the generic pedestrian agents with player awareness: they pause at close range and turn toward the player, then resume their route when the player moves away.
- Added lightweight separation steering between pedestrians to reduce crowd overlap, plus short pauses and direction changes at route endpoints.
- Kept the signal-gated crosswalk behavior and vertical movement/gravity handling.
- Assigned pedestrians to a dedicated collision layer while retaining collision checks against the world and other pedestrians.
- Scope note: this is a lightweight steering prototype, not full navigation. Static obstacle pathfinding, schedules, animation blending, and advanced crowd avoidance remain future work.
- Verification: GitHub source commits completed. Godot is not installed in the current environment; GDScript parsing, collision behavior, steering stability, scene integration and Android performance are NOT verified.

## 2026-12-15 — Procedural mission-giver NPCs
- Added `scripts/mission_giver.gd`, which builds a lightweight character from primitive 3D meshes (torso, head, arms and legs) and displays a billboard Label3D above the character.
- Spawned one distinct contact NPC for each of the three mission definitions. Outfit colors match the mission contact marker.
- Added idle sway and label states for MISSION AVAILABLE, JOB IN PROGRESS and THANK YOU.
- Moved the contacts onto sidewalk/corner positions in the graybox layout.
- Mission acceptance remains distance-gated and uses the existing MISSION touch action / M keyboard action.
- Scope note: these are static mission contacts with a simple idle animation, not full walking AI.
- Verification: GitHub source commits completed. Godot is not installed in the current environment; GDScript parsing, Label3D rendering, scene integration, interaction distances, animation and Android performance are NOT verified.

## 2026-12-15 — Multi-mission board and save migration
- Replaced the single-job state machine with a data-driven mission list: courier delivery (250 credits), mechanic parts run (400 credits), and city photo tour (350 credits).
- Added three distinct contact markers and one destination marker for the currently active mission.
- MISSION / M accepts the nearest available contact when the player is within interaction range. Only one job may be active at a time; completed missions cannot be repeated or paid twice.
- Expanded the HUD with mission title, objective distance, total credits and each job's AVAILABLE / ACTIVE / COMPLETED status.
- Upgraded local save data to version 2, storing all mission states, active mission ID and credits. Added migration from the previous version-1 courier save.
- Verification: source committed; runtime validation is pending.

## 2026-12-15 — Persistent mission progress and credits
- Added a version-1 JSON save at `user://legacy_city_save.json`.
- Mission acceptance and successful completion persist immediately; credits are restored on startup.
- Added validation for JSON shape, save version, mission ID, mission state and numeric credits. Missing, unreadable, malformed or unsupported saves fall back to a new-game state with a warning.
- Verification: source committed; runtime validation is pending.

## 2026-12-15 — First playable mission prototype
- Added a courier mission state machine with proximity-based acceptance, active objective, destination marker, completion radius and 250-credit reward.
- Added a mission HUD panel with a mobile MISSION button; desktop can use M.
- Registered the player in a group so the mission manager can locate the active character.
- Verification: source committed; Godot editor and physical-device validation are pending.

## 2026-12-15 — Signalized pedestrian crossing prototype
- Added a pedestrian-walk phase after vehicle yellow and all-red clearance, followed by an all-red clearance before traffic resumes.
- Added a pedestrian signal lamp, crosswalk markings and one pedestrian agent that waits for the walk phase before crossing.
- Verification: engine parsing, scene import, timing, pedestrian movement and vehicle/pedestrian safety are NOT verified.

## 2026-12-15 — Traffic signal and headway prototype
- Added a reusable signal controller scene with a timed green/yellow/all-red cycle and visible signal lamps at the central junction.
- Updated traffic cars to brake for the red/all-red phase before the stop line and resume on green.
- Added simple same-lane headway braking to reduce rear-end overlap between prototype traffic agents.
- Verification: one-axis prototype; engine/runtime validation is pending.

## 2026-12-15 — Traffic and pedestrian prototype
- Added a reusable traffic car scene and lightweight lane patrol controller.
- Spawned six traffic cars in two opposing lanes along the central north-south road.
- Added a pedestrian capsule scene with waypoint-based walking and endpoint turnaround.
- Spawned eight pedestrians along four sidewalk corridors.
- Verification: engine/runtime validation and Android export are pending.

## 2026-12-15 — Vehicle interaction prototype
- Added a drivable starter sedan graybox with CharacterBody3D collision and a lightweight arcade controller.
- Added player enter/exit interaction (desktop E and on-screen ENTER / EXIT button).
- Reused movement controls for throttle, reverse and steering; player camera remains attached to the player anchor while driving.
- Spawned the vehicle beside the initial player start position.
- Verification: engine/runtime validation and Android export are pending.
