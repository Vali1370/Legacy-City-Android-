extends SceneTree
## Structural audit only: reports rigs and animation clips without approving assets.
const MANIFEST_PATH := "res://production_assets/asset-manifest.json"
const AUDIT_CATEGORIES := ["player_character", "npc_characters", "animations"]

func _initialize() -> void:
	call_deferred("_audit")

func _audit() -> void:
	if not FileAccess.file_exists(MANIFEST_PATH):
		push_error("Rig audit: production asset manifest is missing.")
		quit(1)
		return
	var manifest = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if not manifest is Dictionary:
		push_error("Rig audit: production asset manifest is invalid.")
		quit(1)
		return
	var checked := 0
	var load_failures := 0
	for entry in manifest.get("assets", []):
		var category := str(entry.get("category", ""))
		if not AUDIT_CATEGORIES.has(category):
			continue
		checked += 1
		var path := str(entry.get("path", ""))
		var packed := ResourceLoader.load(path) as PackedScene
		if packed == null:
			push_error("RIG_AUDIT_LOAD_FAILURE | " + str(entry.get("name", path)) + " | " + path)
			load_failures += 1
			continue
		var instance := packed.instantiate()
		var skeletons: Array = []
		var players: Array = []
		_collect_rig_nodes(instance, skeletons, players)
		var clip_count := 0
		var track_count := 0
		var bone_count := 0
		for skeleton in skeletons:
			bone_count += skeleton.get_bone_count()
		for player in players:
			for animation_name in player.get_animation_list():
				var animation: Animation = player.get_animation(animation_name)
				if animation == null:
					continue
				clip_count += 1
				track_count += animation.get_track_count()
		print("RIG_AUDIT | ", category, " | ", entry.get("name", path),
			" | skeletons=", skeletons.size(),
			" | bones=", bone_count,
			" | animation_players=", players.size(),
			" | clips=", clip_count,
			" | tracks=", track_count)
		if category == "animations" and (skeletons.is_empty() or clip_count == 0):
			print("RIG_AUDIT_REVIEW_REQUIRED | Animation asset needs skeleton/clip inspection: ", path)
		if category in ["player_character", "npc_characters"] and skeletons.is_empty():
			print("RIG_AUDIT_REVIEW_REQUIRED | Character has no Skeleton3D node: ", path)
		instance.free()
	print("RIG STRUCTURE AUDIT COMPLETE | checked=", checked, " | load_failures=", load_failures)
	print("This audit reports structure only; it does not retarget, visually approve, or mark assets game-ready.")
	quit(1 if load_failures > 0 else 0)

func _collect_rig_nodes(node: Node, skeletons: Array, players: Array) -> void:
	if node is Skeleton3D:
		skeletons.append(node)
	if node is AnimationPlayer:
		players.append(node)
	for child in node.get_children():
		_collect_rig_nodes(child, skeletons, players)
