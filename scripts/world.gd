extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/mobile_hud.tscn")
const VEHICLE_SCENE: PackedScene = preload("res://scenes/vehicle.tscn")

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 73421
	_setup_environment()
	_create_ground()
	_create_roads()
	_create_city_blocks()

	var vehicle := VEHICLE_SCENE.instantiate() as Node3D
	vehicle.position = Vector3(0.0, 0.2, 5.5)
	add_child(vehicle)

	var player := PLAYER_SCENE.instantiate() as CharacterBody3D
	player.position = Vector3(0.0, 0.1, 10.0)
	add_child(player)

	var hud := HUD_SCENE.instantiate()
	add_child(hud)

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
