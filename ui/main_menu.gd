extends Node3D
## Modern Main Menu displaying the player's rotating 3D delivery car in the background.

var _car_pivot: Node3D
var _money_label: Label
var _level_label: Label

func _ready() -> void:
	_build_background_3d()
	_build_ui()

func _build_background_3d() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.09, 0.14, 0.22)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.70, 0.80, 0.95)
	env.ambient_light_energy = 0.85
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40.0, 35.0, 0.0)
	sun.light_energy = 1.2
	add_child(sun)

	var floor_mesh := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 4.6
	cyl.bottom_radius = 4.8
	cyl.height = 0.25
	floor_mesh.mesh = cyl
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.16, 0.20, 0.28)
	fmat.roughness = 0.4
	floor_mesh.material_override = fmat
	floor_mesh.position = Vector3(1.8, -0.15, 0.0)
	add_child(floor_mesh)

	_car_pivot = Node3D.new()
	_car_pivot.position = Vector3(1.8, 0.0, 0.0)
	add_child(_car_pivot)

	var stats := GameState.get_computed_vehicle_stats(GameState.selected_vehicle_id)
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = stats["color"]
	body_mat.roughness = 0.3
	body_mat.metallic = 0.2

	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = stats["body_size"]
	body.mesh = bm
	body.material_override = body_mat
	body.position = Vector3(0.0, 0.55 + stats["body_size"].y * 0.5, 0.0)
	_car_pivot.add_child(body)

	var cabin := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = stats["cabin_size"]
	cabin.mesh = cm
	cabin.material_override = body_mat
	cabin.position = Vector3(0.0, 0.55, 0.0) + stats["cabin_offset"] + Vector3(0.0, stats["cabin_size"].y * 0.5, 0.0)
	_car_pivot.add_child(cabin)

	var cam := Camera3D.new()
	cam.position = Vector3(-1.2, 2.5, 7.2)
	add_child(cam)
	cam.look_at(Vector3(1.2, 1.0, 0.0), Vector3.UP)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	# Top bar: Money & Level
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top.offset_left = -320
	top.offset_right = -24
	top.offset_top = 20
	top.alignment = BoxContainer.ALIGNMENT_END
	top.add_theme_constant_override("separation", 18)
	root.add_child(top)

	_level_label = Label.new()
	_level_label.text = "LVL %d" % GameState.level
	_level_label.add_theme_font_size_override("font_size", 22)
	top.add_child(_level_label)

	_money_label = Label.new()
	_money_label.text = "🪙 %d" % GameState.money
	_money_label.add_theme_font_size_override("font_size", 22)
	_money_label.add_theme_color_override("font_color", Color(0.98, 0.80, 0.24))
	top.add_child(_money_label)

	# Left menu column
	var vbox := VBoxContainer.new()
	vbox.position = Vector2(54, 48)
	vbox.add_theme_constant_override("separation", 12)
	root.add_child(vbox)

	var title := Label.new()
	title.text = Localization.tr_key("app_title")
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", Color(0.98, 0.72, 0.18))
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Low-Poly 3D Android Edition"
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color(0.76, 0.84, 0.94))
	vbox.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 14)
	vbox.add_child(spacer)

	_add_menu_btn(vbox, Localization.tr_key("play"), "res://scenes/game.tscn", Color(0.16, 0.68, 0.36))
	_add_menu_btn(vbox, Localization.tr_key("garage"), "res://scenes/garage.tscn", Color(0.18, 0.44, 0.78))
	_add_menu_btn(vbox, Localization.tr_key("upgrades"), "res://scenes/upgrades.tscn", Color(0.84, 0.48, 0.14))
	_add_menu_btn(vbox, Localization.tr_key("missions"), "res://scenes/missions.tscn", Color(0.52, 0.32, 0.76))
	_add_menu_btn(vbox, Localization.tr_key("profile"), "res://scenes/profile.tscn", Color(0.20, 0.56, 0.56))
	_add_menu_btn(vbox, Localization.tr_key("settings"), "res://scenes/settings.tscn", Color(0.30, 0.35, 0.44))

func _add_menu_btn(parent: Control, label: String, scene_path: String, color: Color) -> void:
	var btn := Button.new()
	btn.text = label
	btn.custom_minimum_size = Vector2(280, 56)
	btn.add_theme_font_size_override("font_size", 20)
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(12)
	btn.add_theme_stylebox_override("normal", sb)
	var hsb := sb.duplicate() as StyleBoxFlat
	hsb.bg_color = color.lightened(0.14)
	btn.add_theme_stylebox_override("hover", hsb)
	btn.pressed.connect(func(): get_tree().change_scene_to_file(scene_path))
	parent.add_child(btn)

func _process(delta: float) -> void:
	if _car_pivot != null:
		_car_pivot.rotate_y(delta * 0.45)
