extends Node3D
## Original low-cost humanoid placeholder. Visual only; player collision stays on Player.

@export var skin_color: Color = Color(0.66, 0.43, 0.31)
@export var shirt_color: Color = Color(0.12, 0.34, 0.58)
@export var pants_color: Color = Color(0.075, 0.105, 0.16)
@export var shoe_color: Color = Color(0.035, 0.04, 0.05)

var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _torso: MeshInstance3D
var _head: MeshInstance3D
var _phase: float = 0.0
var _land_blend: float = 0.0
var _was_on_floor: bool = true
var _character: CharacterBody3D
var _motion_state: String = "idle"

## Optional imported glTF/GLB character scene. Leave empty to use the original procedural fallback.
@export var rigged_character_scene: PackedScene
@export var animation_player_path: NodePath
@export var animation_blend_time: float = 0.18
@export var idle_animation: StringName = &""
@export var walk_animation: StringName = &""
@export var run_animation: StringName = &""
@export var jump_animation: StringName = &""
@export var fall_animation: StringName = &""
@export var landing_animation: StringName = &""
var _rigged_character: Node3D
var _rigged_animation_player: AnimationPlayer
var _last_rigged_animation: StringName = &""

func _ready() -> void:
	_character = get_parent() as CharacterBody3D
	if rigged_character_scene != null:
		var candidate := rigged_character_scene.instantiate()
		if candidate is Node3D:
			var candidate_root := candidate as Node3D
			var candidate_player := _find_animation_player(candidate_root)
			if _is_imported_rig_usable(candidate_root, candidate_player):
				_rigged_character = candidate_root
				_rigged_character.name = "ImportedRiggedCharacter"
				_rigged_animation_player = candidate_player
				add_child(_rigged_character)
				return
			push_warning("Imported character rig rejected: missing a humanoid Skeleton3D or usable animation tracks. Using safe procedural fallback.")
		candidate.free()
	_build_model()

func _is_imported_rig_usable(root: Node, player: AnimationPlayer) -> bool:
	var skeleton := _find_skeleton(root)
	if skeleton == null or skeleton.get_bone_count() < 20:
		return false
	if player == null:
		return false
	var best_compatible_bones := 0
	for animation_name in player.get_animation_list():
		var animation: Animation = player.get_animation(animation_name)
		if animation == null:
			continue
		best_compatible_bones = maxi(best_compatible_bones, _count_compatible_bone_tracks(animation, skeleton))
	return best_compatible_bones >= 12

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

func _find_skeleton(root: Node) -> Skeleton3D:
	if root is Skeleton3D:
		return root as Skeleton3D
	for child in root.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _process(delta: float) -> void:
	if not is_instance_valid(_character):
		return

	var horizontal_speed := Vector2(_character.velocity.x, _character.velocity.z).length()
	var grounded := _character.is_on_floor()
	var vertical_speed := _character.velocity.y
	var moving := horizontal_speed > 0.18 and grounded
	var running := horizontal_speed >= 4.2 and grounded
	var airborne := not grounded

	if grounded and not _was_on_floor:
		_land_blend = 1.0
	_land_blend = move_toward(_land_blend, 0.0, delta * 3.8)
	_was_on_floor = grounded

	if airborne:
		_motion_state = "jump" if vertical_speed > 0.1 else "fall"
	elif _land_blend > 0.65:
		_motion_state = "landing"
	elif running:
		_motion_state = "run"
	elif moving:
		_motion_state = "walk"
	else:
		_motion_state = "idle"

	if is_instance_valid(_rigged_character):
		_play_rigged_animation(_motion_state)
		return

	var gait_amount := clampf(horizontal_speed / 5.2, 0.0, 1.0) if grounded else 0.0
	var gait_frequency := 8.0 if _motion_state == "walk" else 11.5
	if moving:
		_phase += delta * gait_frequency * (0.72 + gait_amount * 0.42)

	var stride_amplitude := 0.52 if _motion_state == "walk" else 0.78
	var stride := sin(_phase) * stride_amplitude * gait_amount if moving else 0.0
	var arm_amplitude := 0.42 if _motion_state == "walk" else 0.62
	var arm_swing := sin(_phase + PI) * arm_amplitude * gait_amount if moving else 0.0
	var airborne_leg_pose := -0.22 if vertical_speed > 0.0 else 0.30
	var airborne_arm_pose := -0.62 if vertical_speed > 0.0 else -0.35
	var blend := minf(delta * 14.0, 1.0)

	_left_leg.rotation.x = lerpf(_left_leg.rotation.x, stride + (airborne_leg_pose if airborne else 0.0) + _land_blend * 0.16, blend)
	_right_leg.rotation.x = lerpf(_right_leg.rotation.x, -stride + (airborne_leg_pose if airborne else 0.0) + _land_blend * 0.16, blend)
	_left_arm.rotation.x = lerpf(_left_arm.rotation.x, arm_swing + (airborne_arm_pose if airborne else 0.0), blend)
	_right_arm.rotation.x = lerpf(_right_arm.rotation.x, -arm_swing + (airborne_arm_pose if airborne else 0.0), blend)

	var idle_breath := sin(_phase * 1.7) * 0.012 if _motion_state == "idle" else 0.0
	var run_bob := absf(sin(_phase * 2.0)) * 0.018 if _motion_state == "run" else 0.0
	_torso.scale.y = lerpf(_torso.scale.y, 1.0 + idle_breath + run_bob - _land_blend * 0.035, blend)
	_head.rotation.x = lerpf(_head.rotation.x, -0.035 if _motion_state == "run" else 0.0, blend)

func _build_model() -> void:
	var skin := _material(skin_color)
	var shirt := _material(shirt_color)
	var pants := _material(pants_color)
	var shoes := _material(shoe_color)
	var hair := _material(Color(0.075, 0.055, 0.045))
	var eye_material := _material(Color(0.035, 0.025, 0.02))
	var shirt_detail := _material(shirt_color.lightened(0.18))
	var belt_material := _material(Color(0.045, 0.055, 0.07))

	_torso = _capsule("Torso", Vector3(0.0, 1.22, 0.0), 0.255, 0.88, shirt)
	_capsule("Neck", Vector3(0.0, 1.72, 0.0), 0.095, 0.22, skin)
	_head = _sphere("Head", Vector3(0.0, 1.91, 0.0), Vector3(0.175, 0.22, 0.16), skin)
	_sphere("Hair", Vector3(0.0, 2.055, 0.015), Vector3(0.178, 0.09, 0.165), hair)
	_sphere("Nose", Vector3(0.0, 1.91, -0.158), Vector3(0.035, 0.045, 0.045), skin)
	_sphere("LeftEye", Vector3(-0.064, 1.945, -0.139), Vector3(0.018, 0.022, 0.012), eye_material)
	_sphere("RightEye", Vector3(0.064, 1.945, -0.139), Vector3(0.018, 0.022, 0.012), eye_material)
	_capsule("ShirtHem", Vector3(0.0, 0.84, 0.0), 0.252, 0.12, shirt_detail)
	_capsule("Belt", Vector3(0.0, 0.80, 0.0), 0.252, 0.065, belt_material)

	_left_arm = _limb_pivot("LeftArm", Vector3(-0.29, 1.55, 0.0))
	_add_limb(_left_arm, "UpperArm", Vector3(0.0, -0.19, 0.0), 0.105, 0.48, shirt)
	var left_elbow := Node3D.new()
	left_elbow.position = Vector3(0.0, -0.39, 0.0)
	_left_arm.add_child(left_elbow)
	_add_limb(left_elbow, "Forearm", Vector3(0.0, -0.16, 0.0), 0.082, 0.39, skin)
	_sphere_child(left_elbow, "Hand", Vector3(0.0, -0.36, 0.0), Vector3(0.075, 0.09, 0.065), skin)

	_right_arm = _limb_pivot("RightArm", Vector3(0.29, 1.55, 0.0))
	_add_limb(_right_arm, "UpperArm", Vector3(0.0, -0.19, 0.0), 0.105, 0.48, shirt)
	var right_elbow := Node3D.new()
	right_elbow.position = Vector3(0.0, -0.39, 0.0)
	_right_arm.add_child(right_elbow)
	_add_limb(right_elbow, "Forearm", Vector3(0.0, -0.16, 0.0), 0.082, 0.39, skin)
	_sphere_child(right_elbow, "Hand", Vector3(0.0, -0.36, 0.0), Vector3(0.075, 0.09, 0.065), skin)

	_left_leg = _limb_pivot("LeftLeg", Vector3(-0.135, 0.83, 0.0))
	_add_limb(_left_leg, "Thigh", Vector3(0.0, -0.20, 0.0), 0.125, 0.48, pants)
	var left_knee := Node3D.new()
	left_knee.position = Vector3(0.0, -0.40, 0.0)
	_left_leg.add_child(left_knee)
	_add_limb(left_knee, "Shin", Vector3(0.0, -0.17, 0.0), 0.095, 0.42, pants)
	_sphere_child(left_knee, "Shoe", Vector3(0.0, -0.37, -0.045), Vector3(0.105, 0.075, 0.17), shoes)

	_right_leg = _limb_pivot("RightLeg", Vector3(0.135, 0.83, 0.0))
	_add_limb(_right_leg, "Thigh", Vector3(0.0, -0.20, 0.0), 0.125, 0.48, pants)
	var right_knee := Node3D.new()
	right_knee.position = Vector3(0.0, -0.40, 0.0)
	_right_leg.add_child(right_knee)
	_add_limb(right_knee, "Shin", Vector3(0.0, -0.17, 0.0), 0.095, 0.42, pants)
	_sphere_child(right_knee, "Shoe", Vector3(0.0, -0.37, -0.045), Vector3(0.105, 0.075, 0.17), shoes)

func _limb_pivot(node_name: String, local_position: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = local_position
	add_child(pivot)
	return pivot

func _capsule(node_name: String, local_position: Vector3, radius: float, height: float, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = node_name
	part.position = local_position
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 6
	part.mesh = mesh
	part.material_override = material
	add_child(part)
	return part

func _add_limb(parent: Node3D, node_name: String, local_position: Vector3, radius: float, height: float, material: Material) -> void:
	var part := MeshInstance3D.new()
	part.name = node_name
	part.position = local_position
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	mesh.rings = 5
	part.mesh = mesh
	part.material_override = material
	parent.add_child(part)

func _sphere(node_name: String, local_position: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = node_name
	part.position = local_position
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 8
	part.mesh = mesh
	part.scale = dimensions * 2.0
	part.material_override = material
	add_child(part)
	return part

func _sphere_child(parent: Node3D, node_name: String, local_position: Vector3, dimensions: Vector3, material: Material) -> void:
	var part := MeshInstance3D.new()
	part.name = node_name
	part.position = local_position
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 10
	mesh.rings = 6
	part.mesh = mesh
	part.scale = dimensions * 2.0
	part.material_override = material
	parent.add_child(part)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material


func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _play_rigged_animation(state_name: String) -> void:
	if not is_instance_valid(_rigged_animation_player):
		return
	# Do not interrupt the landing recovery clip with idle as soon as the short ground-contact blend fades.
	# Let the non-looping landing animation finish naturally before accepting another locomotion state.
	if _last_rigged_animation == landing_animation and _rigged_animation_player.is_playing():
		return
	var requested := _animation_name_for_state(state_name)
	if requested.is_empty():
		return
	if not _rigged_animation_player.has_animation(requested):
		requested = idle_animation
	if requested.is_empty() or not _rigged_animation_player.has_animation(requested):
		return
	if requested == _last_rigged_animation and _rigged_animation_player.is_playing():
		return
	_rigged_animation_player.play(requested, maxf(animation_blend_time, 0.0))
	_last_rigged_animation = requested

func _animation_name_for_state(state_name: String) -> StringName:
	match state_name:
		"walk":
			return walk_animation
		"run":
			return run_animation
		"jump":
			return jump_animation
		"fall":
			return fall_animation
		"landing":
			return landing_animation
		_:
			return idle_animation
