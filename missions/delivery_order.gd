class_name DeliveryOrder
extends RefCounted
## Represents a single delivery job from pickup to drop-off.

var order_id: String = ""
var package_type: String = "Food"
var pickup_name: String = ""
var pickup_pos: Vector3 = Vector3.ZERO
var dropoff_name: String = ""
var dropoff_pos: Vector3 = Vector3.ZERO
var distance: float = 0.0
var reward: int = 50
var xp_reward: int = 25
var estimated_time: float = 60.0
var remaining_time: float = 60.0
var is_picked_up: bool = false
var is_priority: bool = false
var tier: String = "Short"

func get_objective_text() -> String:
	if is_picked_up:
		return "Deliver %s to %s" % [package_type, dropoff_name]
	return "Pick up %s at %s" % [package_type, pickup_name]

func get_target_position() -> Vector3:
	return dropoff_pos if is_picked_up else pickup_pos
