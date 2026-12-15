# KinemIQ CC0 animation acquisition

Source: [KinemIQ Free Game Animations v1.0](https://github.com/Kinemiq/free-game-animations/releases/tag/v1.0)

- Release archive: `KinemIQ_Free_Animations_CC0_GLB.zip`
- Pinned size: 2,224,141 bytes
- Pinned SHA-256: `64ca5ab4a92c9da079c5e88ca509391b0a58a24ccf2a1307b16e2f0fc6b23ffc`
- License: CC0 1.0; license file is downloaded and retained with the assets.
- Source description: 35 humanoid clips on a 66-bone skeleton.

The acquisition script parses the actual GLB JSON chunk and records the animation names/count found in the downloaded file. It does not infer a clip count from marketing copy. Only files containing actual animation clips are registered. The included mannequin is a motion carrier/reference only and is not accepted as the game's final player or NPC model.

After acquisition, import into Godot, compare skeleton rest pose and bone names with the approved player, retarget if needed, map the actual clip names in the AnimationPlayer bridge, and test transitions/root motion on device. Until then, these are acquired source clips, not integrated/verified gameplay animations.
