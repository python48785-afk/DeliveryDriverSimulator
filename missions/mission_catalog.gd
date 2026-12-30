class_name MissionCatalog
extends RefCounted
## Static mission definitions with progressive difficulty and rewards.

const MISSIONS: Array[Dictionary] = [
	{
		"id": "m_food_1",
		"title": "Hot Pizza Run",
		"type": "Food Delivery",
		"description": "Complete 2 food deliveries around the city.",
		"target_count": 2,
		"reward_coins": 120,
		"reward_xp": 60,
		"difficulty": 1,
	},
	{
		"id": "m_grocery_1",
		"title": "Fresh Market Haul",
		"type": "Grocery Delivery",
		"description": "Deliver 3 grocery orders from supermarkets.",
		"target_count": 3,
		"reward_coins": 200,
		"reward_xp": 95,
		"difficulty": 1,
	},
	{
		"id": "m_package_1",
		"title": "Express Parcels",
		"type": "Package Delivery",
		"description": "Complete 4 package deliveries anywhere in town.",
		"target_count": 4,
		"reward_coins": 300,
		"reward_xp": 140,
		"difficulty": 2,
	},
	{
		"id": "m_timed_1",
		"title": "Beat the Clock",
		"type": "Timed Delivery",
		"description": "Finish 3 deliveries with time to spare.",
		"target_count": 3,
		"reward_coins": 360,
		"reward_xp": 175,
		"difficulty": 2,
	},
	{
		"id": "m_multi_1",
		"title": "City Streak",
		"type": "Multiple Deliveries",
		"description": "Complete 6 total deliveries across the city.",
		"target_count": 6,
		"reward_coins": 550,
		"reward_xp": 260,
		"difficulty": 3,
	},
	{
		"id": "m_priority_1",
		"title": "VIP Priority Rush",
		"type": "Priority Delivery",
		"description": "Complete 2 high-value priority deliveries.",
		"target_count": 2,
		"reward_coins": 650,
		"reward_xp": 320,
		"difficulty": 4,
	}
]
