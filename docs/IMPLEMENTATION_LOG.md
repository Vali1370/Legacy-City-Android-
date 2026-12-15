# Implementation Log

## 2026-12-15 — Godot Android CI foundation
- Added a committed Android export preset targeting arm64-v8a with a debug APK output path and a unique application identifier.
- Added a GitHub Actions workflow pinned to Godot 4.4.1. It installs Java 17 and Android SDK/NDK dependencies, downloads the matching Godot editor and Android export templates, configures editor SDK paths, runs a headless editor import, exports a debug APK, and uploads it as a 14-day workflow artifact.
- Updated .gitignore so export_presets.cfg is versioned; build output and generated Godot cache remain ignored.
- The workflow is triggered by pushes and pull requests to main and can also be started manually from the Actions tab.
- The APK is a debug/testing artifact, not a signed release package. No signing secret or paid service is required for this debug pipeline.
- Verification: GitHub file commits completed. The Actions workflow has not yet been observed completing; Godot import, Android export, APK installation, and physical-device behavior remain unverified.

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

## 2026-12-15 — Configurable rigged animation bridge
- Added exported clip-name fields for idle, walk, run, jump, fall, and landing, plus a configurable blend time.
- Added recursive AnimationPlayer discovery under the optional imported character scene, with an explicit relative NodePath override.
- Added guarded clip lookup and an idle fallback for missing state clips; empty clip names are ignored. Playback changes only when the target clip changes.
- Preserved the procedural animation path when no rigged character scene is assigned. No external clip names or skeleton mapping were assumed.
- Verification: GitHub source commits completed. Godot is not installed in the current environment; parser, imported AnimationPlayer discovery, clip playback, retargeting, and Android performance are NOT verified.
