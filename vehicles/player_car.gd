extends CharacterBody3D
## Responsive, mobile-friendly 3D delivery vehicle controller.
## Supports keyboard and touch inputs, suspension tilt, battery drain, and collisions.

signal speed_changed(speed_kmh: float)
signal battery_changed(current: float, max_cap: float)
signal battery_empty

var max_speed: float = 26.0
var acceleration: float = 14.0
var braking: float = 18.0
var handling: float = 2.4
var battery_capacity: float = 100.0
var battery: float = 100.0

var current_speed: float = 0.0
var steer_angle: float = 0.0
var is_reversing_gear: bool = false

# External touch inputs set by HUD
var touch_throttle: float = 0.0
var touch_brake: float = 0.0
var touch_steer: float = 0.0
var touch_handbrake: bool = false

var _chassis: Node3D
var _wheels: Array[Node3D] = []
var _front_pivots: Array[Node3D] = []
var _body_mat: StandardMaterial3D
var _gravity: float = 9.8
var _empty_emitted: bool = false
var _pitch_tilt: float = 0.0
var _roll_tilt: float = 0.0

func _ready() -> void:
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	_build_collision()
	apply_vehicle_config(GameState.selected_vehicle_id)

func _build_collision() -> void:
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.9, 1.3, 4.0)
	col.shape = box
	col.position = Vector3(0.0, 0.75, 0.0)
	add_child(col)

func apply_vehicle_config(vehicle_id: String) -> void:
	var stats := GameState.get_computed_vehicle_stats(vehicle_id)
	max_speed = float(stats["max_speed"])
	acceleration = float(stats["acceleration"])
	braking = float(stats["braking"])
	handling = float(stats["handling"])
	battery_capacity = float(stats["battery_capacity"])
	battery = battery_capacity
	_empty_emitted = false
	_rebuild_visuals(stats)
	battery_changed.emit(battery, battery_capacity)

func recharge_battery() -> void:
	battery = battery_capacity
	_empty_emitted = false
	battery_changed.emit(battery, battery_capacity)

func set_paint_color(color: Color) -> void:
	if _body_mat != null:
		_body_mat.albedo_color = color

func _rebuild_visuals(stats: Dictionary) -> void:
	if _chassis != null:
		_chassis.queue_free()
	_wheels.clear()
	_front_pivots.clear()

	_chassis = Node3D.new()
	_chassis.position = Vector3(0.0, 0.52, 0.0)
	add_child(_chassis)

	_body_mat = StandardMaterial3D.new()
	_body_mat.albedo_color = stats["color"]
	_body_mat.roughness = 0.35
	_body_mat.metallic = 0.15

	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.18, 0.32, 0.48)
	glass_mat.roughness = 0.12
	glass_mat.metallic = 0.4

	var dark_mat := StandardMaterial3D.new()
	dark_mat.albedo_color = Color(0.12, 0.13, 0.16)
	dark_mat.roughness = 0.85

	var light_mat := StandardMaterial3D.new()
	light_mat.albedo_color = Color(1.0, 0.96, 0.72)
	light_mat.emission_enabled = true
	light_mat.emission = Color(1.0, 0.92, 0.55)
	light_mat.emission_energy_multiplier = 1.4

	var tail_mat := StandardMaterial3D.new()
	tail_mat.albedo_color = Color(0.95, 0.15, 0.15)
	tail_mat.emission_enabled = true
	tail_mat.emission = Color(0.95, 0.15, 0.15)
	tail_mat.emission_energy_multiplier = 1.2

	var body_size: Vector3 = stats["body_size"]
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = body_size
	body.mesh = body_mesh
	body.material_override = _body_mat
	body.position = Vector3(0.0, body_size.y * 0.5, 0.0)
	_chassis.add_child(body)

	var cabin_size: Vector3 = stats["cabin_size"]
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = cabin_size
	cabin.mesh = cabin_mesh
	cabin.material_override = _body_mat
	cabin.position = stats["cabin_offset"] + Vector3(0.0, cabin_size.y * 0.5, 0.0)
	_chassis.add_child(cabin)

	var windshield := MeshInstance3D.new()
	var ws_mesh := BoxMesh.new()
	ws_mesh.size = Vector3(cabin_size.x * 0.92, cabin_size.y * 0.68, cabin_size.z * 0.82)
	windshield.mesh = ws_mesh
	windshield.material_override = glass_mat
	windshield.position = cabin.position + Vector3(0.0, 0.04, 0.0)
	_chassis.add_child(windshield)

	# Headlights (+Z is forward for visual? We drive along -Z in Godot)
	var front_z := -body_size.z * 0.5
	var rear_z := body_size.z * 0.5
	for sx in [-1.0, 1.0]:
		var hl := MeshInstance3D.new()
		var hl_mesh := BoxMesh.new()
		hl_mesh.size = Vector3(0.36, 0.18, 0.08)
		hl.mesh = hl_mesh
		hl.material_override = light_mat
		hl.position = Vector3(sx * body_size.x * 0.34, body_size.y * 0.55, front_z - 0.02)
		_chassis.add_child(hl)

		var tl := MeshInstance3D.new()
		var tl_mesh := BoxMesh.new()
		tl_mesh.size = Vector3(0.38, 0.18, 0.08)
		tl.mesh = tl_mesh
		tl.material_override = tail_mat
		tl.position = Vector3(sx * body_size.x * 0.34, body_size.y * 0.55, rear_z + 0.02)
		_chassis.add_child(tl)

	# Wheels
	var wheel_x := body_size.x * 0.5 + 0.04
	var wheel_positions := [
		Vector3(-wheel_x, 0.36, front_z + 0.78),
		Vector3(wheel_x, 0.36, front_z + 0.78),
		Vector3(-wheel_x, 0.36, rear_z - 0.78),
		Vector3(wheel_x, 0.36, rear_z - 0.78),
	]
	for i in range(4):
		var pivot := Node3D.new()
		pivot.position = wheel_positions[i]
		add_child(pivot)
		var wheel := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.36
		cyl.bottom_radius = 0.36
		cyl.height = 0.28
		cyl.radial_segments = 12
		wheel.mesh = cyl
		wheel.rotation.z = PI * 0.5
		wheel.material_override = dark_mat
		pivot.add_child(wheel)
		_wheels.append(wheel)
		if i < 2:
			_front_pivots.append(pivot)

func _physics_process(delta: float) -> void:
	var throttle := maxf(touch_throttle, Input.get_action_strength("accelerate"))
	var brake_input := maxf(touch_brake, Input.get_action_strength("brake"))
	var steer_input := touch_steer + (Input.get_action_strength("steer_left") - Input.get_action_strength("steer_right"))
	steer_input = clampf(steer_input, -1.0, 1.0)
	var hb := touch_handbrake or Input.is_action_pressed("handbrake")

	var has_power := battery > 0.0
	if not has_power:
		throttle = 0.0
		if not _empty_emitted:
			_empty_emitted = true
			battery_empty.emit()

	# Longitudinal speed control
	if is_reversing_gear and throttle > 0.0:
		current_speed -= acceleration * 0.65 * throttle * delta
	elif throttle > 0.0:
		current_speed += acceleration * throttle * delta

	if brake_input > 0.0:
		if current_speed > 0.8:
			current_speed -= braking * brake_input * delta
		else:
			current_speed -= acceleration * 0.55 * brake_input * delta

	if hb:
		current_speed = move_toward(current_speed, 0.0, braking * 1.4 * delta)

	# Natural rolling drag
	if throttle <= 0.01 and brake_input <= 0.01 and not hb:
		current_speed = move_toward(current_speed, 0.0, 5.5 * delta)

	current_speed = clampf(current_speed, -max_speed * 0.42, max_speed)

	# Battery consumption proportional to throttle & movement
	if absf(current_speed) > 0.5 and throttle > 0.0 and has_power:
		var drain := (0.45 + absf(current_speed) * 0.025) * throttle * delta
		battery = maxf(0.0, battery - drain)
		battery_changed.emit(battery, battery_capacity)

	# Steering (scales smoothly with speed)
	var speed_factor := clampf(absf(current_speed) / 6.0, 0.0, 1.0)
	var turn_dir := 1.0 if current_speed >= -0.05 else -1.0
	var yaw_rate := steer_input * handling * speed_factor * turn_dir
	if hb and absf(current_speed) > 4.0:
		yaw_rate *= 1.35
	rotate_y(yaw_rate * delta)

	# Horizontal velocity along car forward (-Z)
	var forward := -global_transform.basis.z
	velocity.x = forward.x * current_speed
	velocity.z = forward.z * current_speed
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()

	# Dampen speed slightly on wall/traffic collision
	if get_slide_collision_count() > 0:
		for i in range(get_slide_collision_count()):
			var col := get_slide_collision(i)
			if absf(col.get_normal().y) < 0.5:
				current_speed *= 0.68
				break

	# Clamp inside city bounds
	global_position.x = clampf(global_position.x, -CityData.GRID_HALF_EXTENT + 4.0, CityData.GRID_HALF_EXTENT - 4.0)
	global_position.z = clampf(global_position.z, -CityData.GRID_HALF_EXTENT + 4.0, CityData.GRID_HALF_EXTENT - 4.0)

	# Visual suspension tilt & wheel animation
	if _chassis != null:
		var target_pitch := clampf((throttle - brake_input) * -0.045, -0.07, 0.07)
		var target_roll := clampf(steer_input * speed_factor * 0.075, -0.1, 0.1)
		_pitch_tilt = lerpf(_pitch_tilt, target_pitch, delta * 8.0)
		_roll_tilt = lerpf(_roll_tilt, target_roll, delta * 8.0)
		_chassis.rotation.x = _pitch_tilt
		_chassis.rotation.z = _roll_tilt

	for pivot in _front_pivots:
		pivot.rotation.y = lerpf(pivot.rotation.y, steer_input * 0.42, delta * 10.0)
	for wheel in _wheels:
		wheel.rotate_x(-current_speed * delta * 2.2)

	speed_changed.emit(absf(current_speed) * 3.6)

func get_speed_kmh() -> float:
	return absf(current_speed) * 3.6
