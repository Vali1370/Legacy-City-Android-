extends SceneTree

const INDEX_PATH := "res://assets/production/asset-index.json"

func _initialize() -> void:
	call_deferred("_validate_all")

func _validate_all() -> void:
	if not FileAccess.file_exists(INDEX_PATH):
		push_error("Missing production asset index.")
		quit(1)
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH))
	if not parsed is Dictionary:
		push_error("Production asset index is invalid JSON.")
		quit(1)
		return
	var assets: Array = parsed.get("assets", [])
	var failures: Array[String] = []
	for entry in assets:
		var path := str(entry.get("path", ""))
		var resource := ResourceLoader.load(path)
		if not resource is PackedScene:
			failures.append(path + " did not import as PackedScene")
			continue
		var instance := (resource as PackedScene).instantiate()
		if not instance is Node3D:
			failures.append(path + " root is not Node3D")
		instance.free()
	if failures.is_empty():
		print("GODOT GLB IMPORT VALIDATION PASSED: ", assets.size(), " models.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		push_error("GLB import validation failed: " + str(failures.size()) + " / " + str(assets.size()))
		quit(1)
