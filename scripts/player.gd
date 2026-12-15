extends CharacterBody3D

@export var move_speed: float = 6.0
@export var acceleration: float = 18.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003
@export var touch_sensitivity: float = 0.004
@export var vehicle_interaction_range: float = 5.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var body_visual: Node3D = $BodyVisual
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var nearby_vehicle: Node3D
var active_vehicle: Node3D
var is_driving: bool = false

func _ready() -> void:
	add_to_group("player")
	_register_action("move_forward", KEY_W)
	_register_action("move_back", KEY_S)
	_register_action("move_left", KEY_A)
	_register_action("move_right", KEY_D)
	_register_action("jump", KEY_SPACE)
	_register_action("interact", KEY_E)
	_register_action("move_forward", KEY_UP)
	_register_action("move_back", KEY_DOWN)
	_register_action("move_left", KEY_LEFT)
	_register_action("move_right", KEY_RIGHT)

	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _register_action(action_name: StringName, key: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.keycode = key
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		if is_driving:
			_exit_vehicle()
		else:
			_try_enter_vehicle()

	var input_vector := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_back"
	)

	if is_driving:
		if is_instance_valid(active_vehicle):
			active_vehicle.call("drive", input_vector, delta)
			global_position = active_vehicle.global_position + Vector3.UP * 0.9
		else:
			_exit_vehicle()
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var move_direction := camera_pivot.global_basis.x * input_vector.x
	move_direction += camera_pivot.global_basis.z * input_vector.y
	move_direction.y = 0.0
	move_direction = move_direction.normalized()

	var target_x := move_direction.x * move_speed
	var target_z := move_direction.z * move_speed
	velocity.x = move_toward(velocity.x, target_x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_z, acceleration * delta)

	if move_direction.length_squared() > 0.001:
		var target_yaw := atan2(-move_direction.x, -move_direction.z)
		body_visual.rotation.y = lerp_angle(body_visual.rotation.y, target_yaw, minf(delta * 10.0, 1.0))

	move_and_slide()

func _try_enter_vehicle() -> void:
	var candidate := get_tree().get_first_node_in_group("drivable_vehicles") as Node3D
	if candidate == null or not candidate.has_method("drive"):
		return
	if global_position.distance_to(candidate.global_position) > vehicle_interaction_range:
		return
	active_vehicle = candidate
	is_driving = true
	velocity = Vector3.ZERO
	body_visual.visible = false
	collision_shape.set_deferred("disabled", true)

func _exit_vehicle() -> void:
	if is_instance_valid(active_vehicle):
		global_position = active_vehicle.global_position + active_vehicle.global_basis.x * 1.7 + Vector3.UP * 0.1
	active_vehicle = null
	is_driving = false
	body_visual.visible = true
	collision_shape.set_deferred("disabled", false)
	velocity = Vector3.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative, mouse_sensitivity)
	elif event is InputEventScreenDrag:
		var screen_height := get_viewport().get_visible_rect().size.y
		if event.position.y < screen_height * 0.70:
			_rotate_camera(event.relative, touch_sensitivity)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(relative_motion: Vector2, sensitivity: float) -> void:
	camera_pivot.rotation.y -= relative_motion.x * sensitivity
	camera_pivot.rotation.x -= relative_motion.y * sensitivity
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, -0.65, 0.35)
