extends Node3D
## Data-driven mission board with one active job at a time and versioned local saves.

const SAVE_PATH := "user://legacy_city_save.json"
const SAVE_VERSION := 2
const MAX_CREDITS := 2000000000
const MISSION_GIVER_SCRIPT = preload("res://scripts/mission_giver.gd")

const MISSIONS: Array[Dictionary] = [
	{
		"id": "courier_delivery_01",
		"title": "Courier delivery",
		"giver": Vector3(5.65, 0.0, 10.0),
		"destination": Vector3(12.0, 0.0, -32.0),
		"reward": 250,
		"contact_color": Color(1.0, 0.68, 0.12),
		"destination_color": Color(0.1, 0.82, 1.0),
		"objective": "Deliver the parcel to the marked drop-off"
	},
	{
		"id": "mechanic_parts_01",
		"title": "Mechanic parts run",
		"giver": Vector3(-37.0, 0.0, -5.0),
		"destination": Vector3(-69.0, 0.0, 38.0),
		"reward": 400,
		"contact_color": Color(0.25, 0.9, 0.55),
		"destination_color": Color(0.3, 1.0, 0.65),
		"objective": "Take the spare parts to the workshop"
	},
	{
		"id": "photography_route_01",
		"title": "City photo tour",
		"giver": Vector3(37.0, 0.0, -37.0),
		"destination": Vector3(69.0, 0.0, -58.0),
		"reward": 350,
		"contact_color": Color(0.8, 0.45, 1.0),
		"destination_color": Color(1.0, 0.55, 0.9),
		"objective": "Reach the scenic viewpoint"
	}
]

@export var interaction_radius: float = 4.5
@export var completion_radius: float = 5.0

var credits: int = 0
var active_mission_id: String = ""
var mission_states: Dictionary = {}
var player: Node3D
var status_label: Label
var objective_label: Label
var progress_label: Label
var contact_markers: Dictionary = {}
var mission_givers: Dictionary = {}
var destination_marker: MeshInstance3D

func _ready() -> void:
	add_to_group("mission_manager")
	_register_mission_action()
	_initialize_mission_states()
	_load_progress()
	_create_markers()
	_create_mission_ui()
	_refresh_mission_ui()
	_sync_markers()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		var candidate := get_tree().get_first_node_in_group("player")
		if candidate is Node3D:
			player = candidate
	if Input.is_action_just_pressed("mission"):
		_try_accept_nearest_mission()
	if not is_instance_valid(player):
		return

	if active_mission_id != "":
		_update_active_mission()
	else:
		_update_nearest_contact_hint()

func _initialize_mission_states() -> void:
	for mission in MISSIONS:
		mission_states[str(mission["id"])] = "available"

func _register_mission_action() -> void:
	if not InputMap.has_action("mission"):
		InputMap.add_action("mission")
	var key_event := InputEventKey.new()
	key_event.keycode = KEY_M
	if not InputMap.action_has_event("mission", key_event):
		InputMap.action_add_event("mission", key_event)

func _create_markers() -> void:
	for mission in MISSIONS:
		var mission_id := str(mission["id"])
		var marker := _make_marker(mission["contact_color"])
		marker.position = mission["giver"] + Vector3.UP * 0.12
		add_child(marker)
		contact_markers[mission_id] = marker
		var giver := Node3D.new()
		giver.set_script(MISSION_GIVER_SCRIPT)
		giver.set("mission_id", mission_id)
		giver.set("display_name", str(mission["title"]))
		giver.set("outfit_color", mission["contact_color"])
		giver.position = mission["giver"]
		giver.name = "MissionGiver_%s" % mission_id
		add_child(giver)
		mission_givers[mission_id] = giver
	destination_marker = _make_marker(Color(0.1, 0.82, 1.0))
	add_child(destination_marker)
	destination_marker.visible = false
	_sync_markers()

func _make_marker(color: Color) -> MeshInstance3D:
	var marker := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.72
	torus.outer_radius = 1.0
	marker.mesh = torus
	marker.rotation_degrees.x = 90.0
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.4
	marker.material_override = material
	return marker

func _create_mission_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.34
	panel.anchor_top = 0.14
	panel.anchor_right = 0.985
	panel.anchor_bottom = 0.34
	panel.offset_right = -8.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.045, 0.07, 0.82)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	panel.add_child(column)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 16)
	column.add_child(status_label)
	objective_label = Label.new()
	objective_label.add_theme_font_size_override("font_size", 13)
	column.add_child(objective_label)
	progress_label = Label.new()
	progress_label.add_theme_font_size_override("font_size", 11)
	progress_label.modulate = Color(0.78, 0.84, 0.9)
	column.add_child(progress_label)

func _try_accept_nearest_mission() -> void:
	if active_mission_id != "" or not is_instance_valid(player):
		return
	var nearest_id := ""
	var nearest_distance := interaction_radius
	for mission in MISSIONS:
		var mission_id := str(mission["id"])
		if str(mission_states.get(mission_id, "available")) != "available":
			continue
		var distance: float = player.global_position.distance_to(mission["giver"])
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest_id = mission_id
	if nearest_id == "":
		return
	active_mission_id = nearest_id
	mission_states[nearest_id] = "active"
	_save_progress()
	_sync_markers()
	_refresh_mission_ui()

func _update_active_mission() -> void:
	var mission := _get_mission(active_mission_id)
	if mission.is_empty():
		active_mission_id = ""
		return
	var destination: Vector3 = mission["destination"]
	var distance := player.global_position.distance_to(destination)
	objective_label.text = "%s  •  %d m" % [str(mission["objective"]), int(round(distance))]
	if distance <= completion_radius:
		_complete_active_mission()

func _update_nearest_contact_hint() -> void:
	var nearest_title := ""
	var nearest_distance := interaction_radius
	for mission in MISSIONS:
		var mission_id := str(mission["id"])
		if str(mission_states.get(mission_id, "available")) != "available":
			continue
		var distance: float = player.global_position.distance_to(mission["giver"])
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest_title = str(mission["title"])
	if nearest_title != "":
		status_label.text = "MISSION CONTACT: %s" % nearest_title.to_upper()
		objective_label.text = "Press MISSION to accept"
	else:
		status_label.text = "LEGACY CITY  •  %d CREDITS" % credits
		objective_label.text = "Explore the city and find a mission contact"

func _complete_active_mission() -> void:
	var mission := _get_mission(active_mission_id)
	if mission.is_empty():
		return
	var completed_id := active_mission_id
	var reward := int(mission["reward"])
	mission_states[completed_id] = "completed"
	credits = mini(credits + reward, MAX_CREDITS)
	active_mission_id = ""
	_save_progress()
	_sync_markers()
	_refresh_mission_ui()
	status_label.text = "MISSION COMPLETE  •  +%d CREDITS" % reward
	objective_label.text = "%s completed!" % str(mission["title"])

func _get_mission(mission_id: String) -> Dictionary:
	for mission in MISSIONS:
		if str(mission["id"]) == mission_id:
			return mission
	return {}

func _sync_markers() -> void:
	for mission in MISSIONS:
		var mission_id := str(mission["id"])
		var marker: MeshInstance3D = contact_markers.get(mission_id)
		if is_instance_valid(marker):
			marker.visible = str(mission_states.get(mission_id, "available")) == "available" and active_mission_id == ""
		var giver: Node3D = mission_givers.get(mission_id)
		if is_instance_valid(giver):
			var giver_state := str(mission_states.get(mission_id, "available"))
			if active_mission_id != "" and mission_id != active_mission_id and giver_state == "available":
				giver_state = "locked"
			giver.call("set_mission_state", giver_state)
	if is_instance_valid(destination_marker):
		destination_marker.visible = active_mission_id != ""
		if active_mission_id != "":
			var active := _get_mission(active_mission_id)
			if not active.is_empty():
				destination_marker.position = active["destination"] + Vector3.UP * 0.12
				var mat := destination_marker.material_override as StandardMaterial3D
				if mat != null:
					mat.albedo_color = active["destination_color"]
					mat.emission = active["destination_color"]

func _refresh_mission_ui() -> void:
	if not is_instance_valid(status_label):
		return
	if active_mission_id != "":
		var active := _get_mission(active_mission_id)
		status_label.text = "ACTIVE: %s" % str(active.get("title", active_mission_id)).to_upper()
		objective_label.text = str(active.get("objective", "Reach the destination"))
	else:
		status_label.text = "LEGACY CITY  •  %d CREDITS" % credits
		objective_label.text = "Find a contact and press MISSION"
	var lines: PackedStringArray = []
	for mission in MISSIONS:
		var mission_id := str(mission["id"])
		var state_text := str(mission_states.get(mission_id, "available")).to_upper()
		lines.append("%s: %s" % [str(mission["title"]), state_text])
	progress_label.text = "\n".join(lines)

func _save_progress() -> void:
	var payload := {
		"save_version": SAVE_VERSION,
		"credits": credits,
		"active_mission_id": active_mission_id,
		"mission_states": mission_states
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Legacy City: unable to open save file for writing. Error: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(payload, "\t"))
	file.flush()
	file.close()

func _load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Legacy City: save file could not be opened; using new-game defaults.")
		return
	var raw := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw)
	if not parsed is Dictionary:
		push_warning("Legacy City: save file is invalid JSON; using new-game defaults.")
		return
	var data: Dictionary = parsed
	var version := int(data.get("save_version", -1))
	if version == 1:
		_migrate_v1_save(data)
		return
	if version != SAVE_VERSION:
		push_warning("Legacy City: unsupported save version; using new-game defaults.")
		return
	credits = _validated_credits(data.get("credits", 0))
	var saved_states: Variant = data.get("mission_states", {})
	if saved_states is Dictionary:
		for mission in MISSIONS:
			var mission_id := str(mission["id"])
			var saved_state := str(saved_states.get(mission_id, "available"))
			if saved_state in ["available", "active", "completed"]:
				mission_states[mission_id] = saved_state
	var saved_active_id := str(data.get("active_mission_id", ""))
	if saved_active_id != "" and _get_mission(saved_active_id).is_empty():
		active_mission_id = ""
	else:
		active_mission_id = saved_active_id
	if active_mission_id != "":
		for mission in MISSIONS:
			var mission_id := str(mission["id"])
			if mission_id == active_mission_id:
				mission_states[mission_id] = "active"
			elif str(mission_states.get(mission_id, "available")) == "active":
				mission_states[mission_id] = "available"
	else:
		for mission in MISSIONS:
			var mission_id := str(mission["id"])
			if str(mission_states.get(mission_id, "available")) == "active":
				mission_states[mission_id] = "available"

func _migrate_v1_save(data: Dictionary) -> void:
	credits = _validated_credits(data.get("credits", 0))
	var old_id := str(data.get("mission_id", ""))
	var old_state := str(data.get("mission_state", "available"))
	if old_id == "courier_delivery_01" and old_state in ["available", "active", "completed"]:
		mission_states[old_id] = old_state
		if old_state == "active":
			active_mission_id = old_id
	_save_progress()

func _validated_credits(value: Variant) -> int:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return 0
	return clampi(int(value), 0, MAX_CREDITS)
