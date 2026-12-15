extends CharacterBody3D

@export var max_speed: float = 13.5
@export var acceleration: float = 7.0
@export var turn_rate: float = 2.2
@export var catchup_radius: float = 3.8
@export var sight_range: float = 72.0
@export var lost_sight_search_time: float = 6.0

var target: Node3D
var current_speed: float = 0.0
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var last_known_position: Vector3
var lost_sight_timer: float = 0.0
var red_lamp: MeshInstance3D
var blue_lamp: MeshInstance3D
var siren_timer: float = 0.0

func _ready() -> void:
	add_to_group("police_units")
	collision_layer = 4
	collision_mask = 1
	_build_cruiser()

func set_target(value: Node3D) -> void:
	target = value
	if is_instance_valid(target):
		last_known_position = target.global_position

func can_see_target() -> bool:
	if not is_instance_valid(target):
		return false
	var offset := target.global_position - global_position
	if offset.length() > sight_range:
		return false
	var from := global_position + Vector3.UP * 1.15
	var to := target.global_position + Vector3.UP * 0.75
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid()]
	query.collision_mask = 1
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return true
	return hit.get("collider") == target

func _physics_process(delta: float) -> void:
	siren_timer += delta
	_update_siren_lamps()
	if not is_instance_valid(target):
		current_speed = move_toward(current_speed, 0.0, acceleration * delta)
		_apply_forward_motion(delta)
		return

	if can_see_target():
		last_known_position = target.global_position
		lost_sight_timer = 0.0
	else:
		lost_sight_timer += delta

	var pursuit_point := last_known_position
	var offset := pursuit_point - global_position
	offset.y = 0.0
	var distance := offset.length()
	var should_search := lost_sight_timer <= lost_sight_search_time
	if distance > catchup_radius and should_search:
		var desired_yaw := atan2(-offset.x, -offset.z)
		rotation.y = lerp_angle(rotation.y, desired_yaw, minf(turn_rate * delta, 1.0))
		var speed_target := max_speed if can_see_target() else max_speed * 0.72
		current_speed = move_toward(current_speed, speed_target, acceleration * delta)
	else:
		current_speed = move_toward(current_speed, 0.0, acceleration * 1.6 * delta)

	_apply_forward_motion(delta)

func _apply_forward_motion(delta: float) -> void:
	var forward := -global_basis.z
	velocity.x = forward.x * current_speed
	velocity.z = forward.z * current_speed
	_apply_gravity(delta)
	move_and_slide()

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

func _update_siren_lamps() -> void:
	if not is_instance_valid(red_lamp) or not is_instance_valid(blue_lamp):
		return
	var red_on := fmod(siren_timer, 0.48) < 0.24
	red_lamp.visible = red_on
	blue_lamp.visible = not red_on

func _build_cruiser() -> void:
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(2.0, 1.15, 4.1)
	shape.shape = box_shape
	shape.position.y = 0.65
	add_child(shape)

	var body_mesh := MeshInstance3D.new()
	var body := BoxMesh.new()
	body.size = Vector3(2.0, 0.72, 4.1)
	body_mesh.mesh = body
	body_mesh.position.y = 0.58
	body_mesh.material_override = _make_material(Color(0.06, 0.09, 0.13))
	add_child(body_mesh)

	var cabin_node := MeshInstance3D.new()
	var cabin := BoxMesh.new()
	cabin.size = Vector3(1.48, 0.65, 1.85)
	cabin_node.mesh = cabin
	cabin_node.position = Vector3(0.0, 1.22, -0.12)
	cabin_node.material_override = _make_material(Color(0.12, 0.2, 0.28))
	add_child(cabin_node)

	red_lamp = _create_lamp(Vector3(-0.28, 1.62, -0.12), Color(1.0, 0.025, 0.035))
	blue_lamp = _create_lamp(Vector3(0.28, 1.62, -0.12), Color(0.025, 0.18, 1.0))
	blue_lamp.visible = false

func _create_lamp(position_3d: Vector3, color: Color) -> MeshInstance3D:
	var lamp := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.38, 0.13, 0.24)
	lamp.mesh = mesh
	lamp.position = position_3d
	lamp.material_override = _make_material(color, true)
	add_child(lamp)
	return lamp

func _make_material(color: Color, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.55
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 2.2
	return material
