extends Control
## Settings screen with audio toggles, graphics quality, language preview, and save reset.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()

func _build_ui() -> void:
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
	title.text = "  " + Localization.tr_key("settings")
	title.add_theme_font_size_override("font_size", 30)
	header.add_child(title)

	var music_cb := CheckButton.new()
	music_cb.text = "Music Enabled"
	music_cb.button_pressed = bool(GameState.settings.get("music_enabled", true))
	music_cb.toggled.connect(func(v):
		GameState.settings["music_enabled"] = v
		GameState.save_progress()
	)
	root.add_child(music_cb)

	var sfx_cb := CheckButton.new()
	sfx_cb.text = "Sound Effects Enabled"
	sfx_cb.button_pressed = bool(GameState.settings.get("sfx_enabled", true))
	sfx_cb.toggled.connect(func(v):
		GameState.settings["sfx_enabled"] = v
		GameState.save_progress()
	)
	root.add_child(sfx_cb)

	var lang_btn := Button.new()
	lang_btn.custom_minimum_size = Vector2(280, 48)
	lang_btn.text = "Language: %s (tap to toggle)" % Localization.current_locale.to_upper()
	lang_btn.pressed.connect(func():
		var next_loc := "ar" if Localization.current_locale == "en" else "en"
		Localization.set_locale(next_loc)
		GameState.settings["locale"] = next_loc
		GameState.save_progress()
		lang_btn.text = "Language: %s (tap to toggle)" % next_loc.to_upper()
	)
	root.add_child(lang_btn)

	var reset_btn := Button.new()
	reset_btn.custom_minimum_size = Vector2(280, 50)
	reset_btn.text = "Reset Local Save Progress"
	reset_btn.pressed.connect(func():
		GameState.reset_progress()
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	root.add_child(reset_btn)
