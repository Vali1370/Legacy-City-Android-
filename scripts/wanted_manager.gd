extends Node3D
## Lightweight wanted-level and pursuit prototype.

const POLICE_UNIT_SCRIPT = preload("res://scripts/police_unit.gd")

@export var escape_distance: float = 52.0
@export var escape_duration: float = 12.0
@export var crime_cooldown: float = 2.0

var wanted_level: int = 0
var player: Node3D
var police_units: Array[Node3D] = []
var escape_timer: float = 0.0
var crime_timer: float = 0.0
var status_label: Label
var detail_label: Label

func _ready() -> void:
	add_to_group("wanted_manager")
	_create_ui()
	set_process(true)

func _process(delta: float) -> void:
	if crime_timer > 0.0:
		crime_timer = maxf(crime_timer - delta, 0.0)
	if not is_instance_valid(player):
		var candidate := get_tree().get_first_node_in_group("player")
		if candidate is Node3D:
			player = candidate as Node3D
	_update_police_targets()
	if wanted_level <= 0 or not is_instance_valid(player):
		return

	var nearest_police_distance := INF
	for unit in police_units:
		if is_instance_valid(unit):
			nearest_police_distance = minf(nearest_police_distance, unit.global_position.distance_to(player.global_position))

	if nearest_police_distance > escape_distance:
		escape_timer += delta
	else:
		escape_timer = 0.0

	if escape_timer >= escape_duration:
		_clear_wanted()

func report_crime(severity: int, reason: String) -> void:
	if crime_timer > 0.0:
		return
	crime_timer = crime_cooldown
	wanted_level = clampi(wanted_level + maxi(severity, 1), 1, 5)
	escape_timer = 0.0
	_refresh_ui(reason)
	_ensure_police_units()

func _ensure_police_units() -> void:
	if not is_instance_valid(player):
		return
	var desired_count := 1 if wanted_level < 3 else 2
	while police_units.size() < desired_count:
		var unit := Node3D.new()
		unit.set_script(POLICE_UNIT_SCRIPT)
		unit.name = "PolicePursuit_%d" % (police_units.size() + 1)
		var offset := Vector3(0.0, 0.15, 22.0 + float(police_units.size()) * 8.0)
		unit.global_position = player.global_position + offset
		add_child(unit)
		unit.call("set_target", player)
		police_units.append(unit)

func _update_police_targets() -> void:
	for unit in police_units:
		if is_instance_valid(unit) and is_instance_valid(player):
			unit.call("set_target", player)

func _clear_wanted() -> void:
	wanted_level = 0
	escape_timer = 0.0
	for unit in police_units:
		if is_instance_valid(unit):
			unit.queue_free()
	police_units.clear()
	_refresh_ui("You escaped the pursuit")

func _create_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 6
	add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.72
	panel.anchor_top = 0.36
	panel.anchor_right = 0.985
	panel.anchor_bottom = 0.47
	panel.offset_right = -8.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.055, 0.78)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 1)
	panel.add_child(column)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 15)
	column.add_child(status_label)
	detail_label = Label.new()
	detail_label.add_theme_font_size_override("font_size", 11)
	detail_label.modulate = Color(0.85, 0.88, 0.92)
	column.add_child(detail_label)
	_refresh_ui("Keep the streets calm")

func _refresh_ui(message: String) -> void:
	if not is_instance_valid(status_label):
		return
	if wanted_level == 0:
		status_label.text = "POLICE: NO ALERT"
	else:
		status_label.text = "WANTED: " + "★".repeat(wanted_level)
	detail_label.text = message
