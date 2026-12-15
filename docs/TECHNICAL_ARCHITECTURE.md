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
- `scenes/vehicle.tscn`: starter sedan graybox with collision and drive controller.
- `scripts/world.gd`: lighting, ground, road grid, blockout buildings, vehicle, player and HUD spawn.
- `scripts/player.gd`: movement, jump, camera orbit, vehicle enter/exit, keyboard and touch input.
- `scripts/vehicle.gd`: arcade driving, steering, acceleration, reverse and braking.

## Current prototype scope
The current environment is a procedural graybox. The player can walk and jump, approach the starter sedan, enter/exit it, and drive using the movement controls. Vehicle handling is an early arcade prototype; it has no suspension, wheel physics, damage, traffic AI, or vehicle camera yet. It is not the final art pass and does not yet include pedestrians, missions, combat, police AI, persistence, or district streaming.

## Controls
- Desktop: WASD / arrow keys to move or drive, Space to jump on foot, E to enter/exit the nearby car, mouse to orbit camera, Escape to release the mouse.
- Android: lower-left directional buttons to walk/steer, lower-right jump button, ENTER / EXIT button near a car; drag in the upper screen area to orbit the camera.

## Performance plan
- Begin with a compact district and conservative shadow distance.
- Add visibility ranges and LODs before expanding geometry density.
- Keep material count and draw calls under review.
- Use texture compression and Android import presets once production assets are added.
- Profile sustained frame time, memory and thermal behavior on the actual target phone before raising visual settings.

## Verification status
The repository contains source files only. Godot editor/headless validation and Android export have not yet been run in this environment. Vehicle behavior is implemented in source but remains unverified in-engine and on the target phone.
