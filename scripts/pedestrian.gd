extends CharacterBody3D

@export var walk_speed: float = 1.65
@export var waypoint_tolerance: float = 0.8
@export var requires_crossing_signal: bool = false

@onready var body_mesh: MeshInstance3D = $BodyMesh

var route: Array[Vector3] = []
var waypoint_index: int = 0
var route_direction: int = 1
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

func set_route(points: Array[Vector3]) -> void:
	route = points.duplicate()
	waypoint_index = 0
	route_direction = 1

func _physics_process(delta: float) -> void:
	if route.size() < 2:
		_stop_horizontal()
		_apply_gravity(delta)
		move_and_slide()
		return

	var target := route[waypoint_index]
	var offset := target - global_position
	offset.y = 0.0
	if requires_crossing_signal and absf(offset.x) > 0.1 and not _pedestrian_signal_allows_crossing():
		_stop_horizontal()
		_apply_gravity(delta)
		move_and_slide()
		return

	if offset.length() <= waypoint_tolerance:
		if waypoint_index == route.size() - 1:
			route_direction = -1
		elif waypoint_index == 0:
			route_direction = 1
		waypoint_index += route_direction
		target = route[waypoint_index]
		offset = target - global_position

	var direction := offset.normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
	if direction.length_squared() > 0.01:
		var target_yaw := atan2(-direction.x, -direction.z)
		body_mesh.rotation.y = lerp_angle(body_mesh.rotation.y, target_yaw, minf(delta * 5.0, 1.0))

	_apply_gravity(delta)
	move_and_slide()

func _pedestrian_signal_allows_crossing() -> bool:
	var controller := get_tree().get_first_node_in_group("traffic_signal_controller")
	return controller != null and bool(controller.call("is_pedestrian_walk"))

func _stop_horizontal() -> void:
	velocity.x = 0.0
	velocity.z = 0.0

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
