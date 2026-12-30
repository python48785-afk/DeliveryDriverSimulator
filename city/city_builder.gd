extends Node3D
## Procedurally constructs an optimized low-poly 3D city for Android (30-60 FPS).
## Uses CityData so roads, POIs, and minimap stay aligned.

func _ready() -> void:
	_build_ground()
	_build_roads()
	_build_buildings()
	_build_decorations()

func _make_mat(color: Color, roughness: float = 0.85, emissive: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	if emissive:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 1.6
	return mat

func _build_ground() -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	var size := CityData.GRID_HALF_EXTENT * 2.0 + 40.0
	shape.size = Vector3(size, 1.0, size)
	col.shape = shape
	col.position = Vector3(0.0, -0.5, 0.0)
	body.add_child(col)

	var mesh_inst := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(size, size)
	mesh_inst.mesh = plane
	mesh_inst.material_override = _make_mat(Color(0.32, 0.56, 0.30))
	body.add_child(mesh_inst)
	add_child(body)

func _build_roads() -> void:
	var road_mat := _make_mat(Color(0.20, 0.22, 0.25), 0.92)
	var line_mat := _make_mat(Color(0.95, 0.86, 0.30), 0.6)
	var sidewalk_mat := _make_mat(Color(0.68, 0.70, 0.72), 0.9)
	var span := CityData.GRID_HALF_EXTENT * 2.0
	var rw := CityData.ROAD_WIDTH

	for coord in CityData.ROAD_COORDS:
		# East-West road
		_add_box(Vector3(span, 0.04, rw), Vector3(0.0, 0.02, coord), road_mat, false)
		# North-South road
		_add_box(Vector3(rw, 0.04, span), Vector3(coord, 0.02, 0.0), road_mat, false)
		# Sidewalk strips
		_add_box(Vector3(span, 0.08, 1.6), Vector3(0.0, 0.04, coord - rw * 0.5 - 0.8), sidewalk_mat, false)
		_add_box(Vector3(span, 0.08, 1.6), Vector3(0.0, 0.04, coord + rw * 0.5 + 0.8), sidewalk_mat, false)

		# Dashed lane dividers
		var step := -CityData.GRID_HALF_EXTENT + 8.0
		while step < CityData.GRID_HALF_EXTENT - 6.0:
			_add_box(Vector3(4.2, 0.05, 0.32), Vector3(step, 0.03, coord), line_mat, false)
			_add_box(Vector3(0.32, 0.05, 4.2), Vector3(coord, 0.03, step), line_mat, false)
			step += 12.0

func _build_buildings() -> void:
	var block_centers := [-120.0, -60.0, 0.0, 60.0, 120.0]
	var palette := [
		Color(0.82, 0.74, 0.64),
		Color(0.68, 0.76, 0.84),
		Color(0.86, 0.60, 0.52),
		Color(0.72, 0.82, 0.74),
		Color(0.78, 0.70, 0.82),
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 42

	for bx in block_centers:
		for bz in block_centers:
			# Keep center spawn area clear
			if absf(bx) < 10.0 and absf(bz) < 10.0:
				continue
			# Place 1-2 low-poly buildings per block
			var w := rng.randf_range(16.0, 26.0)
			var d := rng.randf_range(16.0, 26.0)
			var h := rng.randf_range(10.0, 32.0)
			var color: Color = palette[rng.randi_range(0, palette.size() - 1)]
			_add_box(Vector3(w, h, d), Vector3(bx, h * 0.5, bz), _make_mat(color, 0.75), true)

			# Roof cap for silhouette polish
			_add_box(Vector3(w + 0.8, 1.0, d + 0.8), Vector3(bx, h + 0.5, bz), _make_mat(color.darkened(0.22)), false)

	# Distinct colored canopies for Pickup POIs (restaurants / supermarkets / mall)
	for spot in CityData.PICKUP_SPOTS:
		var pos: Vector3 = spot["pos"]
		var col := Color(0.95, 0.42, 0.16)
		if spot["type"] == "Grocery":
			col = Color(0.16, 0.72, 0.38)
		elif spot["type"] == "Package":
			col = Color(0.24, 0.52, 0.94)
		_add_box(Vector3(10.0, 0.5, 6.0), pos + Vector3(0.0, 4.2, -5.0), _make_mat(col, 0.4), false)

func _build_decorations() -> void:
	var trunk_mat := _make_mat(Color(0.42, 0.28, 0.18))
	var leaf_mat := _make_mat(Color(0.18, 0.58, 0.24))
	var pole_mat := _make_mat(Color(0.32, 0.35, 0.38), 0.5)
	var red_mat := _make_mat(Color(0.95, 0.2, 0.2), 0.3, true)
	var green_mat := _make_mat(Color(0.2, 0.92, 0.35), 0.3, true)
	var lamp_mat := _make_mat(Color(1.0, 0.94, 0.72), 0.2, true)

	# Traffic lights at main intersections
	for rx in CityData.ROAD_COORDS:
		for rz in CityData.ROAD_COORDS:
			var corner := Vector3(rx + 7.5, 0.0, rz + 7.5)
			_add_box(Vector3(0.28, 5.2, 0.28), corner + Vector3(0.0, 2.6, 0.0), pole_mat, false)
			_add_box(Vector3(0.65, 1.35, 0.45), corner + Vector3(0.0, 4.9, 0.0), pole_mat, false)
			_add_box(Vector3(0.28, 0.28, 0.5), corner + Vector3(0.0, 5.25, 0.0), red_mat, false)
			_add_box(Vector3(0.28, 0.28, 0.5), corner + Vector3(0.0, 4.6, 0.0), green_mat, false)

	# Streetlights & trees along outer avenues
	for x in [-60.0, 0.0, 60.0]:
		for z in [-80.0, -40.0, 40.0, 80.0]:
			var tpos := Vector3(x + 14.0, 0.0, z + 14.0)
			_add_box(Vector3(0.5, 2.6, 0.5), tpos + Vector3(0.0, 1.3, 0.0), trunk_mat, false)
			var crown := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 2.0
			sphere.height = 3.8
			sphere.radial_segments = 8
			sphere.rings = 4
			crown.mesh = sphere
			crown.material_override = leaf_mat
			crown.position = tpos + Vector3(0.0, 4.0, 0.0)
			add_child(crown)

	for coord in CityData.ROAD_COORDS:
		for offset in [-60.0, 0.0, 60.0]:
			var lpos := Vector3(coord - 7.5, 0.0, offset)
			_add_box(Vector3(0.2, 5.0, 0.2), lpos + Vector3(0.0, 2.5, 0.0), pole_mat, false)
			_add_box(Vector3(0.8, 0.2, 0.4), lpos + Vector3(0.35, 5.0, 0.0), lamp_mat, false)

func _add_box(size: Vector3, pos: Vector3, mat: Material, with_collision: bool) -> void:
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_inst.mesh = box
	mesh_inst.material_override = mat
	if with_collision:
		var body := StaticBody3D.new()
		body.position = pos
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.add_child(col)
		body.add_child(mesh_inst)
		add_child(body)
	else:
		mesh_inst.position = pos
		add_child(mesh_inst)
