extends Node3D
## First mission: accept a courier task at the plaza and reach the marked drop-off.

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
	_create_markers()
	_create_mission_ui()
	_update_ui()

func _process(_delta: float) -> void:
	if state == State.AVAILABLE and Input.is_action_just_pressed("mission"):
		_try_accept_mission()
	if not is_instance_valid(player):
		var candidate := get_tree().get_first_node_in_group("player")
		if candidate is Node3D:
			player = candidate
	if not is_instance_valid(player):
		return

	if state == State.AVAILABLE:
		var near_giver := player.global_position.distance_to(giver_position) <= interaction_radius
		giver_marker.visible = true
		if near_giver:
			status_label.text = "COURIER JOB AVAILABLE"
			objective_label.text = "Press MISSION to accept"
		else:
			objective_label.text = "Find the courier contact"
	elif state == State.ACTIVE:
		var distance := player.global_position.distance_to(destination_position)
		objective_label.text = "Reach the drop-off  •  %d m" % int(round(distance))
		destination_marker.visible = true
		if distance <= completion_radius:
			_complete_mission()
	else:
		giver_marker.visible = false
		destination_marker.visible = false

func _try_accept_mission() -> void:
	if state != State.AVAILABLE or not is_instance_valid(player):
		return
	if player.global_position.distance_to(giver_position) <= interaction_radius:
		state = State.ACTIVE
		giver_marker.visible = false
		destination_marker.visible = true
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
	destination_marker.visible = false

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
	panel.offset_left = 0.0
	panel.offset_top = 0.0
	panel.offset_right = -12.0
	panel.offset_bottom = 0.0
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
	status_label.text = "LEGACY CITY • FREE ROAM"
	column.add_child(status_label)
	objective_label = Label.new()
	objective_label.add_theme_font_size_override("font_size", 14)
	column.add_child(objective_label)

func _complete_mission() -> void:
	state = State.COMPLETED
	credits += reward_credits
	giver_marker.visible = false
	destination_marker.visible = false
	status_label.text = "MISSION COMPLETE  •  +%d CREDITS" % reward_credits
	objective_label.text = "Courier delivery completed. Total credits: %d" % credits

func _update_ui() -> void:
	if status_label == null:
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
