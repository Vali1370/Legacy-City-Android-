extends CanvasLayer

const BUTTON_STYLE = preload("res://scripts/ui_button_style.gd")

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	_add_action_button(root, "▲", "move_forward", Vector4(0.12, 0.72, 0.23, 0.84))
	_add_action_button(root, "▼", "move_back", Vector4(0.12, 0.85, 0.23, 0.97))
	_add_action_button(root, "◀", "move_left", Vector4(0.01, 0.85, 0.12, 0.97))
	_add_action_button(root, "▶", "move_right", Vector4(0.23, 0.85, 0.34, 0.97))
	_add_action_button(root, "JUMP", "jump", Vector4(0.86, 0.82, 0.99, 0.97))
	_add_action_button(root, "ENTER / EXIT", "interact", Vector4(0.72, 0.66, 0.98, 0.78))
	_add_action_button(root, "MISSION", "mission", Vector4(0.84, 0.025, 0.99, 0.12))

func _add_action_button(parent: Control, label_text: String, action_name: StringName, anchors: Vector4) -> void:
	var button := Button.new()
	button.text = label_text
	button.anchor_left = anchors.x
	button.anchor_top = anchors.y
	button.anchor_right = anchors.z
	button.anchor_bottom = anchors.w
	button.offset_left = 3.0
	button.offset_top = 3.0
	button.offset_right = -3.0
	button.offset_bottom = -3.0
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 18 if action_name == "interact" else 22)
	button.add_theme_stylebox_override("normal", BUTTON_STYLE.make_style(Color(0.06, 0.09, 0.13, 0.62)))
	button.add_theme_stylebox_override("pressed", BUTTON_STYLE.make_style(Color(0.12, 0.38, 0.62, 0.88)))
	button.button_down.connect(_press_action.bind(action_name))
	button.button_up.connect(_release_action.bind(action_name))
	parent.add_child(button)

func _press_action(action_name: StringName) -> void:
	if InputMap.has_action(action_name):
		Input.action_press(action_name)

func _release_action(action_name: StringName) -> void:
	if InputMap.has_action(action_name):
		Input.action_release(action_name)
