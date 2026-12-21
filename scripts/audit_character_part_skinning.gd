extends SceneTree
## Read-only structural inspection of body/clothing/hair GLBs.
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
	var summaries: Dictionary = {}
	for item in ITEMS:
		var packed := load(str(item.path)) as PackedScene
		if packed == null:
			push_error("CHARACTER_PART_AUDIT_FAIL | cannot load " + str(item.key))
			quit(1)
			return
		var root := packed.instantiate()
		var skeletons: Array[Node] = []
		var meshes: Array[MeshInstance3D] = []
		_collect(root, skeletons, meshes)
		var skel_summary: Array[String] = []
		for node in skeletons:
			var skel := node as Skeleton3D
			skel_summary.append(str(skel.get_path()) + ":bones=" + str(skel.get_bone_count()))
		var mesh_summary: Array[String] = []
		for mesh in meshes:
			var skin := mesh.skin
			var binds := skin.get_bind_count() if skin != null else 0
			mesh_summary.append(str(mesh.get_path()) + ":skin=" + str(skin != null) + ":binds=" + str(binds) + ":skeleton_path=" + str(mesh.skeleton))
		summaries[str(item.key)] = {"skeletons": skel_summary, "meshes": mesh_summary}
		print("CHARACTER_PART_AUDIT | ", item.key, " | skeletons=", skel_summary, " | meshes=", mesh_summary)
		root.free()
	var body: Dictionary = summaries.get("body", {})
	var body_skeletons: Array = body.get("skeletons", [])
	var body_has_skeleton := not body_skeletons.is_empty()
	for key in ["tshirt", "jeans", "boots", "hair"]:
		var info: Dictionary = summaries.get(key, {})
		var has_skin := false
		for desc in info.get("meshes", []):
			if str(desc).contains(":skin=true"):
				has_skin = true
		print("CHARACTER_PART_COMPATIBILITY | ", key, " | body_has_skeleton=", body_has_skeleton, " | source_has_skin=", has_skin, " | auto_attach_approved=false")
	print("CHARACTER_PART_AUDIT_COMPLETE | read_only=true | no runtime assets or approvals changed")
	quit(0)

func _collect(node: Node, skeletons: Array[Node], meshes: Array[MeshInstance3D]) -> void:
	if node is Skeleton3D:
		skeletons.append(node)
	if node is MeshInstance3D:
		meshes.append(node)
	for child in node.get_children():
		_collect(child, skeletons, meshes)
