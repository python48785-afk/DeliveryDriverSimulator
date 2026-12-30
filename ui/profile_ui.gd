extends Control
## Player profile summary screen showing level, XP, earnings, rating, and deliveries.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.12, 0.18)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 32)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 18)
	margin.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var back_btn := Button.new()
	back_btn.text = "← " + Localization.tr_key("back")
	back_btn.custom_minimum_size = Vector2(130, 48)
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	header.add_child(back_btn)

	var title := Label.new()
	title.text = "  " + Localization.tr_key("profile")
	title.add_theme_font_size_override("font_size", 30)
	header.add_child(title)

	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.20, 0.28)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", sb)
	root.add_child(panel)

	var stats := Label.new()
	stats.add_theme_font_size_override("font_size", 22)
	stats.text = "Driver Name: %s\nPlayer Level: %d\nXP: %d / %d\nCurrent Balance: %d coins\nTotal Earnings: %d coins\nDeliveries Completed: %d\nCustomer Rating: ★ %.2f / 5.0\nOwned Vehicles: %d / %d\nCompleted Missions: %d / %d" % [
		GameState.player_name,
		GameState.level,
		GameState.xp,
		GameState.get_xp_for_next_level(),
		GameState.money,
		GameState.total_earnings,
		GameState.deliveries_completed,
		GameState.get_average_rating(),
		GameState.owned_vehicles.size(),
		VehicleCatalog.VEHICLES.size(),
		GameState.completed_missions.size(),
		MissionCatalog.MISSIONS.size(),
	]
	panel.add_child(stats)
