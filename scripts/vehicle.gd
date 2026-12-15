extends CharacterBody3D

@export var acceleration: float = 12.0
@export var braking: float = 20.0
@export var max_forward_speed: float = 17.0
@export var max_reverse_speed: float = 6.0
@export var steering_rate: float = 1.45

var current_speed: float = 0.0

func _ready() -> void:
	add_to_group("drivable_vehicles")

func drive(input_vector: Vector2, delta: float) -> void:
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
