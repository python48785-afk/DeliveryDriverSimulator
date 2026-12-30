extends Node3D
## Orchestrates the 3D city, player car, AI traffic, delivery zones, camera, and HUD.

var _player: CharacterBody3D
var _camera: Camera3D
var _hud: CanvasLayer
var _zone: Area3D
var _offer_cooldown: float = 2.0

func _ready() -> void:
	_setup_environment()
	_spawn_city()
	_spawn_player()
	_spawn_traffic()
	_spawn_delivery_zone()
	_spawn_hud()
	_connect_delivery_events()

func _setup_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, 35.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.54, 0.78, 0.96)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.82, 0.92)
	env.ambient_light_energy = 0.65
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _spawn_city() -> void:
	var city := Node3D.new()
	city.set_script(load("res://city/city_builder.gd"))
	add_child(city)

func _spawn_player() -> void:
	var scene := load("res://vehicles/player_car.tscn") as PackedScene
	_player = scene.instantiate() as CharacterBody3D
	_player.position = Vector3(-30.0, 0.2, 0.0)
	_player.add_to_group("player")
	add_child(_player)

	_camera = Camera3D.new()
	_camera.set_script(load("res://scripts/follow_camera.gd"))
	_camera.position = _player.position + Vector3(0.0, 5.2, 10.5)
	_camera.far = 420.0
	add_child(_camera)
	_camera.set_target(_player)

func _spawn_traffic() -> void:
	var colors := [Color(0.85, 0.88, 0.92), Color(0.26, 0.44, 0.76), Color(0.82, 0.30, 0.28), Color(0.24, 0.68, 0.46)]
	for i in range(4):
		var npc := CharacterBody3D.new()
		npc.set_script(load("res://scripts/ai_traffic_car.gd"))
		npc.loop_index = i % CityData.TRAFFIC_LOOPS.size()
		npc.waypoint_index = i % 4
		npc.drive_speed = 8.5 + float(i) * 1.1
		npc.car_color = colors[i % colors.size()]
		add_child(npc)

func _spawn_delivery_zone() -> void:
	_zone = Area3D.new()
	_zone.set_script(load("res://city/delivery_zone.gd"))
	_zone.visible = false
	_zone.player_entered_zone.connect(_on_zone_entered)
	add_child(_zone)

func _spawn_hud() -> void:
	_hud = CanvasLayer.new()
	_hud.set_script(load("res://ui/hud.gd"))
	add_child(_hud)
	_hud.set_player(_player)
	_hud.switch_camera_pressed.connect(func(): _camera.cycle_mode())
	_hud.pause_pressed.connect(_toggle_pause)
	_hud.resume_pressed.connect(_toggle_pause)
	_hud.recharge_pressed.connect(func(): _player.recharge_battery())
	_hud.main_menu_pressed.connect(func():
		get_tree().paused = false
		DeliveryManager.clear_orders()
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)

func _connect_delivery_events() -> void:
	DeliveryManager.order_accepted.connect(_on_order_accepted)
	DeliveryManager.order_picked_up.connect(_on_order_picked_up)
	DeliveryManager.order_completed.connect(func(_o, _p, _b, _r):
		_zone.visible = false
		_offer_cooldown = 2.5
	)
	DeliveryManager.order_failed.connect(func(_o):
		_zone.visible = false
		_offer_cooldown = 2.0
	)

func _on_order_accepted(order: DeliveryOrder) -> void:
	_zone.global_position = order.pickup_pos
	_zone.set_zone_color(Color(0.98, 0.62, 0.16))
	_zone.visible = true

func _on_order_picked_up(order: DeliveryOrder) -> void:
	_zone.global_position = order.dropoff_pos
	_zone.set_zone_color(Color(0.20, 0.90, 0.45))
	_zone.visible = true

func _on_zone_entered() -> void:
	var order := DeliveryManager.active_order
	if order == null:
		return
	if not order.is_picked_up:
		DeliveryManager.mark_picked_up()
	else:
		DeliveryManager.complete_active_order()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("switch_camera"):
		_camera.cycle_mode()
	if Input.is_action_just_pressed("pause"):
		_toggle_pause()

	DeliveryManager.tick(delta)
	if DeliveryManager.active_order == null and DeliveryManager.pending_order == null:
		_offer_cooldown -= delta
		if _offer_cooldown <= 0.0:
			DeliveryManager.generate_offer()
			_offer_cooldown = 8.0

func _toggle_pause() -> void:
	var new_paused := not get_tree().paused
	get_tree().paused = new_paused
	_hud.set_paused(new_paused)
