extends Node3D
## Prototype signal for the central north-south road and one marked pedestrian crossing.

@export var green_duration: float = 12.0
@export var yellow_duration: float = 2.0
@export var all_red_duration: float = 1.5
@export var pedestrian_walk_duration: float = 6.0

enum Phase { NORTH_SOUTH_GREEN, NORTH_SOUTH_YELLOW, ALL_RED_BEFORE_WALK, PEDESTRIAN_WALK, ALL_RED_AFTER_WALK }
var phase: Phase = Phase.NORTH_SOUTH_GREEN
var phase_time_left: float = 12.0
var red_lamp: MeshInstance3D
var yellow_lamp: MeshInstance3D
var green_lamp: MeshInstance3D
var pedestrian_lamp: MeshInstance3D

func _ready() -> void:
	add_to_group("traffic_signal_controller")
	phase_time_left = green_duration
	_build_signal_visual()

func _process(delta: float) -> void:
	phase_time_left -= delta
	if phase_time_left <= 0.0:
		_advance_phase()
	_update_lamps()

func is_green_for(travel_sign: int) -> bool:
	return travel_sign != 0 and phase == Phase.NORTH_SOUTH_GREEN

func is_pedestrian_walk() -> bool:
	return phase == Phase.PEDESTRIAN_WALK

func _advance_phase() -> void:
	match phase:
		Phase.NORTH_SOUTH_GREEN:
			phase = Phase.NORTH_SOUTH_YELLOW
			phase_time_left = yellow_duration
		Phase.NORTH_SOUTH_YELLOW:
			phase = Phase.ALL_RED_BEFORE_WALK
			phase_time_left = all_red_duration
		Phase.ALL_RED_BEFORE_WALK:
			phase = Phase.PEDESTRIAN_WALK
			phase_time_left = pedestrian_walk_duration
		Phase.PEDESTRIAN_WALK:
			phase = Phase.ALL_RED_AFTER_WALK
			phase_time_left = all_red_duration
		Phase.ALL_RED_AFTER_WALK:
			phase = Phase.NORTH_SOUTH_GREEN
			phase_time_left = green_duration

func _build_signal_visual() -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.09
	pole_mesh.bottom_radius = 0.12
	pole_mesh.height = 4.2
	pole.mesh = pole_mesh
	pole.position = Vector3(-6.3, 2.1, -6.3)
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.12, 0.13, 0.14)
	pole.material_override = pole_material
	add_child(pole)

	var housing := MeshInstance3D.new()
	var housing_mesh := BoxMesh.new()
	housing_mesh.size = Vector3(0.55, 1.55, 0.42)
	housing.mesh = housing_mesh
	housing.position = Vector3(-6.3, 4.45, -6.3)
	var housing_material := StandardMaterial3D.new()
	housing_material.albedo_color = Color(0.035, 0.04, 0.045)
	housing.material_override = housing_material
	add_child(housing)

	red_lamp = _make_lamp(Vector3(-6.3, 4.95, -6.06), Color(0.9, 0.04, 0.025))
	yellow_lamp = _make_lamp(Vector3(-6.3, 4.45, -6.06), Color(1.0, 0.55, 0.02))
	green_lamp = _make_lamp(Vector3(-6.3, 3.95, -6.06), Color(0.05, 0.9, 0.18))

	var ped_housing := MeshInstance3D.new()
	var ped_box := BoxMesh.new()
	ped_box.size = Vector3(0.38, 0.62, 0.32)
	ped_housing.mesh = ped_box
	ped_housing.position = Vector3(-5.72, 2.55, -5.0)
	var ped_material := StandardMaterial3D.new()
	ped_material.albedo_color = Color(0.035, 0.04, 0.045)
	ped_housing.material_override = ped_material
	add_child(ped_housing)
	pedestrian_lamp = _make_lamp(Vector3(-5.72, 2.55, -4.81), Color(0.08, 0.95, 0.3))
	_update_lamps()

func _make_lamp(lamp_position: Vector3, lamp_color: Color) -> MeshInstance3D:
	var lamp := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.16
	sphere.height = 0.32
	lamp.mesh = sphere
	lamp.position = lamp_position
	var material := StandardMaterial3D.new()
	material.albedo_color = lamp_color
	material.emission_enabled = true
	material.emission = lamp_color
	material.emission_energy_multiplier = 0.0
	lamp.material_override = material
	add_child(lamp)
	return lamp

func _update_lamps() -> void:
	if red_lamp == null:
		return
	var all_red := phase == Phase.ALL_RED_BEFORE_WALK or phase == Phase.PEDESTRIAN_WALK or phase == Phase.ALL_RED_AFTER_WALK
	_set_lamp(red_lamp, all_red)
	_set_lamp(yellow_lamp, phase == Phase.NORTH_SOUTH_YELLOW)
	_set_lamp(green_lamp, phase == Phase.NORTH_SOUTH_GREEN)
	_set_lamp(pedestrian_lamp, phase == Phase.PEDESTRIAN_WALK)

func _set_lamp(lamp: MeshInstance3D, enabled: bool) -> void:
	var material := lamp.material_override as StandardMaterial3D
	if material:
		material.emission_energy_multiplier = 1.8 if enabled else 0.0
