extends CharacterBody3D

@export var cruise_speed: float = 7.5
@export var min_z: float = -108.0
@export var max_z: float = 108.0
@export var travel_sign: int = -1
@export var stop_line_z: float = -7.0
@export var safe_headway: float = 6.0
@export var braking_distance: float = 9.0
@export var acceleration: float = 5.0
@export var braking: float = 11.0

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var current_speed: float = 0.0

func _ready() -> void:
	add_to_group("traffic_vehicles")
	rotation.y = PI if travel_sign > 0 else 0.0
	current_speed = cruise_speed

func _physics_process(delta: float) -> void:
	if travel_sign < 0 and global_position.z <= min_z:
		travel_sign = 1
		rotation.y = PI
	elif travel_sign > 0 and global_position.z >= max_z:
		travel_sign = -1
		rotation.y = 0.0

	var target_speed := cruise_speed
	if _must_stop_for_signal():
		target_speed = 0.0
	elif _has_vehicle_ahead():
		target_speed = 0.0

	var rate := braking if target_speed < current_speed else acceleration
	current_speed = move_toward(current_speed, target_speed, rate * delta)
	velocity.x = 0.0
	velocity.z = float(travel_sign) * current_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()

func _must_stop_for_signal() -> bool:
	var controller := get_tree().get_first_node_in_group("traffic_signal_controller")
	if controller == null or bool(controller.call("is_green_for", travel_sign)):
		return false
	var line_z := stop_line_z if travel_sign > 0 else -stop_line_z
	var distance_to_line := (line_z - global_position.z) * float(travel_sign)
	# Once the front of the car has entered the junction, let it clear.
	return distance_to_line >= 0.0 and distance_to_line <= braking_distance

func _has_vehicle_ahead() -> bool:
	for other in get_tree().get_nodes_in_group("traffic_vehicles"):
		if other == self or not is_instance_valid(other):
			continue
		if absf(other.global_position.x - global_position.x) > 1.0:
			continue
		if int(other.get("travel_sign")) != travel_sign:
			continue
		var gap: float = (other.global_position.z - global_position.z) * float(travel_sign)
		if gap > 0.0 and gap < safe_headway:
			return true
	return false
