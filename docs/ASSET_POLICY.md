# Asset Sourcing and Licensing Policy

## Visual target
The visual target is a coherent, grounded semi-realistic open-world city comparable in readability and environmental richness to classic console-era open-world games, while using original and properly licensed assets. Primitive cubes, capsule people, sphere-canopy trees and visibly mismatched cartoon packs are not acceptable as final art.

## Current placeholder status
The current city blockout, player, cars, pedestrians and trees are procedural primitive placeholders. They are useful only for gameplay-system development and are not visual quality assets. The previous 26.8 MB debug APK was a graybox technical build, not a visual acceptance build.

## Research and candidate sources
See [ART_ASSET_RESEARCH.md](ART_ASSET_RESEARCH.md) for the dated research shortlist and rejected low-poly sources.
- Poly Haven: primary candidate for hand-crafted, hyperreal CC0 models, nature, props, PBR materials and HDRIs.
- 3D Valley: candidate catalog for individual realistic, rigged and animated CC0 models; verify each original model page.
- KinemIQ Free Game Animations: CC0 motion clips for retargeting after a final skeleton is selected.
- Mint: selective static background candidates only; static posed characters are not suitable as the animated player.
- Sketchfab: evaluate individual downloadable models only; confirm exact license and attribution requirements per model.

## Required asset-register fields
Every imported asset must record:
- Asset name and category
- Source URL and original author
- Exact license and license-proof URL
- Original filename and project path
- SHA-256 checksum
- Modifications made
- Polygon / texture / material notes
- Rig, animation, collision, and LOD status
- Visual-review and Godot-import validation status

## Acquired candidate set
The dedicated workflow downloads 122 selected Mint GLB files into `assets/production/mint/`, checks catalog metadata, file length and GLB signature, calculates SHA-256 hashes, and commits the binaries into the repository. A separate review gallery (`scenes/production_asset_gallery.tscn`) allows inspection before the models are substituted into gameplay.

## Rules
- Do not use extracted GTA or other proprietary game assets, maps, characters, logos, music, or dialogue.
- Do not assume that every asset on a marketplace has the same license.
- Do not commit paid assets, license keys, or credentials to a public repository.
- Prefer glTF/GLB for interoperable 3D asset exchange where practical.
- Create mobile texture variants and LODs; reserve the highest detail for nearby hero assets.
- Keep placeholders clearly labeled until replaced and verified.
- Never add files merely to inflate package size. The size target must come from genuine models, textures, animations and authored game content.

## Release gate
The Android export workflow is blocked until the production asset manifest is complete and every required asset exists, its checksum and license are verified, and its visual-review flag is approved. The source asset payload must be at least 300,000,000 bytes, and the final APK must be at least 250,000,000 bytes. A smaller package is rejected rather than padded.
