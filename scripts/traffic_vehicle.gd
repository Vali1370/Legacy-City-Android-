extends CharacterBody3D

@export var cruise_speed: float = 7.5
@export var min_z: float = -108.0
@export var max_z: float = 108.0
@export var travel_sign: int = -1

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

func _ready() -> void:
	add_to_group("traffic_vehicles")
	rotation.y = PI if travel_sign > 0 else 0.0

func _physics_process(delta: float) -> void:
	if travel_sign < 0 and global_position.z <= min_z:
		travel_sign = 1
		rotation.y = PI
	elif travel_sign > 0 and global_position.z >= max_z:
		travel_sign = -1
		rotation.y = 0.0

	velocity.x = 0.0
	velocity.z = float(travel_sign) * cruise_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
