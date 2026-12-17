extends SceneTree
## Rig safety audit. Unrigged NPC candidates are quarantined and never approved.
const MANIFEST_PATH := "res://production_assets/asset-manifest.json"
const AUDIT_CATEGORIES := ["player_character", "npc_characters", "animations"]
const MIN_HUMANOID_BONES := 20
const MIN_COMPATIBLE_ANIMATION_BONES := 12
const REQUIRED_PLAYER_CLIPS := ["idle", "walk", "run", "jump", "fall", "land"]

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
	var player_bone_names: Dictionary = {}
	# The manifest may list animation clips before the player model. Preload the
	# player skeleton first so every standalone clip is checked independent of order.
	for player_entry in manifest.get("assets", []):
		if str(player_entry.get("category", "")) != "player_character":
			continue
		var player_path := str(player_entry.get("path", ""))
		var player_packed := ResourceLoader.load(player_path) as PackedScene
		if player_packed == null:
			continue
		var player_instance := player_packed.instantiate()
		var player_skeletons: Array = []
		var player_players: Array = []
		_collect_rig_nodes(player_instance, player_skeletons, player_players)
		if not player_skeletons.is_empty():
			for bone_index in range(player_skeletons[0].get_bone_count()):
				player_bone_names[String(player_skeletons[0].get_bone_name(bone_index))] = true
		player_instance.free()
		break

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
		if category == "player_character" and not skeletons.is_empty():
			for bone_index in range(skeletons[0].get_bone_count()):
				player_bone_names[String(skeletons[0].get_bone_name(bone_index))] = true

		var clip_count := 0
		var track_count := 0
		var best_compatible_bones := 0
		var found_required_clips: Dictionary = {}
		for player in players:
			for animation_name in player.get_animation_list():
				var animation: Animation = player.get_animation(animation_name)
				if animation == null:
					continue
				clip_count += 1
				track_count += animation.get_track_count()
				if category == "player_character" and not skeletons.is_empty():
					var compatible := _count_compatible_bone_tracks(animation, skeletons[0])
					best_compatible_bones = maxi(best_compatible_bones, compatible)
					print("RIG_COMPATIBILITY | ", str(animation_name), " | matching_bones=", compatible, " | tracks=", animation.get_track_count())
					if REQUIRED_PLAYER_CLIPS.has(str(animation_name)):
						found_required_clips[str(animation_name)] = true
				elif category == "animations" and not player_bone_names.is_empty():
					var matching_bones := _count_matching_bone_tracks(animation, player_bone_names)
					var node_hierarchy_tracks := _count_node_hierarchy_transform_tracks(animation)
					print("ANIMATION_BONE_NAME_OVERLAP | ", asset_name,
						" | clip=", str(animation_name),
						" | player_bone_name_overlap=", matching_bones,
						" | source_skeletons=", skeletons.size(),
						" | node_hierarchy_transform_tracks=", node_hierarchy_tracks,
						" | tracks=", animation.get_track_count(),
						" | retarget_ready=false | reason=source_tracks_not_imported_as_shared_skeleton_tracks")
					if asset_name == "Action_dance":
						_dump_animation_mapping_diagnostics(animation, player_bone_names)

		print("RIG_AUDIT | ", category, " | ", asset_name,
			" | skeletons=", skeletons.size(),
			" | max_bones=", bone_count,
			" | animation_players=", players.size(),
			" | clips=", clip_count,
			" | tracks=", track_count,
			" | max_compatible_bones=", best_compatible_bones)

		if category in ["player_character", "npc_characters"]:
			var structurally_valid := not skeletons.is_empty() and bone_count >= MIN_HUMANOID_BONES and not players.is_empty() and clip_count > 0 and track_count > 0
			if not structurally_valid:
				push_error("RIG_REJECTED | " + asset_name + " | incomplete humanoid rig or missing animation tracks")
				load_failures += 1
				if category == "player_character":
					rejected_player_rigs += 1
			elif category == "player_character":
				var missing_clips: Array[String] = []
				for required_clip in REQUIRED_PLAYER_CLIPS:
					if not found_required_clips.has(required_clip):
						missing_clips.append(required_clip)
				if best_compatible_bones < MIN_COMPATIBLE_ANIMATION_BONES or not missing_clips.is_empty():
					push_error("RIG_REJECTED | " + asset_name + " | compatible_bones=" + str(best_compatible_bones) + " | missing_core_clips=" + ",".join(missing_clips))
					load_failures += 1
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

func _count_node_hierarchy_transform_tracks(animation: Animation) -> int:
	var count := 0
	for track_index in range(animation.get_track_count()):
		var track_type := animation.track_get_type(track_index)
		if track_type not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
			continue
		var track_path: NodePath = animation.track_get_path(track_index)
		if track_path.get_name_count() > 0 and track_path.get_subname_count() == 0:
			count += 1
	return count

func _dump_animation_mapping_diagnostics(animation: Animation, player_bone_names: Dictionary) -> void:
	var player_names: Array = player_bone_names.keys()
	player_names.sort()
	print("ANIMATION_MAPPING_PLAYER_BONES | ", ", ".join(player_names))
	var shown := 0
	for track_index in range(animation.get_track_count()):
		var track_type := animation.track_get_type(track_index)
		if track_type not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
			continue
		print("ANIMATION_MAPPING_TRACK | ", track_index,
			" | type=", track_type,
			" | path=", str(animation.track_get_path(track_index)))
		shown += 1
		if shown >= 18:
			break

func _count_matching_bone_tracks(animation: Animation, bone_names: Dictionary) -> int:
	var driven_bones: Dictionary = {}
	var normalized_bones: Dictionary = {}
	for bone_name in bone_names.keys():
		normalized_bones[String(bone_name).to_lower()] = String(bone_name)
	for track_index in range(animation.get_track_count()):
		var track_type := animation.track_get_type(track_index)
		if track_type not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
			continue
		var track_path: NodePath = animation.track_get_path(track_index)
		var bone_name := ""
		# Imported GLTF clips commonly store bones as NodePath name components
		# (for example Action_dance/.../pelvis), not subnames after a colon.
		if track_path.get_name_count() > 0:
			bone_name = String(track_path.get_name(track_path.get_name_count() - 1))
		elif track_path.get_subname_count() > 0:
			bone_name = String(track_path.get_subname(track_path.get_subname_count() - 1))
		var normalized_name := bone_name.to_lower()
		if normalized_bones.has(normalized_name):
			var canonical_name: String = normalized_bones[normalized_name]
			driven_bones[canonical_name] = true
	return driven_bones.size()

func _count_compatible_bone_tracks(animation: Animation, skeleton: Skeleton3D) -> int:
	var driven_bones: Dictionary = {}
	for track_index in range(animation.get_track_count()):
		var track_type := animation.track_get_type(track_index)
		if track_type not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
			continue
		var track_path: NodePath = animation.track_get_path(track_index)
		if track_path.get_subname_count() == 0:
			continue
		var bone_name := StringName(track_path.get_subname(track_path.get_subname_count() - 1))
		var bone_index := skeleton.find_bone(bone_name)
		if bone_index >= 0:
			driven_bones[bone_index] = true
	return driven_bones.size()

func _collect_rig_nodes(node: Node, skeletons: Array, players: Array) -> void:
	if node is Skeleton3D:
		skeletons.append(node)
	if node is AnimationPlayer:
		players.append(node)
	for child in node.get_children():
		_collect_rig_nodes(child, skeletons, players)
