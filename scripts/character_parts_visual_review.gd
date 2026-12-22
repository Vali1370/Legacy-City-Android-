extends Node3D
## Visual integration test: attach compatible skinned clothing/hair meshes to the player skeleton.
## This is a review scene only; it does not change manifest approval flags or gameplay scenes.

const BODY_PATH := "res://assets/production/characters/charactercreator/base_body_anim.glb"
const PARTS := [
	{"key":"tshirt","path":"res://assets/production/characters/charactercreator/clothing_tshirt.glb"},
	{"key":"jeans","path":"res://assets/production/characters/charactercreator/clothing_jeans.glb"},
	{"key":"boots","path":"res://assets/production/characters/charactercreator/clothing_boots.glb"},
	{"key":"hair","path":"res://assets/production/characters/charactercreator/hair_short02.glb"}
]
const OUTPUT_PATH := "res://artifacts/character_assembled_review.png"

func _ready() -> void:
	var body_scene := load(BODY_PATH) as PackedScene
	if body_scene == null:
		push_error("CHARACTER_ASSEMBLY_FAIL | body scene missing")
		get_tree().quit(1)
		return
	var body_root := body_scene.instantiate() as Node3D
	if body_root == null:
		push_error("CHARACTER_ASSEMBLY_FAIL | body root invalid")
		get_tree().quit(1)
		return
	add_child(body_root)
	var body_skeleton := _find_skeleton(body_root)
	if body_skeleton == null:
		push_error("CHARACTER_ASSEMBLY_FAIL | body skeleton missing")
		get_tree().quit(1)
		return
	var body_names := _bone_name_set(body_skeleton)
	for part in PARTS:
		var packed := load(str(part.path)) as PackedScene
		if packed == null:
			push_error("CHARACTER_ASSEMBLY_FAIL | cannot load " + str(part.key))
			get_tree().quit(1)
			return
		var part_root := packed.instantiate() as Node3D
		if part_root == null:
			push_error("CHARACTER_ASSEMBLY_FAIL | invalid part root " + str(part.key))
			get_tree().quit(1)
			return
		add_child(part_root)
		var part_skeleton := _find_skeleton(part_root)
		if part_skeleton == null:
			push_error("CHARACTER_ASSEMBLY_FAIL | part skeleton missing " + str(part.key))
			get_tree().quit(1)
			return
		var part_meshes: Array[MeshInstance3D] = []
		_collect_meshes(part_root, part_meshes)
		if part_meshes.is_empty():
			push_error("CHARACTER_ASSEMBLY_FAIL | part mesh missing " + str(part.key))
			get_tree().quit(1)
			return
		var attached := 0
		for mesh in part_meshes:
			if mesh.skin == null:
				continue
			var missing := _missing_bind_names(mesh.skin, body_names)
			if not missing.is_empty():
				push_error("CHARACTER_ASSEMBLY_FAIL | " + str(part.key) + " missing binds " + str(missing))
				get_tree().quit(1)
				return
			mesh.reparent(body_root, true)
			mesh.skeleton = mesh.get_path_to(body_skeleton)
			attached += 1
		if attached == 0:
			push_error("CHARACTER_ASSEMBLY_FAIL | no skinned mesh attached " + str(part.key))
			get_tree().quit(1)
			return
		print("CHARACTER_ASSEMBLED_PART | ", part.key, " | meshes_attached=", attached, " | target_skeleton_bones=", body_skeleton.get_bone_count())
		part_root.queue_free()
	body_root.position = Vector3.ZERO
	_build_stage()
	_capture()

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		out.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_meshes(child, out)

func _bone_name_set(skeleton: Skeleton3D) -> Dictionary:
	var names := {}
	for i in range(skeleton.get_bone_count()):
		names[String(skeleton.get_bone_name(i)).to_lower()] = true
	return names

func _missing_bind_names(skin: Skin, body_names: Dictionary) -> Array[String]:
	var missing: Array[String] = []
	for i in range(skin.get_bind_count()):
		var bind_name := String(skin.get_bind_name(i))
		if not bind_name.is_empty() and not body_names.has(bind_name.to_lower()):
			missing.append(bind_name)
	return missing

func _build_stage() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.045, 0.065)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.86, 0.92)
	env.ambient_light_energy = 0.9
	world.environment = env
	add_child(world)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35.0, -25.0, 0.0)
	key.light_energy = 1.8
	key.shadow_enabled = true
	add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-15.0, 145.0, 0.0)
	fill.light_energy = 0.8
	add_child(fill)
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(8.0, 8.0)
	var floor := MeshInstance3D.new()
	floor.mesh = floor_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.14, 0.17)
	material.roughness = 0.9
	floor.material_override = material
	floor.position.y = -0.05
	add_child(floor)
	var camera := Camera3D.new()
	camera.position = Vector3(2.45, 2.05, 4.15)
	camera.fov = 40.0
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)

func _capture() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		push_error("CHARACTER_ASSEMBLY_FAIL | empty render")
		get_tree().quit(1)
		return
	var err := img.save_png(ProjectSettings.globalize_path(OUTPUT_PATH))
	if err != OK:
		push_error("CHARACTER_ASSEMBLY_FAIL | PNG save error=" + str(err))
		get_tree().quit(1)
		return
	print("CHARACTER_ASSEMBLY_CAPTURED | ", OUTPUT_PATH)
	print("CHARACTER_ASSEMBLY_REVIEW_ONLY | no manifest approvals or gameplay scenes changed")
	get_tree().quit()
