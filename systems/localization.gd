extends Node
## Lightweight localization manager.
## Defaults to English ("en") with Arabic ("ar") planned and ready for expansion.

signal language_changed(locale: String)

var current_locale: String = "en"

const STRINGS: Dictionary = {
	"en": {
		"app_title": "Delivery Driver Simulator",
		"play": "PLAY",
		"garage": "GARAGE",
		"upgrades": "UPGRADES",
		"missions": "MISSIONS",
		"settings": "SETTINGS",
		"profile": "PROFILE",
		"back": "BACK",
		"coins": "COINS",
		"level": "LVL",
		"accept": "ACCEPT",
		"reject": "REJECT",
		"new_order": "NEW DELIVERY ORDER",
		"pickup": "PICKUP",
		"dropoff": "DROP-OFF",
		"paused": "PAUSED",
		"resume": "RESUME",
		"main_menu": "MAIN MENU",
		"recharge": "RECHARGE BATTERY",
		"empty_battery": "BATTERY EMPTY",
	},
	"ar": {
		"app_title": "محاكي سائق التوصيل",
		"play": "لعب",
		"garage": "المرآب",
		"upgrades": "الترقيات",
		"missions": "المهام",
		"settings": "الإعدادات",
		"profile": "الملف الشخصي",
		"back": "رجوع",
		"coins": "عملات",
		"level": "مستوى",
		"accept": "قبول",
		"reject": "رفض",
		"new_order": "طلب توصيل جديد",
		"pickup": "الاستلام",
		"dropoff": "التسليم",
		"paused": "إيقاف مؤقت",
		"resume": "متابعة",
		"main_menu": "القائمة الرئيسية",
		"recharge": "شحن البطارية",
		"empty_battery": "البطارية فارغة",
	}
}

func tr_key(key: String) -> String:
	var table: Dictionary = STRINGS.get(current_locale, STRINGS["en"])
	return str(table.get(key, STRINGS["en"].get(key, key)))

func set_locale(locale: String) -> void:
	if locale in STRINGS:
		current_locale = locale
		language_changed.emit(locale)
