# Production game assets

This folder is reserved for approved, redistributable game assets. The game must not ship the old primitive/capsule placeholder art as its visual baseline.

## Import rules

1. Download the original asset from its creator's page or official release.
2. Inspect the actual asset in Blender or Godot; a catalog label or thumbnail is not visual approval.
3. Confirm the license on the exact asset page and retain the original license/credit text.
4. Convert/import to Godot-compatible GLB/GLTF where practical. Keep original source files outside the runtime folder if they are not needed in the APK.
5. Add an entry to asset-manifest.json with SHA-256, author, source, license proof, polygon count, texture resolution, and approval flags.
6. Use LODs, sensible collision meshes, and 2K/4K texture tiers; do not inflate the package with duplicate formats or arbitrary filler.

## Quality target

- Player: recognizable face, eyes, hair, hands, detailed clothing, proper humanoid skeleton and working locomotion animations; target 30k+ triangles and 4K hero textures where the source supports it.
- NPCs: visibly distinct human silhouettes, heads/faces and clothing; no capsule/sphere people.
- Vehicles: complete exterior geometry, wheels, windows, lights, interior detail visible from gameplay camera, PBR materials and LODs.
- City: modular but detailed architecture with windows, doors, balconies, roof equipment, signage, road furniture and collision.
- Vegetation: identifiable trunk, branches and leaf clusters; avoid sphere-canopy trees. Include several species and size variants.
- Materials: physically based asphalt, concrete, brick, glass, metal, painted surfaces, soil and foliage.
- Animations: locomotion, turning, starts/stops, jump/fall, interaction and combat as required.

The asset gate in scripts/validate_production_assets.py blocks Android export until all category counts, provenance, visual approvals, checksums and source-size requirements are satisfied. The finished APK must independently be at least 250,000,000 bytes. No fake padding is allowed.
