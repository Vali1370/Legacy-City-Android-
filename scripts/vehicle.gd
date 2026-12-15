extends CharacterBody3D

@export var acceleration: float = 12.0
@export var braking: float = 20.0
@export var max_forward_speed: float = 17.0
@export var max_reverse_speed: float = 6.0
@export var steering_rate: float = 1.45
@export var crime_speed_threshold: float = 5.2

var current_speed: float = 0.0
var crime_report_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("drivable_vehicles")
	collision_mask = 3

func drive(input_vector: Vector2, delta: float) -> void:
	if crime_report_cooldown > 0.0:
		crime_report_cooldown = maxf(crime_report_cooldown - delta, 0.0)
	var throttle := -input_vector.y
	var target_speed := 0.0
	if throttle > 0.1:
		target_speed = max_forward_speed * throttle
	elif throttle < -0.1:
		target_speed = -max_reverse_speed * -throttle

	var rate := acceleration if absf(target_speed) > absf(current_speed) else braking
	current_speed = move_toward(current_speed, target_speed, rate * delta)

	if absf(current_speed) > 0.15:
		var steering_strength := clampf(absf(current_speed) / max_forward_speed, 0.18, 1.0)
		var reverse_sign := 1.0 if current_speed >= 0.0 else -1.0
		rotation.y -= input_vector.x * steering_rate * steering_strength * reverse_sign * delta

	var forward := -global_basis.z
	velocity.x = forward.x * current_speed
	velocity.z = forward.z * current_speed
	velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
	move_and_slide()
	_check_crime_collisions()

func _check_crime_collisions() -> void:
	if crime_report_cooldown > 0.0 or absf(current_speed) < crime_speed_threshold:
		return
	for collision_index in range(get_slide_collision_count()):
		var collider := get_slide_collision(collision_index).get_collider()
		if not collider is Node:
			continue
		var severity := 0
		var reason := ""
		if (collider as Node).is_in_group("pedestrian"):
			severity = 2
			reason = "Pedestrian collision reported"
		elif (collider as Node).is_in_group("traffic_vehicles"):
			severity = 1
			reason = "Reckless driving reported"
		if severity > 0:
			var manager := get_tree().get_first_node_in_group("wanted_manager")
			if manager != null:
				manager.call("report_crime", severity, reason)
			crime_report_cooldown = 3.0
			return
