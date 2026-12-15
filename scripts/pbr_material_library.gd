extends RefCounted
## Loads selected ambientCG PBR sets from the production asset manifest.
## Only the roles used by the current city are loaded to limit mobile memory use.

static func load_materials(manifest_path: String, requested_roles: Array[String]) -> Dictionary:
	var result: Dictionary = {}
	if not FileAccess.file_exists(manifest_path):
		push_warning("PBR manifest not found: " + manifest_path)
		return result
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	if not parsed is Dictionary:
		push_warning("PBR manifest is invalid JSON.")
		return result
	for entry in parsed.get("assets", []):
		if str(entry.get("category", "")) != "pbr_materials":
			continue
		var role := str(entry.get("material_role", ""))
		if not requested_roles.has(role):
			continue
		var color_map: Texture2D
		var normal_map: Texture2D
		var roughness_map: Texture2D
		for file_entry in entry.get("files", []):
			var relative_path := str(file_entry.get("file", ""))
			var texture_path := "res://" + relative_path
			var file_name := relative_path.get_file()
			if file_name.ends_with("_Color.jpg"):
				color_map = load(texture_path) as Texture2D
			elif file_name.ends_with("_NormalGL.jpg"):
				normal_map = load(texture_path) as Texture2D
			elif file_name.ends_with("_Roughness.jpg"):
				roughness_map = load(texture_path) as Texture2D
		if color_map == null or normal_map == null or roughness_map == null:
			push_warning("Skipping incomplete PBR material role: " + role)
			continue
		var material := StandardMaterial3D.new()
		material.resource_name = role
		material.albedo_texture = color_map
		material.normal_enabled = true
		material.normal_texture = normal_map
		material.roughness = 1.0
		material.roughness_texture = roughness_map
		material.uv1_scale = Vector3(3.0, 3.0, 1.0)
		result[role] = material
	return result
