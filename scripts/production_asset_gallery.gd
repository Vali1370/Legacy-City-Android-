extends Node3D

const INDEX_PATH := "res://assets/production/asset-index.json"
const COLUMNS := 8
const CELL_SPACING := 9.0
const MODEL_TARGET_HEIGHT := 3.8

func _ready() -> void:
	_build_gallery_environment()
	_load_asset_index()

func _build_gallery_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.055, 0.075, 0.095)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.62, 0.68)
	environment.ambient_light_energy = 0.8
	world_env.environment = environment
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	add_child(sun)
	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 78.0, 105.0)
	camera.rotation_degrees = Vector3(-35.0, 0.0, 0.0)
	camera.current = true
	camera.fov = 58.0
	add_child(camera)
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(240.0, 240.0)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.12, 0.14, 0.16)
	floor_material.roughness = 0.95
	var floor := MeshInstance3D.new()
	floor.mesh = floor_mesh
	floor.material_override = floor_material
	floor.position.y = -0.08
	add_child(floor)

func _load_asset_index() -> void:
	if not FileAccess.file_exists(INDEX_PATH):
		push_error("Asset index missing. Run Acquire free CC0 production models workflow first.")
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH))
	if not parsed is Dictionary:
		push_error("Asset index JSON is invalid.")
		return
	var assets: Array = parsed.get("assets", [])
	for index in range(assets.size()):
		_add_gallery_asset(assets[index], index)
	print("Production asset gallery loaded ", assets.size(), " candidate models.")

func _add_gallery_asset(entry: Dictionary, index: int) -> void:
	var resource_path: String = str(entry.get("path", ""))
	if resource_path.is_empty():
		return
	var packed := load(resource_path) as PackedScene
	if packed == null:
		push_warning("Could not import candidate model: " + resource_path)
		return
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_warning("GLB root is not Node3D: " + resource_path)
		return
	var dimensions: Array = entry.get("dimensions_m", [])
	var largest_dimension := 2.0
	if dimensions.size() >= 3:
		largest_dimension = maxf(float(dimensions[0]), maxf(float(dimensions[1]), float(dimensions[2])))
	var scale_factor := clampf(MODEL_TARGET_HEIGHT / maxf(largest_dimension, 0.1), 0.08, 3.0)
	instance.scale = Vector3.ONE * scale_factor
	var column := index % COLUMNS
	var row := floori(float(index) / float(COLUMNS))
	instance.position = Vector3((float(column) - float(COLUMNS - 1) * 0.5) * CELL_SPACING, 0.0, (float(row) - 7.0) * CELL_SPACING)
	add_child(instance)
	var label := Label3D.new()
	label.text = str(entry.get("name", entry.get("id", "Unknown"))) + "\n" + str(entry.get("triangles", 0)) + " tris"
	label.font_size = 30
	label.pixel_size = 0.004
	label.position = instance.position + Vector3(0.0, 5.2, 0.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)
