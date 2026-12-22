extends Node3D
## Render-only comparison scene for the player and KinemIQ reference mannequin.
## This scene never applies retargeting and never changes asset approval metadata.

const PLAYER_PATH := "res://assets/production/characters/charactercreator/base_body_anim.glb"
const REFERENCE_PATH := "res://assets/production/animations/kinemiq/KinemIQ_Mannequin.glb"
const OUTPUT_DIR := "res://artifacts"
const OUTPUT_FILE := OUTPUT_DIR + "/retarget_visual_review.png"

func _ready() -> void:
	_build_stage()
	var player := _add_model(PLAYER_PATH, Vector3(-1.35, 0.0, 0.0), "PLAYER CHARACTER")
	var reference := _add_model(REFERENCE_PATH, Vector3(1.35, 0.0, 0.0), "KINEMIQ REFERENCE")
	if player == null or reference == null:
		push_error("RETARGET_VISUAL_REVIEW_FAIL | could not instantiate both source models")
		get_tree().quit(1)
		return
	_capture_after_render()

func _build_stage() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.055, 0.075, 0.10)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.76, 0.82)
	env.ambient_light_energy = 0.68
	world_env.environment = env
	add_child(world_env)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35.0, -25.0, 0.0)
	key.light_energy = 1.45
	key.shadow_enabled = true
	add_child(key)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-15.0, 145.0, 0.0)
	fill.light_energy = 0.8
	add_child(fill)

	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(12.0, 12.0)
	var floor := MeshInstance3D.new()
	floor.mesh = floor_mesh
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.16, 0.18, 0.20)
	floor_mat.roughness = 0.9
	floor.material_override = floor_mat
	floor.position.y = -0.04
	add_child(floor)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 1.55, 5.8)
	camera.fov = 43.0
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0.0, 1.05, 0.0), Vector3.UP)

func _add_model(path: String, position: Vector3, title: String) -> Node3D:
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("RETARGET_VISUAL_REVIEW_LOAD_FAIL | " + path)
		return null
	var model := packed.instantiate() as Node3D
	if model == null:
		push_error("RETARGET_VISUAL_REVIEW_ROOT_FAIL | " + path)
		return null
	model.position = position
	add_child(model)
	var label := Label3D.new()
	label.text = title
	label.font_size = 34
	label.pixel_size = 0.0035
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = position + Vector3(0.0, 2.45, 0.0)
	add_child(label)
	return model

func _capture_after_render() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	var image := get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		push_error("RETARGET_VISUAL_REVIEW_FAIL | rendered viewport image is empty")
		get_tree().quit(1)
		return
	var error := image.save_png(ProjectSettings.globalize_path(OUTPUT_FILE))
	if error != OK:
		push_error("RETARGET_VISUAL_REVIEW_FAIL | PNG save error=" + str(error))
		get_tree().quit(1)
		return
	print("RETARGET_VISUAL_REVIEW_CAPTURED | ", OUTPUT_FILE, " | size=", image.get_width(), "x", image.get_height())
	print("RETARGET_VISUAL_REVIEW_ONLY | no retargeting applied | no approval flags changed")
	get_tree().quit()
