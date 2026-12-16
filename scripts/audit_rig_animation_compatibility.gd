extends SceneTree
## Rig safety audit. Unrigged NPC candidates are quarantined and never approved.
const MANIFEST_PATH := "res://production_assets/asset-manifest.json"
const AUDIT_CATEGORIES := ["player_character", "npc_characters", "animations"]
const MIN_HUMANOID_BONES := 20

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
	var rejected_player_rigs := 0
	var quarantined_npcs := 0
	for entry in manifest.get("assets", []):
		var category := str(entry.get("category", ""))
		if not AUDIT_CATEGORIES.has(category):
			continue

		var path := str(entry.get("path", ""))
		var asset_name := str(entry.get("name", path))
		if category == "npc_characters" and not bool(entry.get("rigged", false)):
			quarantined_npcs += 1
			print("RIG_QUARANTINED | ", asset_name, " | unrigged NPC candidate excluded from runtime: ", path)
			continue

		checked += 1
		var packed := ResourceLoader.load(path) as PackedScene
		if packed == null:
			push_error("RIG_AUDIT_LOAD_FAILURE | " + asset_name + " | " + path)
			load_failures += 1
			if category == "player_character":
				rejected_player_rigs += 1
			continue

		var instance := packed.instantiate()
		var skeletons: Array = []
		var players: Array = []
		_collect_rig_nodes(instance, skeletons, players)
		var bone_count := 0
		for skeleton in skeletons:
			bone_count = maxi(bone_count, skeleton.get_bone_count())
		var clip_count := 0
		var track_count := 0
		for player in players:
			for animation_name in player.get_animation_list():
				var animation: Animation = player.get_animation(animation_name)
				if animation == null:
					continue
				clip_count += 1
				track_count += animation.get_track_count()

		print("RIG_AUDIT | ", category, " | ", asset_name,
			" | skeletons=", skeletons.size(),
			" | max_bones=", bone_count,
			" | animation_players=", players.size(),
			" | clips=", clip_count,
			" | tracks=", track_count)
		if category == "player_character":
			for skeleton in skeletons:
				var bone_names: Array[String] = []
				for bone_index in range(skeleton.get_bone_count()):
					bone_names.append(str(skeleton.get_bone_name(bone_index)))
				print("RIG_PLAYER_BONES | ", "|".join(bone_names))
			for player in players:
				for animation_name in player.get_animation_list():
					var animation: Animation = player.get_animation(animation_name)
					if animation == null:
						continue
					var sample_paths: Array[String] = []
					for track_index in range(mini(animation.get_track_count(), 8)):
						sample_paths.append(str(animation.track_get_path(track_index)))
					print("RIG_PLAYER_CLIP | ", str(animation_name), " | tracks=", animation.get_track_count(), " | sample_paths=", "|".join(sample_paths))

		if category in ["player_character", "npc_characters"]:
			if skeletons.is_empty() or bone_count < MIN_HUMANOID_BONES or players.is_empty() or clip_count == 0 or track_count == 0:
				push_error("RIG_REJECTED | " + asset_name + " | incomplete humanoid rig or missing animation tracks")
				load_failures += 1
				if category == "player_character":
					rejected_player_rigs += 1
		elif category == "animations" and (clip_count == 0 or track_count == 0):
			push_error("RIG_ANIMATION_REJECTED | " + asset_name + " | no usable animation clip tracks")
			load_failures += 1

		instance.free()

	print("RIG SAFETY AUDIT COMPLETE | checked=", checked,
		" | load_failures=", load_failures,
		" | rejected_player_rigs=", rejected_player_rigs,
		" | quarantined_unrigged_npcs=", quarantined_npcs)
	print("No asset approval flags are changed. Unrigged NPC candidates remain excluded.")
	quit(1 if load_failures > 0 or rejected_player_rigs > 0 else 0)

func _collect_rig_nodes(node: Node, skeletons: Array, players: Array) -> void:
	if node is Skeleton3D:
		skeletons.append(node)
	if node is AnimationPlayer:
		players.append(node)
	for child in node.get_children():
		_collect_rig_nodes(child, skeletons, players)
