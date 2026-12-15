# Rigged Player Character Integration

## Current decision

The existing `scenes/humanoid_visual.tscn` remains the guaranteed fallback. Its root script now exposes an optional `rigged_character_scene` (`PackedScene`) export. When a valid imported `Node3D` scene is assigned, it is instanced under the same visual root; otherwise the original procedural human is built. The player root, capsule collider, camera, movement, and vehicle visibility contract are unchanged.

## Approved free candidates

- **Quaternius Universal Base Characters** — official page: https://quaternius.com/packs/universalbasecharacters and download page: https://quaternius.itch.io/universal-base-characters
- **Quaternius Universal Animation Library** — official page: https://quaternius.com/packs/universalanimationlibrary.html and download page: https://quaternius.itch.io/universal-animation-library

The publishers identify these packs as CC0 1.0 and permit personal, educational, and commercial use. The character pack describes six humanoid bases, a retarget-friendly humanoid rig, and an average of about 13k triangles. The animation pack describes 120+ clips. The free Standard archives are available; paid Source editions are not required for this integration.

**Acquisition status:** not downloaded or bundled by this repository change. Re-check the actual included license text and filenames in each archive before importing. Keep the original license text with the assets.

## Import procedure (after obtaining the Standard archives)

1. Extract the Standard character archive and inspect its folder tree. Select one complete humanoid model in a Godot-compatible glTF/GLB export; do not assume a filename or folder path before inspecting the archive.
2. Copy the model and every referenced texture/binary dependency into `assets/characters/quaternius_base/`, preserving the original subfolder structure where practical. Copy the included license file into the same asset folder.
3. Open the project in Godot 4 and let the importer finish. Inspect the imported scene for Y-up orientation, forward axis, foot/root origin, height, skeleton hierarchy, skin weights, material count, and texture dimensions.
4. In `scenes/humanoid_visual.tscn`, assign the imported scene to the root script's `rigged_character_scene` property. The player collider and movement remain independent of the render mesh.
5. Extract the Standard animation archive separately. Inspect its actual exported Godot/glTF files and animation names. Do not rename clips blindly and do not assume the character and animation skeletons match exactly.
6. Retarget only after confirming bone names/rest pose. Prefer in-place locomotion clips for this controller; root-motion clips must not move the visual independently of the CharacterBody3D root.
7. The visual host can discover an AnimationPlayer recursively under the imported scene, or use the optional `animation_player_path` override. Assign the actual clip names in the exported `idle_animation`, `walk_animation`, `run_animation`, `jump_animation`, `fall_animation`, and `landing_animation` fields. Empty names are intentionally ignored; missing state clips fall back to the configured idle clip. The host crossfades only when the requested animation changes.
8. Add an AnimationTree state machine only if the imported pack requires it; the current bridge intentionally uses AnimationPlayer and does not assume clip names or create retargeted clips automatically.
9. Test enter/exit vehicle visibility, camera framing, foot placement, transitions, Android GPU skinning cost, memory, and sustained frame time on the target phone. Keep the procedural fallback available until all checks pass.

## Acceptance checklist

- [ ] Standard archive and embedded CC0 license retained
- [ ] Archive checksum and source/version recorded
- [ ] Imported model opens in Godot without missing dependencies
- [ ] Skeleton and rest pose inspected
- [ ] Character height and feet align with the existing player capsule
- [ ] Idle/walk/run/jump/fall/landing clips mapped and transitions inspected
- [ ] Root motion disabled or intentionally reconciled with player physics
- [ ] Vehicle enter/exit hides both character visuals
- [ ] Android visual/performance smoke test completed

## Verification boundary

This repository change only adds the optional-scene integration hook and import instructions. No archive has been downloaded, no rigged model or animation has been added, and Godot is not installed in the current authoring environment. Import, animation playback, parser validation, APK export, and physical-device performance remain unverified.


## Animation bridge added
The visual host exposes editable clip-name fields for idle, walk, run, jump, fall, and landing. It locates an AnimationPlayer recursively beneath the imported scene by default; an explicit relative NodePath can override discovery. The bridge checks `has_animation()` before playback, uses the configured idle clip as a safe fallback for missing state clips, and blends only when the target clip changes. Empty clip names remain disabled. This is a generic bridge, not proof that any external animation pack has been retargeted or imported.
