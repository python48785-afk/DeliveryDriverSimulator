extends Node
## Global player state, economy, upgrades, garage, missions, and settings.
## Persists automatically through SaveManager.

signal state_changed
signal money_changed(new_amount: int)
signal level_up(new_level: int)

const MAX_UPGRADE_LEVEL: int = 5
const DEFAULT_UPGRADES: Dictionary = {
	"motor": 0,
	"battery": 0,
	"braking": 0,
	"steering": 0,
	"tires": 0,
	"storage": 0,
}

var player_name: String = "Driver"
var money: int = 500
var xp: int = 0
var level: int = 1
var deliveries_completed: int = 0
var total_earnings: int = 0
var rating_sum: float = 5.0
var rating_count: int = 1

var owned_vehicles: Array[String] = ["city_hatch"]
var selected_vehicle_id: String = "city_hatch"
var vehicle_upgrades: Dictionary = {}
var vehicle_paints: Dictionary = {}

var completed_missions: Array[String] = []
var mission_progress: Dictionary = {}

var settings: Dictionary = {
	"music_enabled": true,
	"sfx_enabled": true,
	"quality": "medium",
	"locale": "en",
	"steering_mode": "buttons",
}

func _ready() -> void:
	load_progress()

func get_xp_for_next_level() -> int:
	return 100 + (level - 1) * 75

func get_average_rating() -> float:
	if rating_count <= 0:
		return 5.0
	return clampf(rating_sum / float(rating_count), 1.0, 5.0)

func add_money(amount: int) -> void:
	money = maxi(0, money + amount)
	if amount > 0:
		total_earnings += amount
	money_changed.emit(money)
	state_changed.emit()
	save_progress()

func spend_money(amount: int) -> bool:
	if money < amount:
		return false
	money -= amount
	money_changed.emit(money)
	state_changed.emit()
	save_progress()
	return true

func add_xp(amount: int) -> void:
	xp += amount
	while xp >= get_xp_for_next_level():
		xp -= get_xp_for_next_level()
		level += 1
		level_up.emit(level)
	state_changed.emit()
	save_progress()

func record_delivery(package_type: String, on_time: bool, is_priority: bool, star_rating: float) -> void:
	deliveries_completed += 1
	rating_sum += star_rating
	rating_count += 1

	var p_key := package_type.to_lower()
	_inc_mission("m_multi_1")
	if p_key == "food":
		_inc_mission("m_food_1")
	elif p_key == "grocery":
		_inc_mission("m_grocery_1")
	elif p_key == "package":
		_inc_mission("m_package_1")
	if on_time:
		_inc_mission("m_timed_1")
	if is_priority:
		_inc_mission("m_priority_1")

	state_changed.emit()
	save_progress()

func _inc_mission(mission_id: String) -> void:
	if mission_id in completed_missions:
		return
	var current: int = int(mission_progress.get(mission_id, 0)) + 1
	mission_progress[mission_id] = current
	for m in MissionCatalog.MISSIONS:
		if m["id"] == mission_id and current >= int(m["target_count"]):
			completed_missions.append(mission_id)
			money += int(m["reward_coins"])
			total_earnings += int(m["reward_coins"])
			add_xp(int(m["reward_xp"]))
			money_changed.emit(money)
			break

func get_selected_vehicle_data() -> Dictionary:
	return VehicleCatalog.get_vehicle(selected_vehicle_id)

func get_upgrade_dict(vehicle_id: String) -> Dictionary:
	if not vehicle_upgrades.has(vehicle_id):
		vehicle_upgrades[vehicle_id] = DEFAULT_UPGRADES.duplicate()
	return vehicle_upgrades[vehicle_id]

func get_upgrade_level(vehicle_id: String, stat_key: String) -> int:
	return int(get_upgrade_dict(vehicle_id).get(stat_key, 0))

func get_upgrade_cost(stat_key: String, current_lvl: int) -> int:
	var base := 100
	if stat_key == "storage":
		base = 150
	elif stat_key == "motor":
		base = 120
	return base * (current_lvl + 1)

func buy_upgrade(vehicle_id: String, stat_key: String) -> bool:
	var current_lvl := get_upgrade_level(vehicle_id, stat_key)
	if current_lvl >= MAX_UPGRADE_LEVEL:
		return false
	var cost := get_upgrade_cost(stat_key, current_lvl)
	if not spend_money(cost):
		return false
	var u := get_upgrade_dict(vehicle_id)
	u[stat_key] = current_lvl + 1
	vehicle_upgrades[vehicle_id] = u
	state_changed.emit()
	save_progress()
	return true

func get_vehicle_paint(vehicle_id: String) -> Color:
	if vehicle_paints.has(vehicle_id):
		var c: Variant = vehicle_paints[vehicle_id]
		if typeof(c) == TYPE_ARRAY and c.size() == 3:
			return Color(float(c[0]), float(c[1]), float(c[2]))
	return VehicleCatalog.get_vehicle(vehicle_id)["color"]

func set_vehicle_paint(vehicle_id: String, color: Color) -> void:
	vehicle_paints[vehicle_id] = [color.r, color.g, color.b]
	state_changed.emit()
	save_progress()

func get_computed_vehicle_stats(vehicle_id: String) -> Dictionary:
	var base := VehicleCatalog.get_vehicle(vehicle_id)
	var u := get_upgrade_dict(vehicle_id)
	return {
		"max_speed": float(base["max_speed"]) + float(u.get("motor", 0)) * 2.2,
		"acceleration": float(base["acceleration"]) + float(u.get("motor", 0)) * 1.4,
		"handling": float(base["handling"]) + float(u.get("steering", 0)) * 0.22 + float(u.get("tires", 0)) * 0.14,
		"braking": 18.0 + float(u.get("braking", 0)) * 2.5 + float(u.get("tires", 0)) * 1.0,
		"battery_capacity": float(base["battery_capacity"]) + float(u.get("battery", 0)) * 20.0,
		"delivery_capacity": int(base["delivery_capacity"]) + int(u.get("storage", 0)),
		"color": get_vehicle_paint(vehicle_id),
		"body_size": base["body_size"],
		"cabin_size": base["cabin_size"],
		"cabin_offset": base["cabin_offset"],
	}

func buy_vehicle(vehicle_id: String) -> bool:
	if vehicle_id in owned_vehicles:
		return false
	var data := VehicleCatalog.get_vehicle(vehicle_id)
	if level < int(data.get("unlock_level", 1)):
		return false
	if not spend_money(int(data["price"])):
		return false
	owned_vehicles.append(vehicle_id)
	selected_vehicle_id = vehicle_id
	state_changed.emit()
	save_progress()
	return true

func select_vehicle(vehicle_id: String) -> bool:
	if vehicle_id in owned_vehicles:
		selected_vehicle_id = vehicle_id
		state_changed.emit()
		save_progress()
		return true
	return false

func save_progress() -> void:
	var payload := {
		"player_name": player_name,
		"money": money,
		"xp": xp,
		"level": level,
		"deliveries_completed": deliveries_completed,
		"total_earnings": total_earnings,
		"rating_sum": rating_sum,
		"rating_count": rating_count,
		"owned_vehicles": owned_vehicles,
		"selected_vehicle_id": selected_vehicle_id,
		"vehicle_upgrades": vehicle_upgrades,
		"vehicle_paints": vehicle_paints,
		"completed_missions": completed_missions,
		"mission_progress": mission_progress,
		"settings": settings,
	}
	SaveManager.save_data(payload)

func load_progress() -> void:
	var data := SaveManager.load_data()
	if data.is_empty():
		return
	player_name = str(data.get("player_name", player_name))
	money = int(data.get("money", money))
	xp = int(data.get("xp", xp))
	level = int(data.get("level", level))
	deliveries_completed = int(data.get("deliveries_completed", deliveries_completed))
	total_earnings = int(data.get("total_earnings", total_earnings))
	rating_sum = float(data.get("rating_sum", rating_sum))
	rating_count = int(data.get("rating_count", rating_count))

	var loaded_owned: Variant = data.get("owned_vehicles", owned_vehicles)
	if typeof(loaded_owned) == TYPE_ARRAY:
		owned_vehicles.clear()
		for v in loaded_owned:
			owned_vehicles.append(str(v))
	if owned_vehicles.is_empty():
		owned_vehicles.append("city_hatch")

	selected_vehicle_id = str(data.get("selected_vehicle_id", selected_vehicle_id))
	if not (selected_vehicle_id in owned_vehicles):
		selected_vehicle_id = owned_vehicles[0]

	if typeof(data.get("vehicle_upgrades")) == TYPE_DICTIONARY:
		vehicle_upgrades = data["vehicle_upgrades"]
	if typeof(data.get("vehicle_paints")) == TYPE_DICTIONARY:
		vehicle_paints = data["vehicle_paints"]

	var loaded_missions: Variant = data.get("completed_missions", [])
	if typeof(loaded_missions) == TYPE_ARRAY:
		completed_missions.clear()
		for m in loaded_missions:
			completed_missions.append(str(m))
	if typeof(data.get("mission_progress")) == TYPE_DICTIONARY:
		mission_progress = data["mission_progress"]
	if typeof(data.get("settings")) == TYPE_DICTIONARY:
		for k in data["settings"]:
			settings[k] = data["settings"][k]
	Localization.set_locale(str(settings.get("locale", "en")))

func reset_progress() -> void:
	SaveManager.delete_save()
	player_name = "Driver"
	money = 500
	xp = 0
	level = 1
	deliveries_completed = 0
	total_earnings = 0
	rating_sum = 5.0
	rating_count = 1
	owned_vehicles = ["city_hatch"]
	selected_vehicle_id = "city_hatch"
	vehicle_upgrades = {}
	vehicle_paints = {}
	completed_missions = []
	mission_progress = {}
	state_changed.emit()
