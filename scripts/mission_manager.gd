extends Node3D
## Persistent courier mission prototype.

const SAVE_PATH := "user://legacy_city_save.json"
const SAVE_VERSION := 1
const MISSION_ID := "courier_delivery_01"
const MAX_CREDITS := 2000000000

@export var giver_position := Vector3(7.0, 0.0, 10.0)
@export var destination_position := Vector3(12.0, 0.0, -32.0)
@export var interaction_radius: float = 4.0
@export var completion_radius: float = 4.0
@export var reward_credits: int = 250

enum State { AVAILABLE, ACTIVE, COMPLETED }
var state: State = State.AVAILABLE
var credits: int = 0
var player: Node3D
var status_label: Label
var objective_label: Label
var giver_marker: MeshInstance3D
var destination_marker: MeshInstance3D

func _ready() -> void:
	add_to_group("mission_manager")
	_register_mission_action()
	_load_progress()
	_create_markers()
	_create_mission_ui()
	_update_ui()
	_sync_markers()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		var candidate := get_tree().get_first_node_in_group("player")
		if candidate is Node3D:
			player = candidate
	if state == State.AVAILABLE and Input.is_action_just_pressed("mission"):
		_try_accept_mission()
	if not is_instance_valid(player):
		return

	if state == State.AVAILABLE:
		var near_giver := player.global_position.distance_to(giver_position) <= interaction_radius
		if near_giver:
			status_label.text = "COURIER JOB AVAILABLE"
			objective_label.text = "Press MISSION to accept"
		else:
			objective_label.text = "Find the courier contact"
	elif state == State.ACTIVE:
		var distance := player.global_position.distance_to(destination_position)
		objective_label.text = "Reach the drop-off  •  %d m" % int(round(distance))
		if distance <= completion_radius:
			_complete_mission()
	else:
		objective_label.text = "Courier delivery completed • Credits: %d" % credits

func _try_accept_mission() -> void:
	if state != State.AVAILABLE or not is_instance_valid(player):
		return
	if player.global_position.distance_to(giver_position) <= interaction_radius:
		state = State.ACTIVE
		_save_progress()
		_sync_markers()
		status_label.text = "MISSION STARTED"
		objective_label.text = "Reach the marked drop-off"

func _register_mission_action() -> void:
	if not InputMap.has_action("mission"):
		InputMap.add_action("mission")
	var key_event := InputEventKey.new()
	key_event.keycode = KEY_M
	if not InputMap.action_has_event("mission", key_event):
		InputMap.action_add_event("mission", key_event)

func _create_markers() -> void:
	giver_marker = _make_marker(Color(1.0, 0.68, 0.12))
	giver_marker.position = giver_position + Vector3.UP * 0.12
	add_child(giver_marker)
	destination_marker = _make_marker(Color(0.1, 0.82, 1.0))
	destination_marker.position = destination_position + Vector3.UP * 0.12
	add_child(destination_marker)
	_sync_markers()

func _sync_markers() -> void:
	if is_instance_valid(giver_marker):
		giver_marker.visible = state == State.AVAILABLE
	if is_instance_valid(destination_marker):
		destination_marker.visible = state == State.ACTIVE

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
	panel.anchor_left = 0.36
	panel.anchor_top = 0.025
	panel.anchor_right = 0.98
	panel.anchor_bottom = 0.15
	panel.offset_right = -12.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.045, 0.07, 0.78)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	panel.add_child(column)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 17)
	column.add_child(status_label)
	objective_label = Label.new()
	objective_label.add_theme_font_size_override("font_size", 14)
	column.add_child(objective_label)

func _complete_mission() -> void:
	if state != State.ACTIVE:
		return
	state = State.COMPLETED
	credits = mini(credits + reward_credits, MAX_CREDITS)
	_sync_markers()
	_save_progress()
	status_label.text = "MISSION COMPLETE  •  +%d CREDITS" % reward_credits
	objective_label.text = "Total credits: %d" % credits

func _save_progress() -> void:
	var payload := {
		"save_version": SAVE_VERSION,
		"mission_id": MISSION_ID,
		"mission_state": _state_to_string(),
		"credits": credits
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
	if int(data.get("save_version", -1)) != SAVE_VERSION or str(data.get("mission_id", "")) != MISSION_ID:
		push_warning("Legacy City: save version or mission ID is unsupported; using new-game defaults.")
		return
	var saved_state := str(data.get("mission_state", "available"))
	match saved_state:
		"available":
			state = State.AVAILABLE
		"active":
			state = State.ACTIVE
		"completed":
			state = State.COMPLETED
		_:
			push_warning("Legacy City: unknown mission state in save; using new-game defaults.")
			state = State.AVAILABLE
	var saved_credits: Variant = data.get("credits", 0)
	if typeof(saved_credits) == TYPE_INT or typeof(saved_credits) == TYPE_FLOAT:
		credits = clampi(int(saved_credits), 0, MAX_CREDITS)
	else:
		credits = 0

func _state_to_string() -> String:
	match state:
		State.ACTIVE:
			return "active"
		State.COMPLETED:
			return "completed"
		_:
			return "available"

func _update_ui() -> void:
	if not is_instance_valid(status_label):
		return
	match state:
		State.AVAILABLE:
			status_label.text = "LEGACY CITY • COURIER JOB"
			objective_label.text = "Find the contact marker"
		State.ACTIVE:
			status_label.text = "MISSION ACTIVE"
			objective_label.text = "Reach the marked drop-off"
		State.COMPLETED:
			status_label.text = "MISSION COMPLETE"
			objective_label.text = "Credits: %d" % credits
