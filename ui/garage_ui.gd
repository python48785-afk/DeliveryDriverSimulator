extends Control
## Garage screen allowing players to inspect, buy, and select delivery vehicles.

var _list: VBoxContainer
var _money_label: Label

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
	root.add_theme_constant_override("separation", 16)
	margin.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var back_btn := Button.new()
	back_btn.text = "← " + Localization.tr_key("back")
	back_btn.custom_minimum_size = Vector2(130, 48)
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	header.add_child(back_btn)

	var title := Label.new()
	title.text = "  " + Localization.tr_key("garage")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 30)
	header.add_child(title)

	_money_label = Label.new()
	_money_label.add_theme_font_size_override("font_size", 24)
	_money_label.add_theme_color_override("font_color", Color(0.98, 0.80, 0.24))
	header.add_child(_money_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 12)
	scroll.add_child(_list)

func _refresh() -> void:
	_money_label.text = "🪙 %d  |  LVL %d" % [GameState.money, GameState.level]
	for child in _list.get_children():
		child.queue_free()

	for v in VehicleCatalog.VEHICLES:
		var vid: String = v["id"]
		var owned := vid in GameState.owned_vehicles
		var selected := vid == GameState.selected_vehicle_id
		var stats := GameState.get_computed_vehicle_stats(vid)

		var panel := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.14, 0.20, 0.28) if not selected else Color(0.14, 0.30, 0.24)
		sb.set_corner_radius_all(12)
		sb.border_color = Color(0.24, 0.88, 0.48) if selected else Color(1, 1, 1, 0.14)
		sb.set_border_width_all(2)
		sb.content_margin_left = 18
		sb.content_margin_right = 18
		sb.content_margin_top = 14
		sb.content_margin_bottom = 14
		panel.add_theme_stylebox_override("panel", sb)
		_list.add_child(panel)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		panel.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var name_lbl := Label.new()
		name_lbl.text = "%s  (Unlock LVL %d)" % [v["name"], int(v["unlock_level"])]
		name_lbl.add_theme_font_size_override("font_size", 22)
		info.add_child(name_lbl)

		var stat_lbl := Label.new()
		stat_lbl.text = "Speed: %d  •  Accel: %.1f  •  Handling: %.1f  •  Battery: %d  •  Capacity: %d" % [
			int(round(float(stats["max_speed"]) * 3.6)),
			float(stats["acceleration"]),
			float(stats["handling"]),
			int(round(float(stats["battery_capacity"]))),
			int(stats["delivery_capacity"]),
		]
		stat_lbl.add_theme_color_override("font_color", Color(0.78, 0.86, 0.94))
		info.add_child(stat_lbl)

		var action_btn := Button.new()
		action_btn.custom_minimum_size = Vector2(180, 50)
		if selected:
			action_btn.text = "SELECTED"
			action_btn.disabled = true
		elif owned:
			action_btn.text = "SELECT"
			action_btn.pressed.connect(func():
				GameState.select_vehicle(vid)
				_refresh()
			)
		elif GameState.level < int(v["unlock_level"]):
			action_btn.text = "LOCKED (LVL %d)" % int(v["unlock_level"])
			action_btn.disabled = true
		else:
			action_btn.text = "BUY %d" % int(v["price"])
			action_btn.disabled = GameState.money < int(v["price"])
			action_btn.pressed.connect(func():
				GameState.buy_vehicle(vid)
				_refresh()
			)
		row.add_child(action_btn)
