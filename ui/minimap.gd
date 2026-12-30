extends Control
## Custom 2D mini-map showing city roads, player arrow, and navigation route line.

var player_pos: Vector3 = Vector3.ZERO
var player_yaw: float = 0.0
var target_pos: Vector3 = Vector3.ZERO
var has_target: bool = false
var target_is_dropoff: bool = false

func _ready() -> void:
	custom_minimum_size = Vector2(150, 150)

func update_state(p_pos: Vector3, p_yaw: float, t_pos: Vector3, active: bool, is_dropoff: bool) -> void:
	player_pos = p_pos
	player_yaw = p_yaw
	target_pos = t_pos
	has_target = active
	target_is_dropoff = is_dropoff
	queue_redraw()

func _world_to_map(pos: Vector3) -> Vector2:
	var half := CityData.GRID_HALF_EXTENT
	var nx := clampf((pos.x + half) / (half * 2.0), 0.0, 1.0)
	var nz := clampf((pos.z + half) / (half * 2.0), 0.0, 1.0)
	return Vector2(nx * size.x, nz * size.y)

func _draw() -> void:
	# Background
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.11, 0.16, 0.88), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.95, 0.65, 0.18, 0.8), false, 2.0)

	# Road grid
	var road_col := Color(0.32, 0.36, 0.42, 0.9)
	for coord in CityData.ROAD_COORDS:
		var a := _world_to_map(Vector3(-CityData.GRID_HALF_EXTENT, 0.0, coord))
		var b := _world_to_map(Vector3(CityData.GRID_HALF_EXTENT, 0.0, coord))
		draw_line(a, b, road_col, 4.0)
		var c := _world_to_map(Vector3(coord, 0.0, -CityData.GRID_HALF_EXTENT))
		var d := _world_to_map(Vector3(coord, 0.0, CityData.GRID_HALF_EXTENT))
		draw_line(c, d, road_col, 4.0)

	var p_map := _world_to_map(player_pos)

	# Route line & marker
	if has_target:
		var t_map := _world_to_map(target_pos)
		var marker_col := Color(0.22, 0.88, 0.45) if target_is_dropoff else Color(0.98, 0.62, 0.16)
		draw_line(p_map, t_map, marker_col, 2.5)
		draw_circle(t_map, 6.0, marker_col)
		draw_circle(t_map, 3.0, Color.WHITE)

	# Player arrow
	var dir := Vector2(-sin(player_yaw), -cos(player_yaw))
	var perp := Vector2(-dir.y, dir.x)
	var tip := p_map + dir * 7.5
	var left := p_map - dir * 5.0 + perp * 4.5
	var right := p_map - dir * 5.0 - perp * 4.5
	draw_colored_polygon(PackedVector2Array([tip, left, right]), Color(0.25, 0.72, 1.0))
