extends Camera3D
## Smooth third-person follow camera with 3 selectable camera modes.

@export var target_path: NodePath

var mode: int = 0 # 0 = Chase, 1 = Far, 2 = Close/Hood
var _target: Node3D

const MODES: Array[Dictionary] = [
	{"offset": Vector3(0.0, 5.2, 10.5), "look_ahead": Vector3(0.0, 1.2, -3.5)},
	{"offset": Vector3(0.0, 9.5, 16.5), "look_ahead": Vector3(0.0, 0.8, -5.0)},
	{"offset": Vector3(0.0, 2.5, 4.6), "look_ahead": Vector3(0.0, 1.3, -8.0)},
]

func _ready() -> void:
	if not target_path.is_empty():
		_target = get_node_or_null(target_path)

func set_target(node: Node3D) -> void:
	_target = node

func cycle_mode() -> void:
	mode = (mode + 1) % MODES.size()

func _physics_process(delta: float) -> void:
	if _target == null:
		return
	var cfg: Dictionary = MODES[mode]
	var basis: Basis = _target.global_transform.basis
	var offset: Vector3 = cfg["offset"]
	var look_ahead: Vector3 = cfg["look_ahead"]
	var desired_pos: Vector3 = _target.global_position + basis * offset
	desired_pos.y = maxf(desired_pos.y, 1.8)
	global_position = global_position.lerp(desired_pos, clampf(delta * 7.5, 0.0, 1.0))

	var look_pos: Vector3 = _target.global_position + basis * look_ahead
	look_at(look_pos, Vector3.UP)
