extends CharacterBody3D

@export var max_speed: float = 13.5
@export var acceleration: float = 7.0
@export var turn_rate: float = 2.2
@export var catchup_radius: float = 3.8

var target: Node3D
var current_speed: float = 0.0
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var body_mesh: MeshInstance3D

func _ready() -> void:
	add_to_group("police_units")
	collision_layer = 4
	collision_mask = 1
	_build_cruiser()

func set_target(value: Node3D) -> void:
	target = value

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		current_speed = move_toward(current_speed, 0.0, acceleration * delta)
		velocity.x = -global_basis.z.x * current_speed
		velocity.z = -global_basis.z.z * current_speed
		_apply_gravity(delta)
		move_and_slide()
		return

	var offset := target.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance > catchup_radius:
		var desired_yaw := atan2(-offset.x, -offset.z)
		rotation.y = lerp_angle(rotation.y, desired_yaw, minf(turn_rate * delta, 1.0))
		current_speed = move_toward(current_speed, max_speed, acceleration * delta)
	else:
		current_speed = move_toward(current_speed, 0.0, acceleration * 1.6 * delta)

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

func _build_cruiser() -> void:
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(2.0, 1.15, 4.1)
	shape.shape = box_shape
	shape.position.y = 0.65
	add_child(shape)

	body_mesh = MeshInstance3D.new()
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

	var light_bar := MeshInstance3D.new()
	var bar := BoxMesh.new()
	bar.size = Vector3(0.9, 0.12, 0.28)
	light_bar.mesh = bar
	light_bar.position = Vector3(0.0, 1.62, -0.12)
	light_bar.material_override = _make_material(Color(0.8, 0.04, 0.06), true)
	add_child(light_bar)

func _make_material(color: Color, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.55
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.8
	return material
