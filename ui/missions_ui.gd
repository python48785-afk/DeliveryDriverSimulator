extends Control
## Missions list displaying progress and completion rewards.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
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
	title.text = "  " + Localization.tr_key("missions")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 30)
	header.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)

	for m in MissionCatalog.MISSIONS:
		var mid: String = m["id"]
		var done := mid in GameState.completed_missions
		var prog := int(GameState.mission_progress.get(mid, 0))
		var target := int(m["target_count"])

		var panel := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.12, 0.28, 0.20) if done else Color(0.14, 0.20, 0.28)
		sb.set_corner_radius_all(12)
		sb.content_margin_left = 18
		sb.content_margin_right = 18
		sb.content_margin_top = 12
		sb.content_margin_bottom = 12
		panel.add_theme_stylebox_override("panel", sb)
		list.add_child(panel)

		var row := HBoxContainer.new()
		panel.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var t := Label.new()
		t.text = "%s  [%s]" % [m["title"], m["type"]]
		t.add_theme_font_size_override("font_size", 20)
		info.add_child(t)

		var d := Label.new()
		d.text = "%s  •  Reward: %d coins, %d XP" % [m["description"], int(m["reward_coins"]), int(m["reward_xp"])]
		d.add_theme_color_override("font_color", Color(0.78, 0.86, 0.94))
		info.add_child(d)

		var status := Label.new()
		status.text = "COMPLETED ✓" if done else "%d / %d" % [mini(prog, target), target]
		status.add_theme_font_size_override("font_size", 20)
		status.add_theme_color_override("font_color", Color(0.32, 0.96, 0.54) if done else Color(0.98, 0.78, 0.24))
		row.add_child(status)
