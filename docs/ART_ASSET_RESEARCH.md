# LEGACY CITY — production art asset research

Research snapshot: 2026-12-16. This is a shortlist and audit, not a claim that the assets have already been downloaded or integrated. Individual model files must still be inspected and approved before being copied into production_assets/.

## Best-fit sources to acquire and inspect

### 1. Poly Haven — primary source for realistic environment art
- Catalog: https://polyhaven.com/models
- API inventory: https://api.polyhaven.com/assets?type=models
- License: Poly Haven states that its assets are 100% free under CC0; its models are described as hyperreal, hand-crafted assets.
- Best use: realistic nature models, selected street/industrial props, vehicles where available, and high-resolution PBR surface materials/HDRIs.
- Limitations: its catalog is not a complete city-building kit; it has many more props/nature assets than architecture or vehicles. Do not assume it supplies a complete open-world city.
- Example high-detail tree: https://polyhaven.com/a/pine_tree_01 (CC0; 17 million source triangles, LODs, 1.31 GB source listing). This demonstrates the quality available but must not be shipped at full source size; select/decimate LODs and create mobile texture variants.
- Acquisition rule: select actual model IDs and the best available glTF/GLB quality tier, retain model page/author metadata, then generate LODs and mobile texture variants.

### 2. 3D Valley — strongest candidate for the player and city asset search
- Free character creator: https://3dvalley.com/tools/create/character-creator
- Rigged model catalog: https://3dvalley.com/3d-models/rigged
- General catalog: https://3dvalley.com/3d-models
- The character creator says it builds a real-looking person with body, face, hair and clothes, then exports the character rigged and animated. It uses MakeHuman open data for bodies/skins/hair/clothes (CC0) and Quaternius Universal Animation Library motions (CC0), and reports 84 animations plus facial mood/speech controls.
- The general catalog reports 15,034 CC0 models, including buildings, nature and transport. The rigged catalog reports 869 rigged models, 774 with animation clips, and filters for realistic/stylized/low-poly, humanoid and facial movement.
- Best use: create the player as a real human with a face and proper skeleton; search realistic buildings, trees, vehicles and props; export GLB and keep exact source/creator metadata.
- Limitations: creator output still needs visual review and Godot import tests. The library's own catalog descriptions/previews are not themselves CC0; use only individual model files and retain each original maker/license proof. Do not bulk-copy the catalog.

### 3. KinemIQ Free Game Animations — supplemental motion library
- Repository: https://github.com/Kinemiq/free-game-animations
- Release: https://github.com/Kinemiq/free-game-animations/releases/tag/v1.0
- License: CC0-1.0, according to its repository and release notes.
- Contents: 35 humanoid clips on one 66-bone skeleton, including idle, walk, run, sprint, crouch, jump, roll, punches, hit reactions, death, get-up, sit/stand, climb and pickup.
- Best use: retarget compatible clips onto the final approved player/NPC skeleton.
- Limitations: animation clips are not a replacement for a high-quality human mesh. The included mannequin must not become the final player character without visual approval.

### 4. Mint CC0 catalog — acquired realistic GLB candidate set
- Realistic humans: https://mint.gg/free-3d-models/collection/realistic-humans
- Realistic trees: https://mint.gg/free-3d-models/style/realistic/trees
- License claimed by catalog: CC0-1.0. The catalog reports realistic human/tree meshes with embedded PBR textures, generally around 18k–20k triangles.
- Best use: a curated 122-model acquisition set for vehicles, buildings, trees, plants, street props and construction equipment. Selected entries report approximately 18k–20k triangles and embedded texture maps.
- Limitations: Mint states its own catalog models are AI-generated. A realistic style label and triangle count do not prove in-game quality. Inspect each model, textures, proportions and mesh integrity. Do not use static human GLBs as the animated hero or NPCs.

## Acquired candidate batch
A pinned Mint catalog snapshot (`cd7040e9998ce6d682a93c91bccd8d8107c3dc7e`) was used to curate 122 specific GLBs: 24 vehicles, 27 buildings, 31 trees, 10 plants, 20 street props and 10 construction/industrial assets. Catalog-reported total: 307,697,748 bytes. The acquisition workflow downloads the exact files, verifies declared size and GLB signature, computes SHA-256, writes an index/manifest and commits the binaries into the project. This is a candidate batch, not a visual quality approval.

## Rejected as the main visual foundation

- https://github.com/Touhid-HZ/shooter-asset-library — useful CC0 archive, but its README explicitly describes its contents as optimized low-poly Kenney/Quaternius assets. This is not a suitable primary art direction for the requested grounded city look. It may be used only for invisible prototypes or selected background utility props after inspection.
- https://github.com/kayquer/kit-cidade-lowpoly — CC0 city kit, but it explicitly uses flat colors, no textures and a 1,500-triangle maximum per model. Rejected for hero buildings/vehicles/trees.
- https://sketchfab.com/3d-models/rigged-t-pose-human-male-w-50-face-blendshapes-cc7e4596bcd145208a6992c757854c07 — a rigged 54.7k-triangle human under CC BY, but its listing says it has only a diffuse color texture and would benefit from roughness/normal maps. Candidate for technical testing only, not approved as the final hero asset.

## Art direction and asset acceptance

The target is a coherent, grounded semi-realistic open-world city—not a mixture of cartoon kits. GTA: San Andreas is a visual quality reference only; no proprietary GTA model, map, texture, animation, logo, sound or other ripped content may be used.

Before approval, inspect each candidate in a neutral studio light and in the actual game camera:
- player face must have readable eyes, nose, mouth, ears, hair and proportionate body;
- trees must have real branch/leaf structure and a visible trunk, not a sphere canopy;
- vehicles must read as complete production models, not primitive boxes;
- buildings must have architectural detail and varied silhouettes, not plain cubes;
- texture maps, material response, normals, rig, animation, collision and LODs must be checked.

## Release gate

- At least 1 approved hero character, 5 distinct NPCs, 8 vehicles, 12 building assets, 10 vegetation assets, 20 environment props, 12 PBR materials and 25 animation clips.
- At least 300,000,000 bytes of real production source assets in the project; no duplicated formats, filler files or artificial padding.
- Final APK must be at least 250,000,000 bytes and pass Godot import/export and APK signature verification.
- Every asset needs an exact source URL, author, license proof, checksum and recorded visual approval.
- The GitHub Actions workflow stops before Android export while this gate is incomplete. A passing source build is not permission to publish a test APK until the final package-size check also passes.
