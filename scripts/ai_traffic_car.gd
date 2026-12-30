extends CharacterBody3D
## Lightweight AI traffic vehicle looping along CityData.TRAFFIC_LOOPS.

var loop_index: int = 0
var waypoint_index: int = 0
var drive_speed: float = 10.0
var car_color: Color = Color(0.82, 0.84, 0.88)

func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	_build_visual()
	var loop: Array = CityData.TRAFFIC_LOOPS[loop_index % CityData.TRAFFIC_LOOPS.size()]
	global_position = loop[waypoint_index % loop.size()]

func _build_visual() -> void:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.85, 1.35, 3.8)
	col.shape = shape
	col.position = Vector3(0.0, 0.72, 0.0)
	add_child(col)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = car_color
	mat.roughness = 0.5

	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.8, 0.65, 3.6)
	body.mesh = bm
	body.material_override = mat
	body.position = Vector3(0.0, 0.55, 0.0)
	add_child(body)

	var top := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(1.55, 0.5, 1.8)
	top.mesh = tm
	top.material_override = mat
	top.position = Vector3(0.0, 1.1, 0.0)
	add_child(top)

func _physics_process(delta: float) -> void:
	var loop: Array = CityData.TRAFFIC_LOOPS[loop_index % CityData.TRAFFIC_LOOPS.size()]
	var target: Vector3 = loop[waypoint_index % loop.size()]
	var diff := target - global_position
	diff.y = 0.0
	if diff.length() < 4.0:
		waypoint_index = (waypoint_index + 1) % loop.size()
		return
	var dir := diff.normalized()
	velocity = dir * drive_speed
	move_and_slide()
	var target_yaw := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, delta * 5.0)
