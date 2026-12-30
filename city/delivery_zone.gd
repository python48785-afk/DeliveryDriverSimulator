extends Area3D
## Glowing pulsing pickup/drop-off zone beacon.

signal player_entered_zone

var zone_color: Color = Color(0.15, 0.92, 0.45)
var _ring: MeshInstance3D
var _pillar: MeshInstance3D
var _time: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2

	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 5.5
	cyl.height = 4.0
	col.shape = cyl
	col.position = Vector3(0.0, 2.0, 0.0)
	add_child(col)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(zone_color.r, zone_color.g, zone_color.b, 0.45)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = zone_color
	mat.emission_energy_multiplier = 2.0

	_ring = MeshInstance3D.new()
	var ring_mesh := CylinderMesh.new()
	ring_mesh.top_radius = 5.2
	ring_mesh.bottom_radius = 5.2
	ring_mesh.height = 0.25
	_ring.mesh = ring_mesh
	_ring.material_override = mat
	_ring.position = Vector3(0.0, 0.16, 0.0)
	add_child(_ring)

	_pillar = MeshInstance3D.new()
	var p_mesh := CylinderMesh.new()
	p_mesh.top_radius = 0.6
	p_mesh.bottom_radius = 0.6
	p_mesh.height = 18.0
	_pillar.mesh = p_mesh
	var p_mat := mat.duplicate() as StandardMaterial3D
	p_mat.albedo_color = Color(zone_color.r, zone_color.g, zone_color.b, 0.22)
	_pillar.material_override = p_mat
	_pillar.position = Vector3(0.0, 9.0, 0.0)
	add_child(_pillar)

	body_entered.connect(_on_body_entered)

func set_zone_color(color: Color) -> void:
	zone_color = color
	if _ring != null and _ring.material_override is StandardMaterial3D:
		var m := _ring.material_override as StandardMaterial3D
		m.albedo_color = Color(color.r, color.g, color.b, 0.45)
		m.emission = color
	if _pillar != null and _pillar.material_override is StandardMaterial3D:
		var pm := _pillar.material_override as StandardMaterial3D
		pm.albedo_color = Color(color.r, color.g, color.b, 0.22)
		pm.emission = color

func _process(delta: float) -> void:
	_time += delta * 3.0
	var s := 1.0 + sin(_time) * 0.08
	if _ring != null:
		_ring.scale = Vector3(s, 1.0, s)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_entered_zone.emit()
