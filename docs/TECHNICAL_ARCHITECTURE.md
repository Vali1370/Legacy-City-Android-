# Technical Architecture — First Playable Slice

## Engine and renderer
- Godot 4.x, GDScript, 3D.
- Mobile renderer / Vulkan is the initial target.
- Compatibility renderer remains a fallback after physical-device testing.
- No C# runtime dependency in the first Android prototype.

## Scene layout
- `scenes/main.tscn`: world root and procedural district creation.
- `scenes/player.tscn`: CharacterBody3D, capsule collision, camera pivot, spring arm, camera.
- `scenes/mobile_hud.tscn`: touch controls for movement and jump.
- `scripts/world.gd`: lighting, ground, road grid, blockout buildings, player and HUD spawn.
- `scripts/player.gd`: movement, jump, camera orbit, keyboard and touch input.
- `scripts/mobile_hud.gd`: on-screen action buttons.

## Current prototype scope
The current environment is a procedural graybox. It is intended to validate scale, collision, camera, basic movement and touch layout. It is not the final art pass and does not yet include vehicles, traffic, pedestrians, missions, combat, police AI, persistence, or district streaming.

## Controls
- Desktop: WASD / arrow keys to move, Space to jump, mouse to orbit camera, Escape to release the mouse.
- Android: lower-left directional buttons and lower-right jump button; drag in the upper screen area to orbit the camera.

## Performance plan
- Begin with a compact district and conservative shadow distance.
- Add visibility ranges and LODs before expanding geometry density.
- Keep material count and draw calls under review.
- Use texture compression and Android import presets once production assets are added.
- Profile sustained frame time, memory and thermal behavior on the actual target phone before raising visual settings.

## Verification status
The repository contains source files only. Godot editor/headless validation and Android export have not yet been run in this environment.
