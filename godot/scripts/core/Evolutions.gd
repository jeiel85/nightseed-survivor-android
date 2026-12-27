class_name Evolutions
extends RefCounted

const RULES: Dictionary = {
	"Moon Dagger": {
		"evolved_name": "Crescent Storm",
		"name_key": "evo_crescent_storm_name",
		"desc_key": "evo_crescent_storm_desc",
		"required_passive": "battle_focus",
		"passive_level": 3,
		"weapon_level": 5,
		"desc": "3-dagger fan + bonus damage",
		"color": Color(0.5, 0.85, 1.0),
	},
	"Spirit Orb": {
		"evolved_name": "Eternal Halo",
		"name_key": "evo_eternal_halo_name",
		"desc_key": "evo_eternal_halo_desc",
		"required_passive": "magnet_charm",
		"passive_level": 3,
		"weapon_level": 5,
		"desc": "Twin halo of orbs, bigger orbit",
		"color": Color(0.4, 0.95, 0.95),
	},
	"Fire Wisp": {
		"evolved_name": "Solar Ruin",
		"name_key": "evo_solar_ruin_name",
		"desc_key": "evo_solar_ruin_desc",
		"required_passive": "power_core",
		"passive_level": 3,
		"weapon_level": 5,
		"desc": "Bigger blasts that leave the ground burning",
		"color": Color(1.0, 0.55, 0.2),
	},
	"Thorn Ring": {
		"evolved_name": "Bramble Crown",
		"name_key": "evo_bramble_crown_name",
		"desc_key": "evo_bramble_crown_desc",
		"required_passive": "iron_heart",
		"passive_level": 3,
		"weapon_level": 5,
		"desc": "Two rings of thorns that pierce three enemies",
		"color": Color(1.0, 0.4, 0.5),
	},
	"Star Needle": {
		"evolved_name": "Meteor Shower",
		"name_key": "evo_meteor_shower_name",
		"desc_key": "evo_meteor_shower_desc",
		"required_passive": "swift_boots",
		"passive_level": 3,
		"weapon_level": 5,
		"desc": "A wide volley that pierces four enemies",
		"color": Color(1.0, 0.85, 0.35),
	},
}

# Localized name / description of the evolved form. `evolved_name` and `desc`
# stay as the English fallback for a rule that has no keys yet.
static func display_name(weapon_name: String) -> String:
	var rule: Dictionary = RULES.get(weapon_name, {})
	return Localization.tr_key(String(rule.get("name_key", "")), String(rule.get("evolved_name", weapon_name)))

static func display_desc(weapon_name: String) -> String:
	var rule: Dictionary = RULES.get(weapon_name, {})
	return Localization.tr_key(String(rule.get("desc_key", "")), String(rule.get("desc", "")))

static func can_evolve(weapon_name: String, weapon_level: int, passive_level_fn: Callable) -> bool:
	if not RULES.has(weapon_name):
		return false
	var rule: Dictionary = RULES[weapon_name]
	if weapon_level < int(rule["weapon_level"]):
		return false
	var pl: int = int(passive_level_fn.call(String(rule["required_passive"])))
	return pl >= int(rule["passive_level"])
