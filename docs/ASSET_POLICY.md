# Asset Sourcing and Licensing Policy

## Visual target
Aim for a grounded, detailed urban look while keeping the Android build within a measured memory and frame-time budget. High visual quality does not mean using maximum polygon counts or 4K textures everywhere.

## Current original procedural detail pass
The city blockout now adds procedural tinted facade windows, rooftop HVAC blocks, dashed road center markings, streetlight poles/heads, and sidewalk tree trunks/canopies. These are original primitive meshes batched with MultiMesh where practical. They improve silhouette and street readability but are still graybox art, not final photorealistic assets.

## Candidate sources to evaluate
- Poly Haven: photorealistic PBR materials, HDRIs, and selected models. Verify the license and source page for each downloaded asset.
- Quaternius: modular environment and character packs. Use suitable packs for blockout, background populations, or final content only where the art direction matches.
- Kenney: useful CC0 prototypes and secondary assets; do not mix visibly stylized assets into realistic hero scenes without a deliberate art-direction pass.
- Individually licensed vehicle and hero-character models: evaluate separately before acquisition or integration.

## Required asset-register fields
Every imported asset must record:
- Asset name and category
- Source URL
- Author / creator
- Exact license and proof URL
- Original filename and project path
- Modifications made
- Polygon / texture / material notes
- Rig, animation, collision, and LOD status
- Android import settings and validation status

## Rules
- Do not use extracted GTA or other proprietary game assets, maps, characters, logos, music, or dialogue.
- Do not assume that every asset on a marketplace has the same license.
- Do not commit paid assets, license keys, or credentials to a public repository.
- Prefer glTF/GLB for interoperable 3D asset exchange where practical.
- Create mobile texture variants and LODs; reserve the highest detail for nearby hero assets.
- Keep placeholders clearly labeled until replaced and verified.
