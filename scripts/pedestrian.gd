extends CharacterBody3D

@export var walk_speed: float = 1.55
@export var waypoint_tolerance: float = 0.8
@export var requires_crossing_signal: bool = false
@export var player_reaction_radius: float = 4.5
@export var player_pause_radius: float = 1.9
@export var pedestrian_separation_radius: float = 1.15
@export var endpoint_pause_duration: float = 0.45
@export var steering_response: float = 5.0

@onready var body_mesh: MeshInstance3D = $BodyMesh

var route: Array[Vector3] = []
var waypoint_index: int = 0
var route_direction: int = 1
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var endpoint_pause_timer: float = 0.0
var player_reaction_active: bool = false

func _ready() -> void:
	add_to_group("pedestrian")
	collision_layer = 2
	collision_mask = 3

func set_route(points: Array[Vector3]) -> void:
	route = points.duplicate()
	waypoint_index = 0
	route_direction = 1

func _physics_process(delta: float) -> void:
	var player := _get_player()
	if player != null:
		var player_offset := player.global_position - global_position
		player_offset.y = 0.0
		var player_distance := player_offset.length()
		if player_distance <= player_reaction_radius:
			player_reaction_active = true
			if player_distance <= player_pause_radius:
				_face_direction(player_offset, delta)
				_stop_horizontal()
				_apply_gravity(delta)
				move_and_slide()
				return
		else:
			player_reaction_active = false

	if route.size() < 2:
		_stop_horizontal()
		_apply_gravity(delta)
		move_and_slide()
		return

	if endpoint_pause_timer > 0.0:
		endpoint_pause_timer = maxf(endpoint_pause_timer - delta, 0.0)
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
			endpoint_pause_timer = endpoint_pause_duration
		elif waypoint_index == 0:
			route_direction = 1
			endpoint_pause_timer = endpoint_pause_duration
		waypoint_index += route_direction
		target = route[waypoint_index]
		offset = target - global_position
		offset.y = 0.0

	var desired_direction := offset.normalized()
	desired_direction += _calculate_pedestrian_separation()
	if player_reaction_active and player != null:
		var away_from_player := global_position - player.global_position
		away_from_player.y = 0.0
		if away_from_player.length_squared() > 0.01:
			desired_direction += away_from_player.normalized() * 0.8

	if desired_direction.length_squared() > 0.01:
		desired_direction = desired_direction.normalized()
		velocity.x = move_toward(velocity.x, desired_direction.x * walk_speed, steering_response * delta)
		velocity.z = move_toward(velocity.z, desired_direction.z * walk_speed, steering_response * delta)
		_face_direction(desired_direction, delta)
	else:
		_stop_horizontal()

	_apply_gravity(delta)
	move_and_slide()

func _get_player() -> Node3D:
	var candidate := get_tree().get_first_node_in_group("player")
	if candidate is Node3D:
		return candidate as Node3D
	return null

func _calculate_pedestrian_separation() -> Vector3:
	var separation := Vector3.ZERO
	for other in get_tree().get_nodes_in_group("pedestrian"):
		if other == self or not other is Node3D:
			continue
		var offset := global_position - (other as Node3D).global_position
		offset.y = 0.0
		var distance := offset.length()
		if distance > 0.05 and distance < pedestrian_separation_radius:
			var strength := 1.0 - distance / pedestrian_separation_radius
			separation += offset.normalized() * strength * 1.25
	return separation

func _face_direction(direction: Vector3, delta: float) -> void:
	var flat_direction := direction
	flat_direction.y = 0.0
	if flat_direction.length_squared() <= 0.01:
		return
	var target_yaw := atan2(-flat_direction.x, -flat_direction.z)
	body_mesh.rotation.y = lerp_angle(body_mesh.rotation.y, target_yaw, minf(delta * steering_response, 1.0))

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
