extends Node3D
## Lightweight procedural mission-giver character for the graybox city.

@export var mission_id: String = ""
@export var display_name: String = "City Contact"
@export var outfit_color: Color = Color(0.2, 0.65, 0.9)

var _body: MeshInstance3D
var _label: Label3D
var _idle_time: float = 0.0

func _ready() -> void:
	_build_character()
	set_mission_state("available")

func _process(delta: float) -> void:
	_idle_time += delta
	if is_instance_valid(_body):
		_body.position.y = 0.96 + sin(_idle_time * 1.8) * 0.025
		_body.rotation.y = sin(_idle_time * 0.65) * 0.045

func set_mission_state(state: String) -> void:
	if not is_instance_valid(_label):
		return
	match state:
		"available":
			_label.text = "%s\n[ MISSION AVAILABLE ]" % display_name
			_label.modulate = Color(1.0, 0.91, 0.62)
		"active":
			_label.text = "%s\n[ JOB IN PROGRESS ]" % display_name
			_label.modulate = Color(0.55, 0.86, 1.0)
		"completed":
			_label.text = "%s\n[ THANK YOU ]" % display_name
			_label.modulate = Color(0.65, 0.85, 0.68)
		"locked":
			_label.text = "%s\n[ FINISH CURRENT JOB ]" % display_name
			_label.modulate = Color(0.7, 0.72, 0.76)
		_:
			_label.text = display_name

func _build_character() -> void:
	_body = MeshInstance3D.new()
	_body.name = "Body"
	_body.position = Vector3(0.0, 0.96, 0.0)
	var torso := CapsuleMesh.new()
	torso.radius = 0.29
	torso.height = 1.05
	torso.radial_segments = 12
	_body.mesh = torso
	_body.material_override = _make_material(outfit_color)
	add_child(_body)

	_add_capsule("Head", Vector3(0.0, 1.72, 0.0), 0.22, 0.42, Color(0.72, 0.53, 0.39))
	_add_capsule("LeftArm", Vector3(-0.36, 1.05, 0.0), 0.105, 0.72, outfit_color)
	_add_capsule("RightArm", Vector3(0.36, 1.05, 0.0), 0.105, 0.72, outfit_color)
	_add_capsule("LeftLeg", Vector3(-0.14, 0.30, 0.0), 0.12, 0.62, Color(0.12, 0.16, 0.22))
	_add_capsule("RightLeg", Vector3(0.14, 0.30, 0.0), 0.12, 0.62, Color(0.12, 0.16, 0.22))

	_label = Label3D.new()
	_label.name = "MissionLabel"
	_label.position = Vector3(0.0, 2.45, 0.0)
	_label.font_size = 32
	_label.pixel_size = 0.006
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.outline_size = 8
	_label.modulate = Color.WHITE
	add_child(_label)

func _add_capsule(node_name: String, local_position: Vector3, radius: float, height: float, color: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = node_name
	part.position = local_position
	var capsule := CapsuleMesh.new()
	capsule.radius = radius
	capsule.height = height
	capsule.radial_segments = 10
	part.mesh = capsule
	part.material_override = _make_material(color)
	add_child(part)

func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material

