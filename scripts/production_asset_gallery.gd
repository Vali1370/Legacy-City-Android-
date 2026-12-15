extends Node3D
## Visual review gallery for every acquired production GLB candidate.
## This scene deliberately does not approve assets; approval requires human review.

const MANIFEST_PATH := "res://production_assets/asset-manifest.json"
const COLUMNS := 6
const CELL_SPACING := 8.0
const TARGET_HEIGHT := 3.2

func _ready() -> void:
	_build_environment()
	_load_manifest_gallery()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.055, 0.075, 0.095)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.68, 0.72, 0.78)
	environment.ambient_light_energy = 0.9
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_energy = 1.8
	sun.shadow_enabled = true
	add_child(sun)

func _load_manifest_gallery() -> void:
	if not FileAccess.file_exists(MANIFEST_PATH):
		push_error("Production asset manifest is missing.")
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if not parsed is Dictionary:
		push_error("Production asset manifest is invalid JSON.")
		return

	var assets: Array = parsed.get("assets", [])
	var loaded := 0
	for index in range(assets.size()):
		if _add_gallery_asset(assets[index], index):
			loaded += 1
	_build_gallery_floor(assets.size())
	_position_review_camera(assets.size())
	print("Production review gallery: loaded ", loaded, " / ", assets.size(), " candidate assets.")
	print("Assets remain unapproved until visual, rig, scale, material and mobile checks are completed.")

func _add_gallery_asset(entry: Dictionary, index: int) -> bool:
	var resource_path := str(entry.get("path", ""))
	if resource_path.is_empty():
		return false
	var packed := load(resource_path) as PackedScene
	if packed == null:
		push_warning("Could not import candidate model: " + resource_path)
		return false
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_warning("GLB root is not Node3D: " + resource_path)
		return false

	var column := index % COLUMNS
	var row := floori(float(index) / float(COLUMNS))
	instance.position = Vector3((float(column) - float(COLUMNS - 1) * 0.5) * CELL_SPACING, 0.0, float(row) * CELL_SPACING)
	add_child(instance)

	var dimensions: Array = entry.get("dimensions_m", [])
	var largest_dimension := 2.0
	if dimensions.size() >= 3:
		largest_dimension = maxf(float(dimensions[0]), maxf(float(dimensions[1]), float(dimensions[2])))
	instance.scale = Vector3.ONE * clampf(TARGET_HEIGHT / maxf(largest_dimension, 0.1), 0.08, 3.0)

	var animation_player := _find_animation_player(instance)
	if animation_player != null:
		var animation_names := animation_player.get_animation_list()
		if not animation_names.is_empty():
			animation_player.play(animation_names[0])

	var label := Label3D.new()
	label.text = str(entry.get("name", entry.get("id", "Unknown"))) + "\n[" + str(entry.get("category", "uncategorized")) + "]"
	label.font_size = 28
	label.pixel_size = 0.004
	label.position = instance.position + Vector3(0.0, 4.5, 0.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)
	return true

func _build_gallery_floor(asset_count: int) -> void:
	var rows := maxi(1, ceili(float(asset_count) / float(COLUMNS)))
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(float(COLUMNS) * CELL_SPACING + 12.0, float(rows) * CELL_SPACING + 12.0)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.12, 0.14, 0.16)
	floor_material.roughness = 0.95
	var floor_instance := MeshInstance3D.new()
	floor_instance.mesh = floor_mesh
	floor_instance.material_override = floor_material
	floor_instance.position = Vector3(0.0, -0.08, float(rows - 1) * CELL_SPACING * 0.5)
	add_child(floor_instance)

func _position_review_camera(asset_count: int) -> void:
	var rows := maxi(1, ceili(float(asset_count) / float(COLUMNS)))
	var center := Vector3(0.0, 0.0, float(rows - 1) * CELL_SPACING * 0.5)
	var extent := maxf(float(rows) * CELL_SPACING, float(COLUMNS) * CELL_SPACING)
	var camera := Camera3D.new()
	camera.position = center + Vector3(0.0, extent * 0.72, extent * 0.92)
	camera.look_at(center, Vector3.UP)
	camera.current = true
	camera.fov = 58.0
	add_child(camera)

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null
