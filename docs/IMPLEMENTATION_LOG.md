# Implementation Log

## 2026-12-15 — Player motion-state and facial-detail pass
- Expanded the procedural humanoid animation logic into explicit idle, walk, run, jump, fall and landing-recovery states derived from player speed and floor state.
- Added separate walk/run stride tuning, counter-swinging arms, a subtle running torso bob, a slight forward head lean while running and a short landing recovery pose.
- Added simple eyes, shirt hem and belt details to improve character readability without adding external textures or dependencies.
- Kept the character visual-only; the player root, collider, camera and vehicle interaction remain unchanged.
- Registered Quaternius Universal Base Characters and Universal Animation Library as CC0 candidates with official source URLs. Neither pack has been downloaded or imported; candidate rows are explicitly marked as not included in the build.
- Verification: GitHub source commits completed. Godot is not installed in the current environment; parser, state transitions, mesh placement, visual appearance and Android performance are NOT verified.


## 2026-12-15 — Optional rigged-character scene hook
- Added an optional `PackedScene` export to the humanoid visual host. A valid imported Node3D character is instanced beneath the same visual root; when unset or invalid, the original procedural character is built as before.
- Kept the player root, collision capsule, camera, movement, and vehicle show/hide behavior unchanged.
- Added a controlled import and acceptance guide for the free Quaternius Standard character and animation packs, including license retention, archive inspection, skeleton/rest-pose checks, root-motion precautions, and Android validation.
- The official pack pages identify the candidate packs as CC0; neither archive has been acquired or bundled in this change. Animation playback is not configured because exact archive files and clip names have not been inspected.
- Verification: GitHub source commits completed. Godot is not installed in the current environment; parser, scene import, rig retargeting, animation playback, APK export, and device performance are NOT verified.
