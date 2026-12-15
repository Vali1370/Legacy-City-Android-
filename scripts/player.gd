extends CharacterBody3D

@export var move_speed: float = 6.0
@export var acceleration: float = 18.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003
@export var touch_sensitivity: float = 0.004

@onready var camera_pivot: Node3D = $CameraPivot

@onready var body_mesh: MeshInstance3D = $BodyMesh

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

func _ready() -> void:
	_register_action("move_forward", KEY_W)
	_register_action("move_back", KEY_S)
	_register_action("move_left", KEY_A)
	_register_action("move_right", KEY_D)
	_register_action("jump", KEY_SPACE)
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
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_vector := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_back"
	)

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
		body_mesh.rotation.y = lerp_angle(body_mesh.rotation.y, target_yaw, minf(delta * 10.0, 1.0))

	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative, mouse_sensitivity)
	elif event is InputEventScreenDrag:
		var screen_height := get_viewport().get_visible_rect().size.y
		# Keep the lower portion of the screen free for the on-screen movement buttons.
		if event.position.y < screen_height * 0.70:
			_rotate_camera(event.relative, touch_sensitivity)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(relative_motion: Vector2, sensitivity: float) -> void:
	camera_pivot.rotation.y -= relative_motion.x * sensitivity
	camera_pivot.rotation.x -= relative_motion.y * sensitivity
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, -0.65, 0.35)
