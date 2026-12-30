extends CanvasLayer
## Landscape mobile HUD with touch controls, mini-map, objective bar, order modal,
## speedometer, battery indicator, camera switcher, and pause overlay.

signal switch_camera_pressed
signal pause_pressed
signal resume_pressed
signal main_menu_pressed
signal recharge_pressed

var player_car: CharacterBody3D

var _minimap: Control
var _money_label: Label
var _level_label: Label
var _objective_label: Label
var _timer_label: Label
var _distance_label: Label
var _speed_label: Label
var _battery_bar: ProgressBar
var _battery_label: Label
var _reverse_btn: Button
var _order_panel: PanelContainer
var _order_info_label: Label
var _toast_label: Label
var _pause_panel: PanelContainer
var _empty_panel: PanelContainer
var _toast_timer: float = 0.0

func _ready() -> void:
	_build_hud()
	_connect_signals()
	_refresh_stats()

func set_player(car: CharacterBody3D) -> void:
	player_car = car
	if player_car != null:
		player_car.speed_changed.connect(_on_speed_changed)
		player_car.battery_changed.connect(_on_battery_changed)
		player_car.battery_empty.connect(_on_battery_empty)

func _make_panel_style(bg: Color = Color(0.07, 0.10, 0.16, 0.80), border: Color = Color(1, 1, 1, 0.14)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb

func _make_touch_btn(text: String, min_size: Vector2, bg: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 20)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(14)
	sb.border_color = Color(1, 1, 1, 0.25)
	sb.set_border_width_all(2)
	btn.add_theme_stylebox_override("normal", sb)
	var pressed_sb := sb.duplicate() as StyleBoxFlat
	pressed_sb.bg_color = bg.lightened(0.22)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("hover", sb)
	return btn

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# TOP LEFT: Minimap + Distance
	var tl := VBoxContainer.new()
	tl.position = Vector2(18, 16)
	root.add_child(tl)
	var minimap_script := load("res://ui/minimap.gd")
	_minimap = Control.new()
	_minimap.set_script(minimap_script)
	tl.add_child(_minimap)
	_distance_label = Label.new()
	_distance_label.text = "No active route"
	_distance_label.add_theme_font_size_override("font_size", 14)
	tl.add_child(_distance_label)

	# TOP CENTER: Objective + Countdown
	var tc := PanelContainer.new()
	tc.add_theme_stylebox_override("panel", _make_panel_style())
	tc.set_anchors_preset(Control.PRESET_CENTER_TOP)
	tc.offset_left = -210
	tc.offset_right = 210
	tc.offset_top = 14
	root.add_child(tc)
	var tc_box := VBoxContainer.new()
	tc.add_child(tc_box)
	_objective_label = Label.new()
	_objective_label.text = "Waiting for delivery order..."
	_objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective_label.add_theme_font_size_override("font_size", 17)
	tc_box.add_child(_objective_label)
	_timer_label = Label.new()
	_timer_label.text = "--:--"
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_label.add_theme_color_override("font_color", Color(0.98, 0.78, 0.25))
	_timer_label.add_theme_font_size_override("font_size", 20)
	tc_box.add_child(_timer_label)

	# TOP RIGHT: Money, Level, Camera, Pause
	var tr := HBoxContainer.new()
	tr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr.offset_left = -350
	tr.offset_right = -18
	tr.offset_top = 16
	tr.alignment = BoxContainer.ALIGNMENT_END
	tr.add_theme_constant_override("separation", 8)
	root.add_child(tr)

	var stats_panel := PanelContainer.new()
	stats_panel.add_theme_stylebox_override("panel", _make_panel_style())
	tr.add_child(stats_panel)
	var sbox := VBoxContainer.new()
	stats_panel.add_child(sbox)
	_money_label = Label.new()
	_money_label.add_theme_font_size_override("font_size", 16)
	_money_label.add_theme_color_override("font_color", Color(0.98, 0.80, 0.24))
	sbox.add_child(_money_label)
	_level_label = Label.new()
	_level_label.add_theme_font_size_override("font_size", 13)
	sbox.add_child(_level_label)

	var cam_btn := _make_touch_btn("CAM", Vector2(68, 52), Color(0.16, 0.26, 0.42, 0.88))
	cam_btn.pressed.connect(func(): switch_camera_pressed.emit())
	tr.add_child(cam_btn)

	var pause_btn := _make_touch_btn("II", Vector2(56, 52), Color(0.24, 0.28, 0.36, 0.88))
	pause_btn.pressed.connect(func(): pause_pressed.emit())
	tr.add_child(pause_btn)

	# BOTTOM LEFT: Steering Buttons
	var bl := HBoxContainer.new()
	bl.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	bl.offset_left = 24
	bl.offset_top = -124
	bl.offset_bottom = -24
	bl.add_theme_constant_override("separation", 14)
	root.add_child(bl)

	var left_btn := _make_touch_btn("◄", Vector2(96, 86), Color(0.12, 0.16, 0.24, 0.82))
	left_btn.button_down.connect(func(): if player_car: player_car.touch_steer = 1.0)
	left_btn.button_up.connect(func(): if player_car: player_car.touch_steer = 0.0)
	bl.add_child(left_btn)

	var right_btn := _make_touch_btn("►", Vector2(96, 86), Color(0.12, 0.16, 0.24, 0.82))
	right_btn.button_down.connect(func(): if player_car: player_car.touch_steer = -1.0)
	right_btn.button_up.connect(func(): if player_car: player_car.touch_steer = 0.0)
	bl.add_child(right_btn)

	# BOTTOM CENTER: Speedometer + Battery
	var bc := PanelContainer.new()
	bc.add_theme_stylebox_override("panel", _make_panel_style())
	bc.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bc.offset_left = -110
	bc.offset_right = 110
	bc.offset_top = -98
	bc.offset_bottom = -18
	root.add_child(bc)
	var bc_box := VBoxContainer.new()
	bc.add_child(bc_box)
	_speed_label = Label.new()
	_speed_label.text = "0 km/h"
	_speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speed_label.add_theme_font_size_override("font_size", 24)
	bc_box.add_child(_speed_label)
	_battery_bar = ProgressBar.new()
	_battery_bar.max_value = 100.0
	_battery_bar.value = 100.0
	_battery_bar.show_percentage = false
	_battery_bar.custom_minimum_size = Vector2(180, 12)
	bc_box.add_child(_battery_bar)
	_battery_label = Label.new()
	_battery_label.text = "BATTERY 100%"
	_battery_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_battery_label.add_theme_font_size_override("font_size", 12)
	bc_box.add_child(_battery_label)

	# BOTTOM RIGHT: Reverse, Brake, Gas
	var br := HBoxContainer.new()
	br.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	br.offset_left = -392
	br.offset_right = -24
	br.offset_top = -124
	br.offset_bottom = -24
	br.alignment = BoxContainer.ALIGNMENT_END
	br.add_theme_constant_override("separation", 12)
	root.add_child(br)

	_reverse_btn = _make_touch_btn("R", Vector2(64, 86), Color(0.28, 0.30, 0.36, 0.85))
	_reverse_btn.pressed.connect(_on_toggle_reverse)
	br.add_child(_reverse_btn)

	var hb_btn := _make_touch_btn("HB", Vector2(64, 86), Color(0.84, 0.48, 0.14, 0.86))
	hb_btn.button_down.connect(func(): if player_car: player_car.touch_handbrake = true)
	hb_btn.button_up.connect(func(): if player_car: player_car.touch_handbrake = false)
	br.add_child(hb_btn)

	var brake_btn := _make_touch_btn("BRAKE", Vector2(96, 86), Color(0.76, 0.20, 0.22, 0.86))
	brake_btn.button_down.connect(func(): if player_car: player_car.touch_brake = 1.0)
	brake_btn.button_up.connect(func(): if player_car: player_car.touch_brake = 0.0)
	br.add_child(brake_btn)

	var gas_btn := _make_touch_btn("GAS", Vector2(102, 86), Color(0.16, 0.68, 0.38, 0.88))
	gas_btn.button_down.connect(func(): if player_car: player_car.touch_throttle = 1.0)
	gas_btn.button_up.connect(func(): if player_car: player_car.touch_throttle = 0.0)
	br.add_child(gas_btn)

	# ORDER OFFER MODAL
	_order_panel = PanelContainer.new()
	_order_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.08, 0.12, 0.19, 0.94), Color(0.96, 0.64, 0.14)))
	_order_panel.set_anchors_preset(Control.PRESET_CENTER)
	_order_panel.offset_left = -220
	_order_panel.offset_right = 220
	_order_panel.offset_top = -130
	_order_panel.offset_bottom = 130
	_order_panel.visible = false
	root.add_child(_order_panel)
	var ov := VBoxContainer.new()
	ov.add_theme_constant_override("separation", 10)
	_order_panel.add_child(ov)
	var otitle := Label.new()
	otitle.text = Localization.tr_key("new_order")
	otitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	otitle.add_theme_font_size_override("font_size", 22)
	otitle.add_theme_color_override("font_color", Color(0.98, 0.72, 0.20))
	ov.add_child(otitle)
	_order_info_label = Label.new()
	_order_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_order_info_label.add_theme_font_size_override("font_size", 16)
	ov.add_child(_order_info_label)
	var ob := HBoxContainer.new()
	ob.alignment = BoxContainer.ALIGNMENT_CENTER
	ob.add_theme_constant_override("separation", 18)
	ov.add_child(ob)
	var reject_btn := _make_touch_btn(Localization.tr_key("reject"), Vector2(140, 48), Color(0.65, 0.22, 0.22))
	reject_btn.pressed.connect(func():
		DeliveryManager.reject_pending_order()
		_order_panel.visible = false
	)
	ob.add_child(reject_btn)
	var accept_btn := _make_touch_btn(Localization.tr_key("accept"), Vector2(140, 48), Color(0.16, 0.66, 0.36))
	accept_btn.pressed.connect(func():
		DeliveryManager.accept_pending_order()
		_order_panel.visible = false
	)
	ob.add_child(accept_btn)

	# TOAST BANNER
	_toast_label = Label.new()
	_toast_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast_label.offset_left = -240
	_toast_label.offset_right = 240
	_toast_label.offset_top = 104
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_size_override("font_size", 20)
	_toast_label.add_theme_color_override("font_color", Color(0.32, 0.98, 0.56))
	_toast_label.visible = false
	root.add_child(_toast_label)

	# PAUSE OVERLAY
	_pause_panel = PanelContainer.new()
	_pause_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.09, 0.14, 0.94)))
	_pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	_pause_panel.offset_left = -160
	_pause_panel.offset_right = 160
	_pause_panel.offset_top = -120
	_pause_panel.offset_bottom = 120
	_pause_panel.visible = false
	root.add_child(_pause_panel)
	var pv := VBoxContainer.new()
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.add_theme_constant_override("separation", 12)
	_pause_panel.add_child(pv)
	var ptitle := Label.new()
	ptitle.text = Localization.tr_key("paused")
	ptitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ptitle.add_theme_font_size_override("font_size", 26)
	pv.add_child(ptitle)
	var rbtn := _make_touch_btn(Localization.tr_key("resume"), Vector2(220, 48), Color(0.16, 0.62, 0.36))
	rbtn.pressed.connect(func(): resume_pressed.emit())
	pv.add_child(rbtn)
	var qbtn := _make_touch_btn(Localization.tr_key("main_menu"), Vector2(220, 48), Color(0.28, 0.34, 0.44))
	qbtn.pressed.connect(func(): main_menu_pressed.emit())
	pv.add_child(qbtn)

	# EMPTY BATTERY PANEL
	_empty_panel = PanelContainer.new()
	_empty_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.14, 0.07, 0.08, 0.94), Color(0.95, 0.25, 0.25)))
	_empty_panel.set_anchors_preset(Control.PRESET_CENTER)
	_empty_panel.offset_left = -170
	_empty_panel.offset_right = 170
	_empty_panel.offset_top = -85
	_empty_panel.offset_bottom = 85
	_empty_panel.visible = false
	root.add_child(_empty_panel)
	var ev := VBoxContainer.new()
	ev.alignment = BoxContainer.ALIGNMENT_CENTER
	ev.add_theme_constant_override("separation", 12)
	_empty_panel.add_child(ev)
	var etitle := Label.new()
	etitle.text = Localization.tr_key("empty_battery")
	etitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etitle.add_theme_font_size_override("font_size", 22)
	ev.add_child(etitle)
	var ch_btn := _make_touch_btn(Localization.tr_key("recharge") + " (Free)", Vector2(260, 50), Color(0.18, 0.64, 0.38))
	ch_btn.pressed.connect(func():
		_empty_panel.visible = false
		recharge_pressed.emit()
	)
	ev.add_child(ch_btn)

func _connect_signals() -> void:
	GameState.state_changed.connect(_refresh_stats)
	DeliveryManager.order_offered.connect(_on_order_offered)
	DeliveryManager.order_updated.connect(_on_order_updated)
	DeliveryManager.order_picked_up.connect(func(_o): show_toast("Package collected! Head to drop-off."))
	DeliveryManager.order_completed.connect(func(_o, payout, bonus, rating):
		show_toast("Delivered! +%d coins (+%d bonus) ★%.1f" % [payout, bonus, rating])
		_objective_label.text = "Waiting for next order..."
		_timer_label.text = "--:--"
	)
	DeliveryManager.order_failed.connect(func(_o):
		show_toast("Order expired!")
		_objective_label.text = "Waiting for next order..."
		_timer_label.text = "--:--"
	)

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_label.visible = false

	if player_car != null and _minimap != null:
		var order := DeliveryManager.active_order
		var has_target := order != null
		var t_pos := order.get_target_position() if has_target else Vector3.ZERO
		var is_drop := order.is_picked_up if has_target else false
		_minimap.update_state(player_car.global_position, player_car.rotation.y, t_pos, has_target, is_drop)
		if has_target:
			var dist := player_car.global_position.distance_to(t_pos)
			_distance_label.text = "Distance: %d m" % int(round(dist))
		else:
			_distance_label.text = "No active route"

func _refresh_stats() -> void:
	_money_label.text = "🪙 %d" % GameState.money
	_level_label.text = "LVL %d  ★%.1f" % [GameState.level, GameState.get_average_rating()]

func _on_speed_changed(speed_kmh: float) -> void:
	_speed_label.text = "%d km/h" % int(round(speed_kmh))

func _on_battery_changed(current: float, max_cap: float) -> void:
	var pct := clampf((current / maxf(1.0, max_cap)) * 100.0, 0.0, 100.0)
	_battery_bar.value = pct
	_battery_label.text = "BATTERY %d%%" % int(round(pct))

func _on_battery_empty() -> void:
	_empty_panel.visible = true

func _on_toggle_reverse() -> void:
	if player_car == null:
		return
	player_car.is_reversing_gear = not player_car.is_reversing_gear
	_reverse_btn.text = "D" if player_car.is_reversing_gear else "R"

func _on_order_offered(order: DeliveryOrder) -> void:
	_order_info_label.text = "%s • %s\nPickup: %s\nDrop-off: %s\nDist: %d m • Reward: %d coins\nTime: %ds" % [
		order.order_id,
		order.package_type,
		order.pickup_name,
		order.dropoff_name,
		int(round(order.distance)),
		order.reward,
		int(round(order.estimated_time)),
	]
	_order_panel.visible = true

func _on_order_updated(order: DeliveryOrder) -> void:
	_objective_label.text = order.get_objective_text()
	var secs := maxi(0, int(ceil(order.remaining_time)))
	_timer_label.text = "%02d:%02d" % [secs / 60, secs % 60]

func show_toast(msg: String) -> void:
	_toast_label.text = msg
	_toast_label.visible = true
	_toast_timer = 3.2

func set_paused(paused: bool) -> void:
	_pause_panel.visible = paused
