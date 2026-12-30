extends Node
## Generates and tracks delivery orders through pickup -> dropoff -> reward.

signal order_offered(order: DeliveryOrder)
signal order_accepted(order: DeliveryOrder)
signal order_picked_up(order: DeliveryOrder)
signal order_completed(order: DeliveryOrder, total_payout: int, bonus: int, rating: float)
signal order_failed(order: DeliveryOrder)
signal order_updated(order: DeliveryOrder)

var active_order: DeliveryOrder = null
var pending_order: DeliveryOrder = null
var _next_order_num: int = 1001
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()

func generate_offer() -> DeliveryOrder:
	var pickup: Dictionary = CityData.PICKUP_SPOTS[_rng.randi_range(0, CityData.PICKUP_SPOTS.size() - 1)]
	var dropoff: Dictionary = CityData.DROPOFF_SPOTS[_rng.randi_range(0, CityData.DROPOFF_SPOTS.size() - 1)]
	var dist: float = pickup["pos"].distance_to(dropoff["pos"])

	var order := DeliveryOrder.new()
	order.order_id = "ORD-%d" % _next_order_num
	_next_order_num += 1
	order.pickup_name = pickup["name"]
	order.pickup_pos = pickup["pos"]
	order.dropoff_name = dropoff["name"]
	order.dropoff_pos = dropoff["pos"]
	order.package_type = pickup["type"]
	order.distance = dist

	if dist < 95.0:
		order.tier = "Short"
		order.reward = 50
		order.xp_reward = 25
	elif dist < 155.0:
		order.tier = "Medium"
		order.reward = 100
		order.xp_reward = 45
	else:
		order.tier = "Long"
		order.reward = 200
		order.xp_reward = 80

	order.is_priority = _rng.randf() < 0.22
	if order.is_priority:
		order.reward = int(round(order.reward * 1.4))
		order.xp_reward = int(round(order.xp_reward * 1.3))
		order.package_type = "Priority " + order.package_type

	order.estimated_time = maxf(45.0, dist * 0.72 + 25.0)
	if order.is_priority:
		order.estimated_time *= 0.85
	order.remaining_time = order.estimated_time

	pending_order = order
	order_offered.emit(order)
	return order

func accept_pending_order() -> void:
	if pending_order == null:
		return
	active_order = pending_order
	pending_order = null
	order_accepted.emit(active_order)
	order_updated.emit(active_order)

func reject_pending_order() -> void:
	pending_order = null

func mark_picked_up() -> void:
	if active_order == null or active_order.is_picked_up:
		return
	active_order.is_picked_up = true
	order_picked_up.emit(active_order)
	order_updated.emit(active_order)

func complete_active_order() -> void:
	if active_order == null or not active_order.is_picked_up:
		return
	var done_order := active_order
	active_order = null

	var on_time := done_order.remaining_time > 0.0
	var bonus := 0
	var rating := 4.2
	if on_time:
		var time_ratio := clampf(done_order.remaining_time / maxf(1.0, done_order.estimated_time), 0.0, 1.0)
		bonus = int(round(done_order.reward * (0.2 + 0.3 * time_ratio)))
		rating = clampf(4.4 + 0.6 * time_ratio, 4.0, 5.0)

	var total_payout := done_order.reward + bonus
	GameState.add_money(total_payout)
	GameState.add_xp(done_order.xp_reward)
	GameState.record_delivery(
		"Priority" if done_order.is_priority else done_order.package_type,
		on_time,
		done_order.is_priority,
		rating
	)
	order_completed.emit(done_order, total_payout, bonus, rating)

func tick(delta: float) -> void:
	if active_order == null:
		return
	active_order.remaining_time -= delta
	if active_order.remaining_time <= -15.0:
		var failed := active_order
		active_order = null
		order_failed.emit(failed)
	else:
		order_updated.emit(active_order)

func clear_orders() -> void:
	active_order = null
	pending_order = null
