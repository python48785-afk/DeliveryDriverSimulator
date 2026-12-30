class_name VehicleCatalog
extends RefCounted
## Static catalog of playable delivery vehicles and their base attributes.

const VEHICLES: Array[Dictionary] = [
	{
		"id": "city_hatch",
		"name": "City Hatch",
		"price": 0,
		"max_speed": 26.0,
		"acceleration": 14.0,
		"handling": 2.4,
		"battery_capacity": 100.0,
		"delivery_capacity": 1,
		"color": Color(0.95, 0.62, 0.12),
		"body_size": Vector3(1.85, 0.65, 3.8),
		"cabin_size": Vector3(1.62, 0.58, 2.0),
		"cabin_offset": Vector3(0.0, 0.58, -0.15),
		"unlock_level": 1,
	},
	{
		"id": "compact_van",
		"name": "Compact Van",
		"price": 800,
		"max_speed": 29.0,
		"acceleration": 15.5,
		"handling": 2.2,
		"battery_capacity": 130.0,
		"delivery_capacity": 2,
		"color": Color(0.22, 0.62, 0.92),
		"body_size": Vector3(1.98, 0.92, 4.35),
		"cabin_size": Vector3(1.86, 0.62, 2.8),
		"cabin_offset": Vector3(0.0, 0.68, -0.35),
		"unlock_level": 2,
	},
	{
		"id": "cargo_ev",
		"name": "Cargo EV",
		"price": 1800,
		"max_speed": 33.0,
		"acceleration": 18.0,
		"handling": 2.5,
		"battery_capacity": 170.0,
		"delivery_capacity": 3,
		"color": Color(0.18, 0.78, 0.48),
		"body_size": Vector3(2.05, 1.05, 4.6),
		"cabin_size": Vector3(1.9, 0.58, 1.9),
		"cabin_offset": Vector3(0.0, 0.75, 0.75),
		"unlock_level": 4,
	},
	{
		"id": "turbo_courier",
		"name": "Turbo Courier",
		"price": 3200,
		"max_speed": 40.0,
		"acceleration": 23.0,
		"handling": 2.9,
		"battery_capacity": 155.0,
		"delivery_capacity": 2,
		"color": Color(0.92, 0.25, 0.30),
		"body_size": Vector3(1.92, 0.58, 4.15),
		"cabin_size": Vector3(1.56, 0.48, 1.75),
		"cabin_offset": Vector3(0.0, 0.50, -0.10),
		"unlock_level": 6,
	}
]

const PAINT_PALETTE: Array[Dictionary] = [
	{"name": "Amber", "color": Color(0.95, 0.62, 0.12)},
	{"name": "Sky Blue", "color": Color(0.22, 0.62, 0.92)},
	{"name": "Emerald", "color": Color(0.18, 0.78, 0.48)},
	{"name": "Crimson", "color": Color(0.92, 0.25, 0.30)},
	{"name": "Pearl", "color": Color(0.94, 0.96, 0.98)},
	{"name": "Obsidian", "color": Color(0.14, 0.17, 0.22)},
]

static func get_vehicle(id: String) -> Dictionary:
	for v in VEHICLES:
		if v["id"] == id:
			return v
	return VEHICLES[0]
