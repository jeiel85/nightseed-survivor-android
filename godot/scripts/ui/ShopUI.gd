extends MenuPage

const UPGRADES := [
	["swift_boots", "shop_swift"], ["magnet_charm", "shop_magnet"], ["iron_heart", "shop_heart"],
	["battle_focus", "shop_focus"], ["power_core", "shop_power"],
]

func _title_key() -> String:
	return "shop_title"

func _shows_gold() -> bool:
	return true

func _apply_text() -> void:
	super()
	_clear_body()
	for entry in UPGRADES:
		if body.get_child_count() > 0:
			body.add_child(UIKit.line())
		body.add_child(_row(entry[0], "res://assets/sprites/%s.png" % entry[1]))

func _row(key: String, icon: String) -> Control:
	var row := HBoxContainer.new()
	row.name = key
	row.custom_minimum_size = Vector2(0, 176)
	row.add_theme_constant_override("separation", 22)
	row.add_child(UIKit.picture(icon, Vector2(116, 116)))
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override("separation", 4)
	row.add_child(text)
	text.add_child(UIKit.label(Localization.tr_key("passive_%s_name" % key), 34, UIKit.INK, true))
	text.add_child(UIKit.paragraph(Localization.tr_key("shop_%s_desc" % key), 23, UIKit.INK_QUIET))
	var level := int(GameData.permanent_upgrades.get(key, 0))
	text.add_child(UIKit.label(Localization.tr_key("label_lv_fmt") % level, 23, UIKit.EMBER_TEXT if level > 0 else UIKit.INK_FAINT))
	var cost: int = GameData.get_upgrade_cost(key)
	var buy := Button.new()
	buy.name = "Buy"
	buy.custom_minimum_size = Vector2(164, 76)
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy.add_theme_font_size_override("font_size", 26)
	buy.text = Localization.tr_key("price_gold_fmt") % cost if cost > 0 else Localization.tr_key("btn_max")
	buy.disabled = cost <= 0 or GameData.gold < cost
	ButtonStyles.surface(buy)
	buy.pressed.connect(func() -> void:
		if GameData.try_upgrade(key):
			_apply_text())
	row.add_child(buy)
	return row
