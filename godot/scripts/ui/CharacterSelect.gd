extends MenuPage

## The heroes by the campfire. Tapping one in the row below brings them to the
## fire; an unlocked one is chosen at once, a locked one shows its price.

const ART := "res://assets/sprites/title/hero_%s.png"
const DARK := Color(0.16, 0.15, 0.18)

var _shown := ""
var _camp: TitleCamp
var _name: Label
var _desc: Label
var _stats: HBoxContainer
var _traits: VBoxContainer
var _row: HBoxContainer
var _unlock: Button
var _chosen: Label

func _title_key() -> String:
	return "choose_character"

func _shows_gold() -> bool:
	return true

func _scrolls() -> bool:
	return false

func _build() -> void:
	_shown = GameData.selected_character
	_camp = TitleCamp.new()
	_camp.watched = false
	_camp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_camp.custom_minimum_size = Vector2(0, 300)
	_camp.resized.connect(func() -> void:
		var unit := clampf(_camp.size.y / 440.0, 0.7, 1.35)
		_camp.place(Vector2(_camp.size.x * 0.5 + 78.0 * unit, _camp.size.y - 96.0 * unit), unit))
	body.add_child(_camp)
	_name = UIKit.label("", 46, UIKit.INK, true)
	body.add_child(_name)
	_desc = UIKit.paragraph("", 24, UIKit.INK_QUIET)
	body.add_child(_desc)
	_gap(18)
	_stats = HBoxContainer.new()
	_stats.add_theme_constant_override("separation", 12)
	body.add_child(_stats)
	_gap(16)
	_traits = VBoxContainer.new()
	_traits.add_theme_constant_override("separation", 14)
	body.add_child(_traits)
	_gap(20)
	var foot := Control.new()
	foot.custom_minimum_size = Vector2(0, 88)
	body.add_child(foot)
	_unlock = Button.new()
	_unlock.set_anchors_preset(Control.PRESET_FULL_RECT)
	_unlock.add_theme_font_override("font", UIKit.TITLE_FONT)
	_unlock.add_theme_font_size_override("font_size", 34)
	ButtonStyles.solid(_unlock)
	_unlock.pressed.connect(_on_unlock_pressed)
	foot.add_child(_unlock)
	_chosen = UIKit.label("", 27, UIKit.EMBER_TEXT)
	_chosen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_chosen.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chosen.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	foot.add_child(_chosen)
	_gap(12)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 8)
	body.add_child(_row)
	for key in Characters.ORDER:
		_row.add_child(_thumb(key))
	_gap(10)

func _thumb(key: String) -> Button:
	var b := Button.new()
	b.name = key
	b.custom_minimum_size = Vector2(0, 132)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_contents = true
	ButtonStyles.plain(b)
	b.add_theme_stylebox_override("normal", UIKit.flat(UIKit.SURFACE))
	b.add_theme_stylebox_override("hover", UIKit.flat(UIKit.SURFACE))
	b.pressed.connect(_show.bind(key))
	var face := UIKit.picture(ART % key, Vector2.ZERO)
	face.name = "Face"
	face.set_anchors_preset(Control.PRESET_FULL_RECT)
	face.offset_top = 8
	face.offset_bottom = -8
	b.add_child(face)
	b.draw.connect(func() -> void:
		if _shown == key:
			b.draw_rect(Rect2(0, b.size.y - 5, b.size.x, 5), UIKit.EMBER))
	return b

func _show(key: String) -> void:
	_shown = key
	if GameData.is_character_unlocked(key):
		GameData.select_character(key)
	_apply_text()

func _apply_text() -> void:
	super()
	var data: Dictionary = Characters.DATA[_shown]
	var open: bool = GameData.is_character_unlocked(_shown)
	var ground = Stages.get_stage(GameData.selected_stage).get("bg", {})
	_camp.hero_tint = Color.WHITE if open else DARK
	_camp.dress(_shown, String(ground.get("ground", "forest")))
	_name.text = Characters.display_name(_shown)
	_desc.text = Characters.display_desc(_shown)
	for box in [_stats, _traits]:
		for child in box.get_children():
			box.remove_child(child)
			child.queue_free()
	for stat in [["stat_hp", str(int(data["max_hp"]))], ["stat_speed", str(int(data["move_speed"]))],
			["stat_cooldown", "×%.2f" % float(data["cooldown_mult"])], ["stat_magnet", str(int(data["xp_radius"]))]]:
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_constant_override("separation", 0)
		cell.add_child(UIKit.label(Localization.tr_key(stat[0]), 21, UIKit.INK_QUIET))
		cell.add_child(UIKit.label(stat[1], 32, UIKit.INK, true))
		_stats.add_child(cell)
	var weapon := String(data["starting_weapon"])
	_traits.add_child(UIKit.line())
	_traits.add_child(_trait(Localization.tr_key("hero_weapon"), LevelUpUI.weapon_display_name(weapon), "", String(LevelUpUI.WEAPON_DATA[weapon]["icon"])))
	_traits.add_child(_trait(Localization.tr_key("hero_trait"), Characters.display_passive_name(_shown), Characters.display_passive_desc(_shown), ""))
	var cost := int(data["unlock_cost"])
	_unlock.visible = not open
	_unlock.text = Localization.tr_key("btn_unlock_fmt") % cost
	_unlock.disabled = GameData.gold < cost
	_chosen.visible = open
	_chosen.text = Localization.tr_key("btn_selected")
	for b in _row.get_children():
		(b.get_node("Face") as Control).modulate = Color.WHITE if GameData.is_character_unlocked(b.name) else DARK
		b.queue_redraw()

func _trait(caption: String, value: String, text: String, icon: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var cap := UIKit.label(caption, 21, UIKit.INK_QUIET)
	cap.custom_minimum_size = Vector2(110, 38)
	cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cap.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(cap)
	if icon != "":
		row.add_child(UIKit.picture(icon, Vector2(44, 44)))
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	col.add_theme_constant_override("separation", 2)
	col.add_child(UIKit.label(value, 28, UIKit.INK, true))
	if text != "":
		col.add_child(UIKit.paragraph(text, 21, UIKit.INK_QUIET))
	row.add_child(col)
	return row

func _on_unlock_pressed() -> void:
	if GameData.try_unlock_character(_shown, int(Characters.DATA[_shown]["unlock_cost"])):
		_show(_shown)
