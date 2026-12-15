extends Node3D
## Minimal two-phase controller for the prototype's north-south traffic.
## East-west traffic is not spawned yet; the second phase is a safe all-red interval.

@export var green_duration: float = 12.0
@export var all_red_duration: float = 1.5
@export var yellow_duration: float = 2.0

enum Phase { NORTH_SOUTH_GREEN, NORTH_SOUTH_YELLOW, ALL_RED }
var phase: Phase = Phase.NORTH_SOUTH_GREEN
var phase_time_left: float = 12.0
var red_lamp: MeshInstance3D
var yellow_lamp: MeshInstance3D
var green_lamp: MeshInstance3D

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
	# Both northbound and southbound lanes share this signal phase.
	return travel_sign != 0 and phase == Phase.NORTH_SOUTH_GREEN

func _advance_phase() -> void:
	match phase:
		Phase.NORTH_SOUTH_GREEN:
			phase = Phase.NORTH_SOUTH_YELLOW
			phase_time_left = yellow_duration
		Phase.NORTH_SOUTH_YELLOW:
			phase = Phase.ALL_RED
			phase_time_left = all_red_duration
		Phase.ALL_RED:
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
	pole.mesh.surface_material = pole_material
	add_child(pole)

	var housing := MeshInstance3D.new()
	var housing_mesh := BoxMesh.new()
	housing_mesh.size = Vector3(0.55, 1.55, 0.42)
	housing.mesh = housing_mesh
	housing.position = Vector3(-6.3, 4.45, -6.3)
	var housing_material := StandardMaterial3D.new()
	housing_material.albedo_color = Color(0.035, 0.04, 0.045)
	housing.mesh.surface_material = housing_material
	add_child(housing)

	red_lamp = _make_lamp(Vector3(-6.3, 4.95, -6.06), Color(0.9, 0.04, 0.025))
	yellow_lamp = _make_lamp(Vector3(-6.3, 4.45, -6.06), Color(1.0, 0.55, 0.02))
	green_lamp = _make_lamp(Vector3(-6.3, 3.95, -6.06), Color(0.05, 0.9, 0.18))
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
	lamp.mesh.surface_material = material
	add_child(lamp)
	return lamp

func _update_lamps() -> void:
	if red_lamp == null:
		return
	_set_lamp(red_lamp, phase == Phase.ALL_RED)
	_set_lamp(yellow_lamp, phase == Phase.NORTH_SOUTH_YELLOW)
	_set_lamp(green_lamp, phase == Phase.NORTH_SOUTH_GREEN)

func _set_lamp(lamp: MeshInstance3D, enabled: bool) -> void:
	var material := lamp.mesh.surface_get_material(0) as StandardMaterial3D
	if material:
		material.emission_energy_multiplier = 1.8 if enabled else 0.0
