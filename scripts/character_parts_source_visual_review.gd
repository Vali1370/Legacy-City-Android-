extends Node3D
## Render-only inspection of CharacterCreator body and separate clothing/hair GLBs.
## Clothing is intentionally NOT attached to the player: this checks source imports only.

const ITEMS := [
	{"path":"res://assets/production/characters/charactercreator/base_body_anim.glb","label":"BASE BODY"},
	{"path":"res://assets/production/characters/charactercreator/clothing_tshirt.glb","label":"T-SHIRT SOURCE"},
	{"path":"res://assets/production/characters/charactercreator/clothing_jeans.glb","label":"JEANS SOURCE"},
	{"path":"res://assets/production/characters/charactercreator/clothing_boots.glb","label":"BOOTS SOURCE"},
	{"path":"res://assets/production/characters/charactercreator/hair_short02.glb","label":"HAIR SOURCE"}
]
const OUTPUT_PATH := "res://artifacts/character_parts_review.png"

func _ready() -> void:
	_build_stage()
	var spacing := 2.4
	for i in range(ITEMS.size()):
		var item: Dictionary = ITEMS[i]
		var packed := load(str(item.path)) as PackedScene
		if packed == null:
			push_error("CHARACTER_PART_REVIEW_LOAD_FAIL | " + str(item.path))
			get_tree().quit(1)
			return
		var model := packed.instantiate() as Node3D
		if model == null:
			push_error("CHARACTER_PART_REVIEW_ROOT_FAIL | " + str(item.path))
			get_tree().quit(1)
			return
		model.position = Vector3((float(i) - 2.0) * spacing, 0.0, 0.0)
		if i == 0:
			model.scale = Vector3.ONE * 0.72
		else:
			model.scale = Vector3.ONE * 0.9
		add_child(model)
		var label := Label3D.new()
		label.text = str(item.label)
		label.font_size = 26
		label.pixel_size = 0.004
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.position = model.position + Vector3(0.0, 2.2, 0.0)
		add_child(label)
	_capture()

func _build_stage() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.045, 0.06, 0.08)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.82, 0.88)
	env.ambient_light_energy = 0.8
	world.environment = env
	add_child(world)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38.0, -25.0, 0.0)
	key.light_energy = 1.5
	key.shadow_enabled = true
	add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-12.0, 145.0, 0.0)
	fill.light_energy = 0.7
	add_child(fill)
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(16.0, 8.0)
	var floor := MeshInstance3D.new()
	floor.mesh = floor_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.15, 0.17, 0.19)
	material.roughness = 0.92
	floor.material_override = material
	floor.position.y = -0.05
	add_child(floor)
	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 2.1, 10.8)
	camera.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)
	camera.fov = 48.0
	camera.current = true
	add_child(camera)

func _capture() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		push_error("CHARACTER_PART_REVIEW_FAIL | empty render")
		get_tree().quit(1)
		return
	var err := img.save_png(ProjectSettings.globalize_path(OUTPUT_PATH))
	if err != OK:
		push_error("CHARACTER_PART_REVIEW_FAIL | PNG save error=" + str(err))
		get_tree().quit(1)
		return
	print("CHARACTER_PART_REVIEW_CAPTURED | ", OUTPUT_PATH)
	print("SOURCE_PARTS_ONLY | clothing and hair not attached or approved")
	get_tree().quit()
