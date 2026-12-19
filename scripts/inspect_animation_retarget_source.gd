extends SceneTree
## Read-only diagnostic for one KinemIQ clip versus the player and reference mannequin.
## Does not rewrite animation tracks or modify asset approval metadata.

const PLAYER_SCENE := "res://assets/production/characters/charactercreator/base_body_anim.glb"
const REFERENCE_SCENE := "res://assets/production/animations/kinemiq/KinemIQ_Mannequin.glb"
const CLIP_SCENE := "res://assets/production/animations/kinemiq/Walk_forwards.glb"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var player_root := _load_scene(PLAYER_SCENE, "PLAYER")
	var reference_root := _load_scene(REFERENCE_SCENE, "REFERENCE")
	var clip_root := _load_scene(CLIP_SCENE, "CLIP")
	if player_root == null or reference_root == null or clip_root == null:
		quit(1)
		return

	var player_skeleton := _find_skeleton(player_root)
	var reference_skeleton := _find_skeleton(reference_root)
	var clip_player := _find_animation_player(clip_root)
	if player_skeleton == null or reference_skeleton == null or clip_player == null:
		push_error("RETARGET_DIAGNOSTIC_FAIL | missing target/reference skeleton or clip AnimationPlayer")
		quit(1)
		return

	print("RETARGET_DIAGNOSTIC_BEGIN | read_only=true | clip=Walk_forwards")
	_dump_skeleton("PLAYER", player_skeleton)
	_dump_skeleton("REFERENCE", reference_skeleton)
	_compare_skeletons(player_skeleton, reference_skeleton)
	_dump_humanoid_profile_candidates("PLAYER", player_skeleton)
	_dump_humanoid_profile_candidates("REFERENCE", reference_skeleton)
	_dump_clip(clip_player, player_skeleton)
	print("RETARGET_DIAGNOSTIC_END | no remapping performed | retarget_ready=false")
	player_root.free()
	reference_root.free()
	clip_root.free()
	quit(0)

func _load_scene(path: String, label: String) -> Node:
	var packed := ResourceLoader.load(path) as PackedScene
	if packed == null:
		push_error("RETARGET_DIAGNOSTIC_LOAD_FAIL | " + label + " | " + path)
		return null
	return packed.instantiate()

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _dump_skeleton(label: String, skeleton: Skeleton3D) -> void:
	print("RETARGET_SKELETON | ", label, " | bones=", skeleton.get_bone_count())
	for i in range(skeleton.get_bone_count()):
		var rest := skeleton.get_bone_rest(i)
		var parent_index := skeleton.get_bone_parent(i)
		var parent_name := "<root>" if parent_index < 0 else String(skeleton.get_bone_name(parent_index))
		print("RETARGET_BONE | ", label, " | ", String(skeleton.get_bone_name(i)),
			" | parent=", parent_name,
			" | pos=", _v3(rest.origin),
			" | rot_deg=", _v3(rest.basis.get_euler() * (180.0 / PI)),
			" | scale=", _v3(rest.basis.get_scale()))

func _compare_skeletons(target: Skeleton3D, source: Skeleton3D) -> void:
	var source_indices: Dictionary = {}
	for i in range(source.get_bone_count()):
		source_indices[String(source.get_bone_name(i)).to_lower()] = i
	var shared := 0
	var same_parent := 0
	var rest_rotation_max := 0.0
	var rest_position_max := 0.0
	for i in range(target.get_bone_count()):
		var name := String(target.get_bone_name(i))
		var key := name.to_lower()
		if not source_indices.has(key):
			continue
		shared += 1
		var source_index: int = source_indices[key]
		var target_parent := target.get_bone_parent(i)
		var source_parent := source.get_bone_parent(source_index)
		var target_parent_name := "" if target_parent < 0 else String(target.get_bone_name(target_parent)).to_lower()
		var source_parent_name := "" if source_parent < 0 else String(source.get_bone_name(source_parent)).to_lower()
		if target_parent_name == source_parent_name:
			same_parent += 1
		var target_rest := target.get_bone_rest(i)
		var source_rest := source.get_bone_rest(source_index)
		var angle := target_rest.basis.get_rotation_quaternion().angle_to(source_rest.basis.get_rotation_quaternion())
		rest_rotation_max = maxf(rest_rotation_max, angle * 180.0 / PI)
		rest_position_max = maxf(rest_position_max, target_rest.origin.distance_to(source_rest.origin))
		print("RETARGET_SHARED_BONE | ", name,
			" | same_parent=", target_parent_name == source_parent_name,
			" | rest_rotation_delta_deg=", snappedf(angle * 180.0 / PI, 0.01),
			" | rest_position_delta=", snappedf(target_rest.origin.distance_to(source_rest.origin), 0.0001))
	print("RETARGET_SKELETON_COMPARE | shared_bones=", shared,
		" | same_parent=", same_parent,
		" | max_rest_rotation_delta_deg=", snappedf(rest_rotation_max, 0.01),
		" | max_rest_position_delta=", snappedf(rest_position_max, 0.0001))


## Read-only candidate map against Godot's canonical humanoid profile.
## This intentionally does not create import settings or modify either skeleton.
func _dump_humanoid_profile_candidates(label: String, skeleton: Skeleton3D) -> void:
	var profile := SkeletonProfileHumanoid.new()
	var aliases := {
		"hips": "pelvis",
		"spine": "spine_01",
		"chest": "spine_03",
		"leftshoulder": "clavicle_l",
		"rightshoulder": "clavicle_r",
		"leftupperarm": "upperarm_l",
		"rightupperarm": "upperarm_r",
		"leftlowerarm": "lowerarm_l",
		"rightlowerarm": "lowerarm_r",
		"lefthand": "hand_l",
		"righthand": "hand_r",
		"leftupperleg": "thigh_l",
		"rightupperleg": "thigh_r",
		"leftlowerleg": "calf_l",
		"rightlowerleg": "calf_r",
		"leftfoot": "foot_l",
		"rightfoot": "foot_r",
		"lefttoes": "ball_l",
		"righttoes": "ball_r",
		"neck": "neck_01",
		"upperchest": "spine_02",
		"leftthumbmetacarpal": "thumb_01_l",
		"leftthumbproximal": "thumb_02_l",
		"leftthumbdistal": "thumb_03_l",
		"rightthumbmetacarpal": "thumb_01_r",
		"rightthumbproximal": "thumb_02_r",
		"rightthumbdistal": "thumb_03_r",
		"leftindexproximal": "index_01_l",
		"leftindexintermediate": "index_02_l",
		"leftindexdistal": "index_03_l",
		"rightindexproximal": "index_01_r",
		"rightindexintermediate": "index_02_r",
		"rightindexdistal": "index_03_r",
		"leftmiddleproximal": "middle_01_l",
		"leftmiddleintermediate": "middle_02_l",
		"leftmiddledistal": "middle_03_l",
		"rightmiddleproximal": "middle_01_r",
		"rightmiddleintermediate": "middle_02_r",
		"rightmiddledistal": "middle_03_r",
		"leftringproximal": "ring_01_l",
		"leftringintermediate": "ring_02_l",
		"leftringdistal": "ring_03_l",
		"rightringproximal": "ring_01_r",
		"rightringintermediate": "ring_02_r",
		"rightringdistal": "ring_03_r",
		"leftlittleproximal": "pinky_01_l",
		"leftlittleintermediate": "pinky_02_l",
		"leftlittledistal": "pinky_03_l",
		"rightlittleproximal": "pinky_01_r",
		"rightlittleintermediate": "pinky_02_r",
		"rightlittledistal": "pinky_03_r"
	}
	var mapped := 0
	var missing: PackedStringArray = []
	var missing_required: PackedStringArray = []
	var used_target_names: Dictionary = {}
	for profile_index in range(profile.get_bone_size()):
		var profile_name := String(profile.get_bone_name(profile_index))
		var key := profile_name.to_lower().replace("_", "").replace(" ", "")
		var candidate := profile_name
		if aliases.has(key):
			candidate = str(aliases[key])
		var bone_index := _find_bone_case_insensitive(skeleton, candidate)
		if bone_index < 0:
			missing.append(profile_name)
			if profile.is_required(profile_index):
				missing_required.append(profile_name)
			continue
		if used_target_names.has(String(skeleton.get_bone_name(bone_index))):
			print("RETARGET_PROFILE_DUPLICATE | ", label, " | profile_bone=", profile_name, " | target=", candidate)
			continue
		used_target_names[String(skeleton.get_bone_name(bone_index))] = true
		mapped += 1
		print("RETARGET_PROFILE_CANDIDATE | ", label, " | profile_bone=", profile_name,
			" | skeleton_bone=", String(skeleton.get_bone_name(bone_index)),
			" | target_index=", bone_index)
	missing.sort()
	missing_required.sort()
	print("RETARGET_PROFILE_SUMMARY | ", label, " | profile_bones=", profile.get_bone_size(),
		" | unique_candidates=", mapped, " | unmapped_profile_bones=", ",".join(missing),
		" | required_bones_missing=", ",".join(missing_required),
		" | applied=false | import_retarget_ready=false")

func _find_bone_case_insensitive(skeleton: Skeleton3D, requested_name: String) -> int:
	var wanted := requested_name.to_lower()
	for bone_index in range(skeleton.get_bone_count()):
		if String(skeleton.get_bone_name(bone_index)).to_lower() == wanted:
			return bone_index
	return -1

func _dump_clip(player: AnimationPlayer, target: Skeleton3D) -> void:
	var total := 0
	var resolved_tracks := 0
	var unresolved_names: Dictionary = {}
	for animation_name in player.get_animation_list():
		var animation: Animation = player.get_animation(animation_name)
		if animation == null:
			continue
		print("RETARGET_CLIP | name=", animation_name, " | duration=", animation.length,
			" | loop_mode=", animation.loop_mode, " | tracks=", animation.get_track_count())
		for track_index in range(animation.get_track_count()):
			var track_type := animation.track_get_type(track_index)
			if track_type not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
				continue
			total += 1
			var path := animation.track_get_path(track_index)
			var last_name := String(path.get_name(path.get_name_count() - 1)) if path.get_name_count() > 0 else ""
			var bone_index := _find_bone_case_insensitive(target, last_name)
			if bone_index >= 0:
				resolved_tracks += 1
			else:
				unresolved_names[last_name] = true
			var key_count := animation.track_get_key_count(track_index)
			var first_value = animation.track_get_key_value(track_index, 0) if key_count > 0 else null
			var last_value = animation.track_get_key_value(track_index, key_count - 1) if key_count > 0 else null
			if total <= 20:
				print("RETARGET_TRACK | path=", str(path),
					" | type=", track_type,
					" | target_bone_index_by_leaf_name=", bone_index,
					" | keys=", key_count,
					" | first=", str(first_value),
					" | last=", str(last_value))
	var unresolved_list: PackedStringArray = []
	for unresolved_name in unresolved_names.keys():
		unresolved_list.append(String(unresolved_name))
	unresolved_list.sort()
	print("RETARGET_CLIP_TRACK_SUMMARY | transform_tracks=", total,
		" | case_insensitive_resolved_tracks=", resolved_tracks,
		" | unresolved_leaf_names=", ",".join(unresolved_list))

func _v3(value: Vector3) -> String:
	return str(snappedf(value.x, 0.0001), ",", snappedf(value.y, 0.0001), ",", snappedf(value.z, 0.0001))
