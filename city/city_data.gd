class_name CityData
extends RefCounted
## Single source of truth for city layout, pickup/dropoff POIs, and traffic routes.

const GRID_HALF_EXTENT: float = 135.0
const ROAD_SPACING: float = 60.0
const ROAD_WIDTH: float = 12.0
const ROAD_COORDS: Array[float] = [-90.0, -30.0, 30.0, 90.0]

const PICKUP_SPOTS: Array[Dictionary] = [
	{"name": "Mario's Pizza", "type": "Food", "pos": Vector3(-38.0, 0.0, -52.0)},
	{"name": "Burger Hub", "type": "Food", "pos": Vector3(38.0, 0.0, -52.0)},
	{"name": "FreshMart Super", "type": "Grocery", "pos": Vector3(-52.0, 0.0, 38.0)},
	{"name": "City Mall Plaza", "type": "Package", "pos": Vector3(52.0, 0.0, 38.0)},
	{"name": "Green Valley Cafe", "type": "Food", "pos": Vector3(-82.0, 0.0, -18.0)},
	{"name": "MegaBuy Market", "type": "Grocery", "pos": Vector3(82.0, 0.0, -18.0)},
]

const DROPOFF_SPOTS: Array[Dictionary] = [
	{"name": "Oakwood Apt #12", "pos": Vector3(-82.0, 0.0, -78.0)},
	{"name": "Sunset Villa #4", "pos": Vector3(82.0, 0.0, -78.0)},
	{"name": "Pine Street Home", "pos": Vector3(-22.0, 0.0, 12.0)},
	{"name": "Maple Residence", "pos": Vector3(22.0, 0.0, 12.0)},
	{"name": "Harbor View Loft", "pos": Vector3(-82.0, 0.0, 78.0)},
	{"name": "Eastside Tower", "pos": Vector3(82.0, 0.0, 78.0)},
	{"name": "Central Flats", "pos": Vector3(0.0, 0.0, -22.0)},
	{"name": "Parkway Homes", "pos": Vector3(0.0, 0.0, 82.0)},
]

const TRAFFIC_LOOPS: Array[Array] = [
	[
		Vector3(-90.0, 0.0, -90.0),
		Vector3(90.0, 0.0, -90.0),
		Vector3(90.0, 0.0, 90.0),
		Vector3(-90.0, 0.0, 90.0),
	],
	[
		Vector3(-30.0, 0.0, -30.0),
		Vector3(30.0, 0.0, -30.0),
		Vector3(30.0, 0.0, 30.0),
		Vector3(-30.0, 0.0, 30.0),
	],
]
