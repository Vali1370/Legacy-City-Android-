extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/mobile_hud.tscn")
const VEHICLE_SCENE: PackedScene = preload("res://scenes/vehicle.tscn")
const TRAFFIC_SCENE: PackedScene = preload("res://scenes/traffic_vehicle.tscn")
const PEDESTRIAN_SCENE: PackedScene = preload("res://scenes/pedestrian.tscn")
const TRAFFIC_SIGNAL_SCENE: PackedScene = preload("res://scenes/traffic_signal_controller.tscn")
const MISSION_MANAGER_SCRIPT = preload("res://scripts/mission_manager.gd")
const WANTED_MANAGER_SCRIPT = preload("res://scripts/wanted_manager.gd")
const PBR_LIBRARY = preload("res://scripts/pbr_material_library.gd")

var rng := RandomNumberGenerator.new()
var production_materials: Dictionary = {}
var building_window_transforms: Array[Transform3D] = []
var rooftop_unit_transforms: Array[Transform3D] = []
var storefront_glass_transforms: Array[Transform3D] = []
var storefront_door_transforms: Array[Transform3D] = []
var storefront_sign_transforms: Array[Transform3D] = []
var storefront_awning_transforms: Array[Transform3D] = []

func _ready() -> void:
	rng.seed = 73421
	production_materials = PBR_LIBRARY.load_materials("res://production_assets/asset-manifest.json", ["asphalt", "sidewalk_paving", "building_facade", "brick", "plaster", "concrete", "stone", "grass"])
	print("Production PBR materials loaded: ", production_materials.size())
	_setup_environment()
	_create_ground()
	_create_roads()
	_create_city_blocks()
	_create_city_details()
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
	_add_box(self, Vector3(0.0, -0.25, 0.0), Vector3(240.0, 0.5, 240.0), Color(0.19, 0.25, 0.20), true, _get_pbr_material("grass"))

func _create_roads() -> void:
	var asphalt := Color(0.105, 0.12, 0.135)
	var sidewalk := Color(0.42, 0.43, 0.42)
	for road_index in range(-3, 4):
		var offset := float(road_index) * 32.0
		_add_box(self, Vector3(offset, 0.025, 0.0), Vector3(8.5, 0.08, 240.0), asphalt, false, _get_pbr_material("asphalt"))
		_add_box(self, Vector3(0.0, 0.026, offset), Vector3(240.0, 0.08, 8.5), asphalt, false, _get_pbr_material("asphalt"))
		_add_box(self, Vector3(offset - 5.0, 0.035, 0.0), Vector3(1.0, 0.12, 240.0), sidewalk, false, _get_pbr_material("sidewalk_paving"))
		_add_box(self, Vector3(offset + 5.0, 0.035, 0.0), Vector3(1.0, 0.12, 240.0), sidewalk, false, _get_pbr_material("sidewalk_paving"))
		_add_box(self, Vector3(0.0, 0.035, offset - 5.0), Vector3(240.0, 0.12, 1.0), sidewalk, false, _get_pbr_material("sidewalk_paving"))
		_add_box(self, Vector3(0.0, 0.035, offset + 5.0), Vector3(240.0, 0.12, 1.0), sidewalk, false, _get_pbr_material("sidewalk_paving"))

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

	_create_building_detail_batches()

func _add_building(position_3d: Vector3, size_3d: Vector3, color: Color) -> void:
	var facade_roles: Array[String] = ["building_facade", "brick", "plaster", "concrete", "stone"]
	var facade_role: String = facade_roles[rng.randi_range(0, facade_roles.size() - 1)]
	_add_box(self, position_3d, size_3d, color, true, _get_pbr_material(facade_role))
	_collect_building_windows(position_3d, size_3d)
	_collect_storefronts(position_3d, size_3d)
	if size_3d.y > 15.0:
		var roof_origin := position_3d + Vector3(0.0, size_3d.y * 0.5 + 0.65, 0.0)
		rooftop_unit_transforms.append(Transform3D(Basis.from_scale(Vector3(2.2, 1.0, 1.5)), roof_origin))
	if size_3d.y > 18.0:
		var roof_size := Vector3(size_3d.x * 0.28, 1.2, size_3d.z * 0.28)
		var roof_position := position_3d + Vector3(size_3d.x * 0.18, size_3d.y * 0.5 + 0.6, 0.0)
		_add_box(self, roof_position, roof_size, color.darkened(0.22), false)


func _collect_building_windows(center: Vector3, dimensions: Vector3) -> void:
	var rows := clampi(floori(dimensions.y / 4.0), 1, 6)
	var columns_z_face := clampi(floori(dimensions.x / 3.0), 2, 6)
	var columns_x_face := clampi(floori(dimensions.z / 3.0), 2, 6)
	for row in range(rows):
		var y: float = center.y - dimensions.y * 0.5 + 2.4 + float(row) * 3.25
		if y > center.y + dimensions.y * 0.5 - 1.0:
			continue
		for column in range(columns_z_face):
			var x: float = center.x - dimensions.x * 0.5 + (float(column) + 0.5) * dimensions.x / float(columns_z_face)
			for side in [-1.0, 1.0]:
				var z: float = center.z + side * (dimensions.z * 0.5 + 0.065)
				building_window_transforms.append(Transform3D(Basis.from_scale(Vector3(1.05, 1.35, 0.10)), Vector3(x, y, z)))
		for column in range(columns_x_face):
			var z: float = center.z - dimensions.z * 0.5 + (float(column) + 0.5) * dimensions.z / float(columns_x_face)
			for side in [-1.0, 1.0]:
				var x: float = center.x + side * (dimensions.x * 0.5 + 0.065)
				var rotation := Basis(Vector3.UP, PI * 0.5)
				var scale := Basis.from_scale(Vector3(0.10, 1.35, 1.05))
				building_window_transforms.append(Transform3D(rotation * scale, Vector3(x, y, z)))

func _create_building_detail_batches() -> void:
	var window_mesh := BoxMesh.new()
	window_mesh.size = Vector3.ONE
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.12, 0.22, 0.29)
	window_material.metallic = 0.28
	window_material.roughness = 0.24
	window_material.emission_enabled = true
	window_material.emission = Color(0.035, 0.07, 0.10)
	window_material.emission_energy_multiplier = 0.35
	_add_multimesh_batch("BuildingWindows", window_mesh, window_material, building_window_transforms)

	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3.ONE
	var roof_material := StandardMaterial3D.new()
	roof_material.albedo_color = Color(0.25, 0.27, 0.28)
	roof_material.roughness = 0.92
	_add_multimesh_batch("RooftopHVAC", roof_mesh, roof_material, rooftop_unit_transforms)

	var glass_mesh := BoxMesh.new()
	glass_mesh.size = Vector3.ONE
	var glass_material := StandardMaterial3D.new()
	glass_material.albedo_color = Color(0.055, 0.18, 0.23)
	glass_material.metallic = 0.38
	glass_material.roughness = 0.2
	glass_material.emission_enabled = true
	glass_material.emission = Color(0.015, 0.045, 0.055)
	glass_material.emission_energy_multiplier = 0.4
	_add_multimesh_batch("StorefrontGlass", glass_mesh, glass_material, storefront_glass_transforms)

	var door_mesh := BoxMesh.new()
	door_mesh.size = Vector3.ONE
	var door_material := StandardMaterial3D.new()
	door_material.albedo_color = Color(0.12, 0.105, 0.085)
	door_material.roughness = 0.58
	_add_multimesh_batch("StorefrontDoors", door_mesh, door_material, storefront_door_transforms)

	var sign_mesh := BoxMesh.new()
	sign_mesh.size = Vector3.ONE
	var sign_material := StandardMaterial3D.new()
	sign_material.albedo_color = Color(0.55, 0.28, 0.12)
	sign_material.roughness = 0.72
	_add_multimesh_batch("StorefrontSignPanels", sign_mesh, sign_material, storefront_sign_transforms)

	var awning_mesh := BoxMesh.new()
	awning_mesh.size = Vector3.ONE
	var awning_material := StandardMaterial3D.new()
	awning_material.albedo_color = Color(0.18, 0.31, 0.32)
	awning_material.roughness = 0.82
	_add_multimesh_batch("StorefrontAwnings", awning_mesh, awning_material, storefront_awning_transforms)


func _collect_storefronts(center: Vector3, dimensions: Vector3) -> void:
	if dimensions.y < 8.0:
		return
	var panel_width_x := minf(3.2, dimensions.x * 0.30)
	var panel_width_z := minf(3.2, dimensions.z * 0.30)
	var door_width := 1.0
	var door_height := 2.45
	var glass_height := 2.15
	var facade_y := 1.55
	var sign_y := 3.05
	for side in [-1.0, 1.0]:
		var z: float = center.z + side * (dimensions.z * 0.5 + 0.09)
		for offset in [-1.0, 1.0]:
			var x: float = center.x + offset * dimensions.x * 0.23
			storefront_glass_transforms.append(Transform3D(Basis.from_scale(Vector3(panel_width_x, glass_height, 0.12)), Vector3(x, facade_y, z)))
		storefront_door_transforms.append(Transform3D(Basis.from_scale(Vector3(door_width, door_height, 0.16)), Vector3(center.x, door_height * 0.5, z + side * 0.025)))
		storefront_sign_transforms.append(Transform3D(Basis.from_scale(Vector3(dimensions.x * 0.78, 0.62, 0.22)), Vector3(center.x, sign_y, z)))
		storefront_awning_transforms.append(Transform3D(Basis.from_scale(Vector3(dimensions.x * 0.82, 0.16, 0.85)), Vector3(center.x, 2.75, z + side * 0.42)))

	for side in [-1.0, 1.0]:
		var x: float = center.x + side * (dimensions.x * 0.5 + 0.09)
		var rotation := Basis(Vector3.UP, PI * 0.5)
		for offset in [-1.0, 1.0]:
			var z: float = center.z + offset * dimensions.z * 0.23
			var glass_basis := rotation * Basis.from_scale(Vector3(0.12, glass_height, panel_width_z))
			storefront_glass_transforms.append(Transform3D(glass_basis, Vector3(x, facade_y, z)))
		var door_basis := rotation * Basis.from_scale(Vector3(0.16, door_height, door_width))
		storefront_door_transforms.append(Transform3D(door_basis, Vector3(x + side * 0.025, door_height * 0.5, center.z)))
		var sign_basis := rotation * Basis.from_scale(Vector3(0.22, 0.62, dimensions.z * 0.78))
		storefront_sign_transforms.append(Transform3D(sign_basis, Vector3(x, sign_y, center.z)))
		var awning_basis := rotation * Basis.from_scale(Vector3(0.85, 0.16, dimensions.z * 0.82))
		storefront_awning_transforms.append(Transform3D(awning_basis, Vector3(x + side * 0.42, 2.75, center.z)))

func _create_city_details() -> void:
	var road_marking_transforms: Array[Transform3D] = []
	for dash_index in range(-13, 14):
		var along := float(dash_index) * 8.0
		road_marking_transforms.append(Transform3D(Basis.from_scale(Vector3(0.14, 0.025, 3.2)), Vector3(0.0, 0.085, along)))
		road_marking_transforms.append(Transform3D(Basis.from_scale(Vector3(3.2, 0.025, 0.14)), Vector3(along, 0.086, 0.0)))
	var marking_mesh := BoxMesh.new()
	marking_mesh.size = Vector3.ONE
	var marking_material := StandardMaterial3D.new()
	marking_material.albedo_color = Color(0.88, 0.76, 0.38)
	marking_material.roughness = 0.8
	_add_multimesh_batch("RoadCenterMarkings", marking_mesh, marking_material, road_marking_transforms)

	var lamp_pole_transforms: Array[Transform3D] = []
	var lamp_head_transforms: Array[Transform3D] = []
	for side in [-1.0, 1.0]:
		for index in range(-3, 4):
			var z: float = float(index) * 32.0 + 14.0
			var position := Vector3(side * 5.0, 0.0, z)
			lamp_pole_transforms.append(Transform3D(Basis.from_scale(Vector3(0.13, 5.6, 0.13)), position + Vector3(0.0, 2.8, 0.0)))
			lamp_head_transforms.append(Transform3D(Basis.from_scale(Vector3(1.15, 0.16, 0.28)), position + Vector3(-side * 0.42, 5.55, 0.0)))
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.065
	pole_mesh.bottom_radius = 0.11
	pole_mesh.height = 1.0
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.12, 0.14, 0.16)
	_add_multimesh_batch("StreetLightPoles", pole_mesh, pole_material, lamp_pole_transforms)
	var lamp_mesh := BoxMesh.new()
	lamp_mesh.size = Vector3.ONE
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(0.82, 0.78, 0.60)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(0.45, 0.34, 0.16)
	lamp_material.emission_energy_multiplier = 0.65
	_add_multimesh_batch("StreetLightHeads", lamp_mesh, lamp_material, lamp_head_transforms)

	var trunk_transforms: Array[Transform3D] = []
	var canopy_transforms: Array[Transform3D] = []
	for side in [-1.0, 1.0]:
		for index in range(-3, 4):
			var x: float = float(index) * 32.0 + 14.0
			var base := Vector3(x, 0.0, side * 5.0)
			trunk_transforms.append(Transform3D(Basis.from_scale(Vector3(0.32, 2.2, 0.32)), base + Vector3(0.0, 1.1, 0.0)))
			canopy_transforms.append(Transform3D(Basis.from_scale(Vector3(2.2, 2.8, 2.2)), base + Vector3(0.0, 3.0, 0.0)))
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.32
	trunk_mesh.bottom_radius = 0.42
	trunk_mesh.height = 1.0
	var trunk_material := StandardMaterial3D.new()
	trunk_material.albedo_color = Color(0.25, 0.17, 0.10)
	_add_multimesh_batch("StreetTreesTrunks", trunk_mesh, trunk_material, trunk_transforms)
	var canopy_mesh := SphereMesh.new()
	canopy_mesh.radius = 1.0
	canopy_mesh.height = 2.0
	var canopy_material := StandardMaterial3D.new()
	canopy_material.albedo_color = Color(0.13, 0.29, 0.17)
	canopy_material.roughness = 0.95
	_add_multimesh_batch("StreetTreesCanopies", canopy_mesh, canopy_material, canopy_transforms)

func _add_multimesh_batch(batch_name: String, mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var multi_mesh := MultiMesh.new()
	multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
	multi_mesh.mesh = mesh
	multi_mesh.instance_count = transforms.size()
	for index in range(transforms.size()):
		multi_mesh.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = batch_name
	instance.multimesh = multi_mesh
	instance.material_override = material
	add_child(instance)

func _get_pbr_material(role: String) -> Material:
	return production_materials.get(role) as Material

func _add_box(parent: Node3D, position_3d: Vector3, size_3d: Vector3, color: Color, with_collision: bool, material_override: Material = null) -> void:
	var material: Material = material_override
	if material == null:
		var fallback := StandardMaterial3D.new()
		fallback.albedo_color = color
		fallback.roughness = 0.88
		material = fallback

	if material_override != null and material is StandardMaterial3D:
		var tiled_material := (material as StandardMaterial3D).duplicate() as StandardMaterial3D
		tiled_material.uv1_scale = Vector3(
			maxf(size_3d.x / 3.0, 1.0),
			maxf(size_3d.y / 3.0, 1.0),
			maxf(size_3d.z / 3.0, 1.0)
		)
		material = tiled_material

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
