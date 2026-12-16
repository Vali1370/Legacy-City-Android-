extends SceneTree

const WORLD_SCRIPT = preload("res://scripts/world.gd")
const PBR_LIBRARY = preload("res://scripts/pbr_material_library.gd")
const REQUIRED_ROLES: Array[String] = [
	"asphalt",
	"sidewalk_paving",
	"building_facade",
	"brick",
	"plaster",
	"concrete",
	"stone",
	"grass"
]

func _initialize() -> void:
	call_deferred("_validate")

func _validate() -> void:
	if WORLD_SCRIPT == null:
		push_error("City world script failed to parse.")
		quit(1)
		return
	var manifest = JSON.parse_string(FileAccess.get_file_as_string("res://production_assets/asset-manifest.json"))
	var failures: Array[String] = []
	if not manifest is Dictionary:
		push_error("PBR manifest could not be parsed.")
		quit(1)
		return
	var pbr_entries: Array = manifest.get("assets", []).filter(func(item): return str(item.get("category", "")) == "pbr_materials")
	if pbr_entries.size() != 12:
		failures.append("Expected 12 PBR sets, found %d." % pbr_entries.size())
	var asphalt_found := false
	for entry in pbr_entries:
		if str(entry.get("material_role", "")) == "asphalt":
			asphalt_found = str(entry.get("source_url", "")).ends_with("/Asphalt033") and str(entry.get("name", "")) == "Asphalt 033"
		var map_kinds: Array[String] = []
		for file_entry in entry.get("files", []):
			var path := "res://" + str(file_entry.get("file", ""))
			if not FileAccess.file_exists(path):
				failures.append(str(entry.get("name", "PBR set")) + ": missing map " + path)
				continue
			var file_name := path.get_file().to_lower()
			if file_name.ends_with("_color.jpg") and not map_kinds.has("color"):
				map_kinds.append("color")
			if (file_name.ends_with("_normalgl.jpg") or file_name.ends_with("_normaldx.jpg")) and not map_kinds.has("normal"):
				map_kinds.append("normal")
			if file_name.ends_with("_roughness.jpg") and not map_kinds.has("roughness"):
				map_kinds.append("roughness")
		for required in ["color", "normal", "roughness"]:
			if not map_kinds.has(required):
				failures.append(str(entry.get("name", "PBR set")) + ": missing " + required + " map")
	if not asphalt_found:
		failures.append("Asphalt slot is not backed by the verified Asphalt 033 source.")
	var materials: Dictionary = PBR_LIBRARY.load_materials(
		"res://production_assets/asset-manifest.json",
		REQUIRED_ROLES
	)
	for role in REQUIRED_ROLES:
		var material = materials.get(role)
		if not material is StandardMaterial3D:
			failures.append(role + ": material did not load.")
			continue
		if material.albedo_texture == null:
			failures.append(role + ": Color map is missing.")
		if material.normal_texture == null or not material.normal_enabled:
			failures.append(role + ": OpenGL Normal map is missing.")
		if material.roughness_texture == null:
			failures.append(role + ": Roughness map is missing.")
	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return
	print("PBR MATERIAL VALIDATION PASSED: 12 source sets verified; ", materials.size(), " city surface materials loaded.")
	print("World script parsed successfully; no asset approval flags were changed.")
	quit(0)
