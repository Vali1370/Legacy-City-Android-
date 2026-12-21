extends SceneTree
## Read-only comparison of character-part skin bindings against the player skeleton.
const ITEMS := [
	{"key":"body","path":"res://assets/production/characters/charactercreator/base_body_anim.glb"},
	{"key":"tshirt","path":"res://assets/production/characters/charactercreator/clothing_tshirt.glb"},
	{"key":"jeans","path":"res://assets/production/characters/charactercreator/clothing_jeans.glb"},
	{"key":"boots","path":"res://assets/production/characters/charactercreator/clothing_boots.glb"},
	{"key":"hair","path":"res://assets/production/characters/charactercreator/hair_short02.glb"}
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var roots: Dictionary = {}
	var skeletons_by_key: Dictionary = {}
	var meshes_by_key: Dictionary = {}
	for item in ITEMS:
		var packed := load(str(item.path)) as PackedScene
		if packed == null:
			push_error("CHARACTER_BIND_AUDIT_FAIL | cannot load " + str(item.key))
			quit(1)
			return
		var instance := packed.instantiate()
		root.add_child(instance)
		roots[str(item.key)] = instance
		var skeletons: Array[Skeleton3D] = []
		var meshes: Array[MeshInstance3D] = []
		_collect(instance, skeletons, meshes)
		skeletons_by_key[str(item.key)] = skeletons
		meshes_by_key[str(item.key)] = meshes
		print("CHARACTER_PART_TREE | ", item.key, " | skeletons=", skeletons.size(), " | meshes=", meshes.size())
	var body_skeletons: Array = skeletons_by_key.get("body", [])
	if body_skeletons.is_empty():
		push_error("CHARACTER_BIND_AUDIT_FAIL | body skeleton missing")
		quit(1)
		return
	var body: Skeleton3D = body_skeletons[0]
	for key in ["tshirt", "jeans", "boots", "hair"]:
		var part_skeletons: Array = skeletons_by_key.get(key, [])
		var part_meshes: Array = meshes_by_key.get(key, [])
		_compare_part(key, body, part_skeletons, part_meshes)
	print("CHARACTER_BIND_AUDIT_COMPLETE | read_only=true | no assets or approval flags changed")
	quit(0)

func _compare_part(key: String, body: Skeleton3D, part_skeletons: Array, meshes: Array) -> void:
	var body_names: Dictionary = {}
	for i in range(body.get_bone_count()):
		body_names[String(body.get_bone_name(i)).to_lower()] = i
	var matched := 0
	var missing: Array[String] = []
	var max_rest_rotation := 0.0
	var max_rest_position := 0.0
	if part_skeletons.is_empty():
		print("CHARACTER_BIND_RESULT | ", key, " | source_skeleton=missing | compatible=false")
		return
	var source: Skeleton3D = part_skeletons[0]
	for i in range(source.get_bone_count()):
		var bone_name := String(source.get_bone_name(i))
		var target_index: int = int(body_names.get(bone_name.to_lower(), -1))
		if target_index < 0:
			missing.append(bone_name)
			continue
		matched += 1
		var a := source.get_bone_global_rest(i)
		var b := body.get_bone_global_rest(target_index)
		var angle := rad_to_deg(a.basis.get_rotation_quaternion().angle_to(b.basis.get_rotation_quaternion()))
		var pos_delta := a.origin.distance_to(b.origin)
		max_rest_rotation = maxf(max_rest_rotation, angle)
		max_rest_position = maxf(max_rest_position, pos_delta)
	var skin_meshes := 0
	var skin_bind_matches := 0
	var skin_bind_missing: Array[String] = []
	for mesh in meshes:
		if mesh.skin == null:
			continue
		skin_meshes += 1
		for bind_index in range(mesh.skin.get_bind_count()):
			var bind_name := String(mesh.skin.get_bind_name(bind_index))
			if bind_name.is_empty():
				continue
			if body_names.has(bind_name.to_lower()):
				skin_bind_matches += 1
			elif not skin_bind_missing.has(bind_name):
				skin_bind_missing.append(bind_name)
	var names_compatible := missing.is_empty()
	var binds_compatible := skin_bind_missing.is_empty() and skin_meshes > 0
	print("CHARACTER_BIND_RESULT | ", key,
		" | source_bones=", source.get_bone_count(),
		" | matched_bones=", matched,
		" | missing_source_bones=", missing,
		" | skin_meshes=", skin_meshes,
		" | skin_bind_name_matches=", skin_bind_matches,
		" | missing_skin_bind_names=", skin_bind_missing,
		" | max_rest_rotation_delta_deg=", snappedf(max_rest_rotation, 0.01),
		" | max_rest_position_delta=", snappedf(max_rest_position, 0.0001),
		" | names_compatible=", names_compatible,
		" | bind_names_compatible=", binds_compatible,
		" | auto_attach_approved=false")

func _collect(node: Node, skeletons: Array[Skeleton3D], meshes: Array[MeshInstance3D]) -> void:
	if node is Skeleton3D:
		skeletons.append(node as Skeleton3D)
	if node is MeshInstance3D:
		meshes.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect(child, skeletons, meshes)
