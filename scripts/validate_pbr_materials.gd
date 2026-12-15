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
	var materials: Dictionary = PBR_LIBRARY.load_materials(
		"res://production_assets/asset-manifest.json",
		REQUIRED_ROLES
	)
	var failures: Array[String] = []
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
	print("PBR MATERIAL VALIDATION PASSED: ", materials.size(), " city surface materials loaded.")
	print("World script parsed successfully; no asset approval flags were changed.")
	quit(0)
