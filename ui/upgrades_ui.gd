extends Control
## Vehicle upgrade & paint customization screen.

var _list: VBoxContainer
var _money_label: Label
var _paint_row: HBoxContainer

const UPGRADE_ITEMS: Array[Dictionary] = [
	{"key": "motor", "label": "Motor Power"},
	{"key": "battery", "label": "Battery Capacity"},
	{"key": "braking", "label": "Braking"},
	{"key": "steering", "label": "Steering"},
	{"key": "tires", "label": "Tires"},
	{"key": "storage", "label": "Delivery Storage"},
]

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_refresh()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.12, 0.18)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 28)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	margin.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var back_btn := Button.new()
	back_btn.text = "← " + Localization.tr_key("back")
	back_btn.custom_minimum_size = Vector2(130, 48)
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	header.add_child(back_btn)

	var title := Label.new()
	title.text = "  " + Localization.tr_key("upgrades") + " — " + GameState.get_selected_vehicle_data()["name"]
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 28)
	header.add_child(title)

	_money_label = Label.new()
	_money_label.add_theme_font_size_override("font_size", 24)
	_money_label.add_theme_color_override("font_color", Color(0.98, 0.80, 0.24))
	header.add_child(_money_label)

	var paint_lbl := Label.new()
	paint_lbl.text = "Paint Color:"
	paint_lbl.add_theme_font_size_override("font_size", 18)
	root.add_child(paint_lbl)

	_paint_row = HBoxContainer.new()
	_paint_row.add_theme_constant_override("separation", 10)
	root.add_child(_paint_row)
	for p in VehicleCatalog.PAINT_PALETTE:
		var btn := Button.new()
		btn.text = p["name"]
		btn.custom_minimum_size = Vector2(118, 42)
		var sb := StyleBoxFlat.new()
		sb.bg_color = p["color"]
		sb.set_corner_radius_all(8)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_color_override("font_color", Color(0.05, 0.05, 0.08) if p["color"].get_luminance() > 0.45 else Color.WHITE)
		btn.pressed.connect(func():
			GameState.set_vehicle_paint(GameState.selected_vehicle_id, p["color"])
			_refresh()
		)
		_paint_row.add_child(btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 10)
	scroll.add_child(_list)

func _refresh() -> void:
	_money_label.text = "🪙 %d" % GameState.money
	for child in _list.get_children():
		child.queue_free()

	var vid := GameState.selected_vehicle_id
	for item in UPGRADE_ITEMS:
		var key: String = item["key"]
		var lvl := GameState.get_upgrade_level(vid, key)
		var maxed := lvl >= GameState.MAX_UPGRADE_LEVEL
		var cost := GameState.get_upgrade_cost(key, lvl)

		var panel := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.14, 0.20, 0.28)
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 16
		sb.content_margin_right = 16
		sb.content_margin_top = 12
		sb.content_margin_bottom = 12
		panel.add_theme_stylebox_override("panel", sb)
		_list.add_child(panel)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		panel.add_child(row)

		var lbl := Label.new()
		lbl.text = "%s  (Lv %d / %d)" % [item["label"], lvl, GameState.MAX_UPGRADE_LEVEL]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 20)
		row.add_child(lbl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(180, 44)
		if maxed:
			btn.text = "MAXED"
			btn.disabled = true
		else:
			btn.text = "UPGRADE (%d)" % cost
			btn.disabled = GameState.money < cost
			btn.pressed.connect(func():
				GameState.buy_upgrade(vid, key)
				_refresh()
			)
		row.add_child(btn)
