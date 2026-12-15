extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/mobile_hud.tscn")
const VEHICLE_SCENE: PackedScene = preload("res://scenes/vehicle.tscn")
const TRAFFIC_SCENE: PackedScene = preload("res://scenes/traffic_vehicle.tscn")
const PEDESTRIAN_SCENE: PackedScene = preload("res://scenes/pedestrian.tscn")
const TRAFFIC_SIGNAL_SCENE: PackedScene = preload("res://scenes/traffic_signal_controller.tscn")
const MISSION_MANAGER_SCRIPT = preload("res://scripts/mission_manager.gd")
const WANTED_MANAGER_SCRIPT = preload("res://scripts/wanted_manager.gd")

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 73421
	_setup_environment()
	_create_ground()
	_create_roads()
	_create_city_blocks()
	_spawn_player_vehicle()
	_spawn_traffic_signal()
	_spawn_traffic()
	_create_crosswalk_markings()
	_spawn_pedestrians()
	_spawn_mission_manager()
	_spawn_wanted_manager()

	var player := PLAYER_SCENE.instantiate() as CharacterBody3D
	player.position = Vector3(0.0, 0.1, 10.0)
	add_child(player)

	var hud := HUD_SCENE.instantiate()
	add_child(hud)

func _spawn_mission_manager() -> void:
	var mission_manager := Node3D.new()
	mission_manager.set_script(MISSION_MANAGER_SCRIPT)
	add_child(mission_manager)

func _spawn_wanted_manager() -> void:
	var wanted_manager := Node3D.new()
	wanted_manager.set_script(WANTED_MANAGER_SCRIPT)
	add_child(wanted_manager)

func _spawn_player_vehicle() -> void:
	var vehicle := VEHICLE_SCENE.instantiate() as Node3D
	vehicle.position = Vector3(0.0, 0.2, 5.5)
	add_child(vehicle)

func _spawn_traffic_signal() -> void:
	var signal_controller := TRAFFIC_SIGNAL_SCENE.instantiate()
	add_child(signal_controller)

func _spawn_traffic() -> void:
	for lane_x in [-2.15, 2.15]:
		for start_z in [-88.0, -28.0, 52.0]:
			var traffic_car := TRAFFIC_SCENE.instantiate() as CharacterBody3D
			traffic_car.position = Vector3(lane_x, 0.1, start_z)
			traffic_car.set("travel_sign", 1 if lane_x < 0.0 else -1)
			add_child(traffic_car)

func _create_crosswalk_markings() -> void:
	var stripe_color := Color(0.88, 0.89, 0.86)
	for stripe_index in range(7):
		var stripe_x := -3.6 + float(stripe_index) * 1.2
		_add_box(self, Vector3(stripe_x, 0.09, -5.65), Vector3(0.62, 0.025, 0.42), stripe_color, false)

func _spawn_pedestrians() -> void:
	var routes: Array[Array] = [
		[Vector3(-5.65, 0.08, -105.0), Vector3(-5.65, 0.08, 105.0)],
		[Vector3(5.65, 0.08, 105.0), Vector3(5.65, 0.08, -105.0)],
		[Vector3(-105.0, 0.08, -5.65), Vector3(105.0, 0.08, -5.65)],
		[Vector3(105.0, 0.08, 5.65), Vector3(-105.0, 0.08, 5.65)]
	]
	var crossing_route: Array[Vector3] = [
		Vector3(-5.65, 0.08, -5.65),
		Vector3(5.65, 0.08, -5.65)
	]
	var crossing_pedestrian := PEDESTRIAN_SCENE.instantiate() as CharacterBody3D
	crossing_pedestrian.position = crossing_route[0]
	crossing_pedestrian.set("requires_crossing_signal", true)
	add_child(crossing_pedestrian)
	crossing_pedestrian.call("set_route", crossing_route)

	for route_index in range(routes.size()):
		var route: Array[Vector3] = routes[route_index]
		for walker_index in range(2):
			var pedestrian := PEDESTRIAN_SCENE.instantiate() as CharacterBody3D
			var start_point: Vector3 = route[0].lerp(route[1], 0.18 + float(walker_index) * 0.58)
			pedestrian.position = start_point
			add_child(pedestrian)
			pedestrian.call("set_route", route)

func _setup_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.16, 0.34, 0.55)
	sky_material.sky_horizon_color = Color(0.72, 0.78, 0.82)
	sky_material.ground_bottom_color = Color(0.16, 0.18, 0.20)
	sky_material.ground_horizon_color = Color(0.52, 0.56, 0.58)
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.75
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)

func _create_ground() -> void:
	_add_box(self, Vector3(0.0, -0.25, 0.0), Vector3(240.0, 0.5, 240.0), Color(0.19, 0.25, 0.20), true)

func _create_roads() -> void:
	var asphalt := Color(0.105, 0.12, 0.135)
	var sidewalk := Color(0.42, 0.43, 0.42)
	for road_index in range(-3, 4):
		var offset := float(road_index) * 32.0
		_add_box(self, Vector3(offset, 0.025, 0.0), Vector3(8.5, 0.08, 240.0), asphalt, false)
		_add_box(self, Vector3(0.0, 0.026, offset), Vector3(240.0, 0.08, 8.5), asphalt, false)
		_add_box(self, Vector3(offset - 5.0, 0.035, 0.0), Vector3(1.0, 0.12, 240.0), sidewalk, false)
		_add_box(self, Vector3(offset + 5.0, 0.035, 0.0), Vector3(1.0, 0.12, 240.0), sidewalk, false)
		_add_box(self, Vector3(0.0, 0.035, offset - 5.0), Vector3(240.0, 0.12, 1.0), sidewalk, false)
		_add_box(self, Vector3(0.0, 0.035, offset + 5.0), Vector3(240.0, 0.12, 1.0), sidewalk, false)

func _create_city_blocks() -> void:
	var facade_colors: Array[Color] = [
		Color(0.48, 0.49, 0.48),
		Color(0.58, 0.52, 0.43),
		Color(0.38, 0.45, 0.49),
		Color(0.55, 0.56, 0.52),
		Color(0.42, 0.43, 0.46)
	]

	for grid_x in range(-4, 4):
		for grid_z in range(-4, 4):
			var center_x := float(grid_x) * 32.0 + 16.0
			var center_z := float(grid_z) * 32.0 + 16.0
			var width := rng.randf_range(12.0, 20.0)
			var depth := rng.randf_range(12.0, 20.0)
			var height := rng.randf_range(9.0, 31.0)
			var jitter_x := rng.randf_range(-3.0, 3.0)
			var jitter_z := rng.randf_range(-3.0, 3.0)
			var color: Color = facade_colors[rng.randi_range(0, facade_colors.size() - 1)]
			_add_building(
				Vector3(center_x + jitter_x, height * 0.5, center_z + jitter_z),
				Vector3(width, height, depth),
				color
			)

func _add_building(position_3d: Vector3, size_3d: Vector3, color: Color) -> void:
	_add_box(self, position_3d, size_3d, color, true)
	if size_3d.y > 18.0:
		var roof_size := Vector3(size_3d.x * 0.28, 1.2, size_3d.z * 0.28)
		var roof_position := position_3d + Vector3(size_3d.x * 0.18, size_3d.y * 0.5 + 0.6, 0.0)
		_add_box(self, roof_position, roof_size, color.darkened(0.22), false)

func _add_box(parent: Node3D, position_3d: Vector3, size_3d: Vector3, color: Color, with_collision: bool) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88

	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size_3d
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = material
	mesh_instance.position = position_3d
	parent.add_child(mesh_instance)

	if with_collision:
		var body := StaticBody3D.new()
		body.position = position_3d
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size_3d
		collision.shape = shape
		body.add_child(collision)
		parent.add_child(body)
