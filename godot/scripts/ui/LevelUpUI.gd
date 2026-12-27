extends CanvasLayer
class_name LevelUpUI

signal upgrade_chosen(upgrade_id: String)

const WEAPON_DATA: Dictionary = {
	"Moon Dagger":  {"name_key": "weapon_moon_dagger", "desc_key": "weapon_desc_moon_dagger", "color": Color(0.5, 0.8, 1.0),  "icon": "res://assets/sprites/icon_moon_dagger.png",  "roles": ["tag_seek", "tag_power"]},
	"Spirit Orb":   {"name_key": "weapon_spirit_orb",  "desc_key": "weapon_desc_spirit_orb",  "color": Color(0.3, 0.9, 1.0),  "icon": "res://assets/sprites/icon_spirit_orb.png",   "roles": ["tag_melee", "tag_defense"]},
	"Fire Wisp":    {"name_key": "weapon_fire_wisp",   "desc_key": "weapon_desc_fire_wisp",   "color": Color(1.0, 0.5, 0.15), "icon": "res://assets/sprites/icon_fire_wisp.png",    "roles": ["tag_aoe", "tag_power"]},
	"Thorn Ring":   {"name_key": "weapon_thorn_ring",  "desc_key": "weapon_desc_thorn_ring",  "color": Color(0.3, 0.9, 0.3),  "icon": "res://assets/sprites/icon_thorn_ring.png",   "roles": ["tag_melee", "tag_aoe"]},
	"Star Needle":  {"name_key": "weapon_star_needle", "desc_key": "weapon_desc_star_needle", "color": Color(0.95, 0.9, 0.2), "icon": "res://assets/sprites/icon_star_needle.png",  "roles": ["tag_ranged", "tag_aoe"]},
}

const PASSIVE_DATA: Dictionary = {
	"swift_boots":  {"name_key": "passive_swift_boots_name",  "desc_key": "passive_swift_boots_desc",  "color": Color(0.5, 0.85, 0.5),  "icon": "res://assets/sprites/shop_swift.png",  "roles": ["tag_mobility"],   "per_level_key": "passive_swift_boots_per_level"},
	"magnet_charm": {"name_key": "passive_magnet_charm_name", "desc_key": "passive_magnet_charm_desc", "color": Color(0.75, 0.5, 0.95), "icon": "res://assets/sprites/shop_magnet.png", "roles": ["tag_pickup"],     "per_level_key": "passive_magnet_charm_per_level"},
	"iron_heart":   {"name_key": "passive_iron_heart_name",   "desc_key": "passive_iron_heart_desc",   "color": Color(1.0, 0.35, 0.35), "icon": "res://assets/sprites/shop_heart.png",  "roles": ["tag_survive"],    "per_level_key": "passive_iron_heart_per_level"},
	"battle_focus": {"name_key": "passive_battle_focus_name", "desc_key": "passive_battle_focus_desc", "color": Color(0.9, 0.7, 0.2),   "icon": "res://assets/sprites/shop_focus.png",  "roles": ["tag_utility"],    "per_level_key": "passive_battle_focus_per_level"},
	"power_core":   {"name_key": "passive_power_core_name",   "desc_key": "passive_power_core_desc",   "color": Color(1.0, 0.3, 0.65),  "icon": "res://assets/sprites/shop_power.png",  "roles": ["tag_power"],      "per_level_key": "passive_power_core_per_level"},
}

# Localized display name for a weapon key ("Moon Dagger" -> "달의 단검").
static func weapon_display_name(weapon_key: String) -> String:
	if WEAPON_DATA.has(weapon_key):
		return Localization.tr_key(String(WEAPON_DATA[weapon_key]["name_key"]), weapon_key)
	return weapon_key

const TAG_NEW_COLOR := Color(0.4, 0.85, 1.0, 1.0)
const TAG_UP_COLOR := Color(1.0, 0.85, 0.45, 1.0)
const TAG_EVOLVE_COLOR := Color(1.0, 0.6, 0.95, 1.0)

const GLOW_BY_KIND := {
	"new":         Color(0.4, 0.75, 1.0),
	"up":          Color(1.0, 0.8, 0.4),
	"evolve":      Color(0.95, 0.5, 1.0),
	"passive_new": Color(0.45, 0.9, 0.55),
	"passive_up":  Color(1.0, 0.8, 0.4),
}
const REROLLS_PER_RUN := 2

# Free redraws left in this run; saved with it.
var rerolls_left: int = REROLLS_PER_RUN
var _reroll_btn: Button

var _options: Array = []
var _player: Player
var _cards: Array = []
var _pending_count: int = 0
# One touch reaches a card twice on Android: once as InputEventScreenTouch and
# once as the emulated InputEventMouseButton (and the SelectBtn can fire too).
# `_accepting` makes a shown set of cards resolve exactly once; the short
# debounce covers the next queued set, which is shown on a deferred call and
# could otherwise catch the tail of the same touch.
var _accepting: bool = false
var _shown_at_msec: int = 0
const SELECT_DEBOUNCE_MSEC := 180

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cards = [
		$Background/VBox/Card1,
		$Background/VBox/Card2,
		$Background/VBox/Card3,
	]
	_reroll_btn = Button.new()
	_reroll_btn.custom_minimum_size = Vector2(0, 76)
	_reroll_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_reroll_btn.icon = load("res://assets/sprites/ui/icon_hud/icon_hud_reroll.png")
	_reroll_btn.add_theme_constant_override("icon_max_width", 46)
	_reroll_btn.add_theme_font_size_override("font_size", 26)
	ButtonStyles.apply_stone(_reroll_btn, ButtonStyles.DIFFICULTY)
	_reroll_btn.pressed.connect(_on_reroll_pressed)
	$Background/VBox.add_child(_reroll_btn)

func _notification(what: int) -> void:
	# 레벨업 카드가 떠 있는 동안 Android Back은 의도적으로 무시한다.
	# GameRoot._toggle_pause_menu() 쪽에서도 level_up_ui.visible 가드로 무시하지만,
	# 의도를 LevelUpUI 자체에도 명시해두어 향후 재사용 시 안전하도록 한다.
	if visible and (what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST):
		pass

func show_for_player(p: Player) -> void:
	_player = p
	_pending_count += 1
	if visible:
		return
	_show_next()

func _on_reroll_pressed() -> void:
	if not visible or not _accepting or rerolls_left <= 0:
		return
	rerolls_left -= 1
	AudioManager.play("ui_click")
	_generate_options()
	_update_cards()
	_shown_at_msec = Time.get_ticks_msec()
	_animate_cards_in()

func _show_next() -> void:
	_generate_options()
	_update_cards()
	var title_lbl: Label = $Background/Title
	if title_lbl:
		title_lbl.text = Localization.tr_key("levelup_title")
	visible = true
	get_tree().paused = true
	_accepting = true
	_shown_at_msec = Time.get_ticks_msec()
	_animate_cards_in()

# Level-ups the player still has to choose (including the set on screen).
# RunPersist saves this so backing out mid-choice doesn't forfeit them.
func get_pending_count() -> int:
	return maxi(_pending_count, 0)

func _animate_cards_in() -> void:
	# Staggered pop-in (scale + fade). We can't tween `position` because cards
	# live inside a VBoxContainer that overrides positions every layout pass —
	# tweening position causes all three to collapse to the same y. Scale and
	# modulate are visual transforms that don't fight the container.
	for i in range(_cards.size()):
		var card: PanelContainer = _cards[i]
		card.pivot_offset = card.size * 0.5
		card.modulate.a = 0.0
		card.scale = Vector2(0.85, 0.85)
		var delay := float(i) * 0.08
		var tw_fade := create_tween()
		tw_fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw_fade.tween_interval(delay)
		tw_fade.tween_property(card, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		var tw_scale := create_tween()
		tw_scale.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw_scale.tween_interval(delay)
		tw_scale.tween_property(card, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _generate_options() -> void:
	var pool: Array = []
	var priority: Array = []
	var wm := _player.weapon_manager

	# Evolution opportunities (priority - shown first when available)
	for w in wm.weapons:
		if w.evolved:
			continue
		if Evolutions.can_evolve(w.weapon_name, w.level, Callable(wm, "get_passive_level")):
			var rule: Dictionary = Evolutions.RULES[w.weapon_name]
			var base_icon: String = ""
			var roles: Array = ["tag_evolve"]
			if WEAPON_DATA.has(w.weapon_name):
				base_icon = String(WEAPON_DATA[w.weapon_name].get("icon", ""))
				roles = (WEAPON_DATA[w.weapon_name].get("roles", []) as Array).duplicate()
				roles.push_front("tag_evolve")
			priority.append({
				"id": "evolve:" + w.weapon_name,
				"kind": "evolve",
				"title": Evolutions.display_name(w.weapon_name),
				"desc": Evolutions.display_desc(w.weapon_name),
				"color": rule["color"],
				"icon": base_icon,
				"level_line": Localization.tr_key("levelup_evolve_base_fmt") % Localization.tr_key(String(WEAPON_DATA[w.weapon_name]["name_key"]), w.weapon_name),
				"stats": Localization.tr_key("levelup_evolve_stats"),
				"roles": roles,
				"tag_text": Localization.tr_key("levelup_tag_evolve"),
				"tag_color": TAG_EVOLVE_COLOR,
			})

	for wname in WEAPON_DATA:
		if not wm.has_weapon(wname):
			var wd: Dictionary = WEAPON_DATA[wname]
			var sample := _sample_weapon_stats(wname)
			pool.append({
				"id": "new:" + wname,
				"kind": "new",
				"title": Localization.tr_key(String(wd["name_key"]), wname),
				"desc": Localization.tr_key(String(wd["desc_key"]), ""),
				"color": wd["color"],
				"icon": wd.get("icon", ""),
				"level_line": Localization.tr_key("levelup_new_weapon"),
				"stats": Localization.tr_key("levelup_stats_start_fmt") % [sample["dmg"], sample["cd"]],
				"roles": (wd.get("roles", []) as Array).duplicate(),
				"tag_text": Localization.tr_key("levelup_tag_new"),
				"tag_color": TAG_NEW_COLOR,
			})

	# Defensive dedup: if wm.weapons ever contains two instances of the same
	# weapon (root cause was fixed in WeaponManager.add_weapon, but keep the
	# UI immune), show only one "up:" card per weapon name.
	var seen_up := {}
	for w in wm.weapons:
		if w.evolved:
			continue
		var wname: String = w.weapon_name
		if seen_up.has(wname):
			continue
		seen_up[wname] = true
		if WEAPON_DATA.has(wname):
			var wd2: Dictionary = WEAPON_DATA[wname]
			var current_dmg: int = w.get_damage()
			var next_dmg: int = int(int(w.base_damage * WeaponBase.UPGRADE_DAMAGE_MULT) * w.damage_multiplier)
			var current_cd: float = w.get_display_cooldown()
			var next_cd: float = w.get_display_next_cooldown()
			pool.append({
				"id": "up:" + wname,
				"kind": "up",
				"title": Localization.tr_key(String(wd2["name_key"]), wname),
				"desc": Localization.tr_key(String(wd2["desc_key"]), ""),
				"color": wd2["color"].lightened(0.18),
				"icon": wd2.get("icon", ""),
				"level_line": Localization.tr_key("levelup_lv_change_fmt") % [w.level, w.level + 1],
				"stats": Localization.tr_key("levelup_stats_up_fmt") % [current_dmg, next_dmg, current_cd, next_cd],
				"roles": (wd2.get("roles", []) as Array).duplicate(),
				"tag_text": Localization.tr_key("levelup_tag_up_fmt") % (w.level + 1),
				"tag_color": TAG_UP_COLOR,
			})

	for pkey in PASSIVE_DATA:
		var p_level: int = wm.get_passive_level(pkey)
		if p_level < 5:
			var pd: Dictionary = PASSIVE_DATA[pkey]
			var is_new: bool = p_level == 0
			pool.append({
				"id": "passive:" + pkey,
				"kind": "passive_new" if is_new else "passive_up",
				"title": Localization.tr_key(String(pd["name_key"]), pkey),
				"desc": Localization.tr_key(String(pd["desc_key"]), ""),
				"color": pd["color"],
				"icon": pd.get("icon", ""),
				"level_line": (Localization.tr_key("levelup_new_passive") if is_new else (Localization.tr_key("levelup_passive_level_fmt") % [p_level, p_level + 1])),
				"stats": Localization.tr_key(String(pd.get("per_level_key", "")), ""),
				"roles": (pd.get("roles", []) as Array).duplicate(),
				"tag_text": (Localization.tr_key("levelup_tag_new") if is_new else (Localization.tr_key("levelup_tag_up_fmt") % (p_level + 1))),
				"tag_color": TAG_NEW_COLOR if is_new else TAG_UP_COLOR,
			})

	pool.shuffle()
	_options = priority + pool
	_options = _options.slice(0, 3)

	var fallback := {
		"id": "passive:iron_heart",
		"kind": "passive_new",
		"title": Localization.tr_key("passive_iron_heart_name", "Iron Heart"),
		"desc": Localization.tr_key("passive_iron_heart_desc", "Max HP +20"),
		"color": Color(1.0, 0.35, 0.35),
		"icon": "res://assets/sprites/shop_heart.png",
		"level_line": Localization.tr_key("levelup_new_passive"),
		"stats": Localization.tr_key("passive_iron_heart_per_level", "+20 Max HP"),
		"roles": ["tag_survive"],
		"tag_text": Localization.tr_key("levelup_tag_new"),
		"tag_color": TAG_NEW_COLOR,
	}
	while _options.size() < 3:
		_options.append(fallback)

# Returns the "starting" damage and cooldown shown when offering a brand-new
# weapon. Pulls per-weapon base stats from a small lookup so the player sees
# concrete numbers before committing.
func _sample_weapon_stats(wname: String) -> Dictionary:
	var passive_dmg_mult: float = 1.0 + _player.weapon_manager.get_passive_level("power_core") * 0.15
	var passive_cd_mult: float = maxf(1.0 - _player.weapon_manager.get_passive_level("battle_focus") * 0.08, 0.3)
	var base := {
		"Moon Dagger": {"dmg": 12, "cd": 1.2},
		"Spirit Orb":  {"dmg": 8,  "cd": 0.35},
		"Fire Wisp":   {"dmg": 22, "cd": 2.8},
		"Thorn Ring":  {"dmg": 10, "cd": 3.5},
		"Star Needle": {"dmg": 8,  "cd": 0.75},
	}
	var b: Dictionary = base.get(wname, {"dmg": 10, "cd": 1.0})
	return {
		"dmg": int(b["dmg"] * passive_dmg_mult),
		"cd": maxf(b["cd"] * passive_cd_mult, 0.15),
	}

# What the card leads to: the passive a weapon needs, or the weapon a passive evolves.
func _evolution_hint(id: String) -> String:
	for wname in Evolutions.RULES:
		var rule: Dictionary = Evolutions.RULES[wname]
		if id == "new:" + wname or id == "up:" + wname:
			var pd: Dictionary = PASSIVE_DATA[rule["required_passive"]]
			return Localization.tr_key("levelup_evolve_hint_fmt") % [Localization.tr_key(String(pd["name_key"])), int(rule["passive_level"])]
		if id == "passive:" + String(rule["required_passive"]) and _player.weapon_manager.has_weapon(wname):
			return Localization.tr_key("levelup_evolve_mat_fmt") % weapon_display_name(wname)
	return ""

func _update_cards() -> void:
	_reroll_btn.text = Localization.tr_key("levelup_reroll_fmt") % rerolls_left
	_reroll_btn.disabled = rerolls_left <= 0
	for i in range(3):
		if i >= _options.size() or i >= _cards.size():
			break
		_setup_card(_cards[i], _options[i], i)

func _setup_card(card: PanelContainer, opt: Dictionary, idx: int) -> void:
	var header: ColorRect = card.get_node_or_null("VBox/Header")
	var tag_lbl: Label = card.get_node_or_null("VBox/Header/Tag")
	var icon_rect: TextureRect = card.get_node_or_null("VBox/HBox/Icon")
	var title_lbl: Label = card.get_node_or_null("VBox/HBox/TitleBox/Title")
	var level_lbl: Label = card.get_node_or_null("VBox/HBox/TitleBox/LevelLine")
	var stats_lbl: Label = card.get_node_or_null("VBox/Stats")
	var desc_lbl: Label = card.get_node_or_null("VBox/Desc")
	var tags_lbl: Label = card.get_node_or_null("VBox/Tags")
	var btn: Button = card.get_node_or_null("VBox/SelectBtn")
	var color: Color = opt["color"]
	var kind: String = String(opt.get("kind", ""))
	var captured_idx := idx

	card.add_theme_stylebox_override("panel", UIKit.card_style(color))
	UIKit.set_card_glow(card, GLOW_BY_KIND.has(kind), GLOW_BY_KIND.get(kind, UIKit.TITLE_GOLD))

	# Whole card is the tap target — players can tap the icon, title, desc, or button.
	# Inner children must not stop the event from reaching the panel's gui_input.
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	var inner_vbox: VBoxContainer = card.get_node_or_null("VBox")
	if inner_vbox:
		inner_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_propagate_mouse_ignore(inner_vbox)
	for connection in card.gui_input.get_connections():
		card.gui_input.disconnect(connection["callable"])
	card.gui_input.connect(func(event): _on_card_gui_input(event, captured_idx))

	if header:
		header.color = color
	if tag_lbl:
		tag_lbl.text = String(opt.get("tag_text", ""))
		var tc: Color = opt.get("tag_color", Color.WHITE)
		tag_lbl.add_theme_color_override("font_color", tc.lightened(0.25))
	if icon_rect:
		var icon_path: String = String(opt.get("icon", ""))
		if icon_path != "":
			var icon_tex: Texture2D = load(icon_path)
			icon_rect.texture = icon_tex
			icon_rect.visible = true
		else:
			icon_rect.texture = null
			icon_rect.visible = false
	if title_lbl:
		title_lbl.text = String(opt.get("title", ""))
		title_lbl.add_theme_color_override("font_color", color.lightened(0.35))
	if level_lbl:
		var line: String = String(opt.get("level_line", ""))
		level_lbl.text = line
		level_lbl.visible = line != ""
	if stats_lbl:
		var st: String = String(opt.get("stats", ""))
		stats_lbl.text = st
		stats_lbl.visible = st != ""
	if desc_lbl:
		desc_lbl.text = String(opt.get("desc", ""))
	if tags_lbl:
		var hint: String = _evolution_hint(String(opt["id"]))
		tags_lbl.text = "★ " + hint if hint != "" else _format_role_tags(opt.get("roles", []))
		tags_lbl.add_theme_color_override("font_color", TAG_EVOLVE_COLOR if hint != "" else UIKit.TEXT_MUTED)
		tags_lbl.visible = tags_lbl.text != ""
	if btn:
		btn.text = "▶  " + Localization.tr_key("btn_select")
		for connection in btn.pressed.get_connections():
			btn.pressed.disconnect(connection["callable"])
		btn.pressed.connect(func(): _on_card_selected(captured_idx))
		var btn_normal := StyleBoxFlat.new()
		btn_normal.bg_color = color
		btn_normal.set_corner_radius_all(10)
		btn_normal.set_content_margin_all(8)
		var btn_hover := StyleBoxFlat.new()
		btn_hover.bg_color = color.lightened(0.18)
		btn_hover.set_corner_radius_all(10)
		btn_hover.set_content_margin_all(8)
		var btn_press := StyleBoxFlat.new()
		btn_press.bg_color = color.darkened(0.25)
		btn_press.set_corner_radius_all(10)
		btn_press.set_content_margin_all(8)
		btn.add_theme_stylebox_override("normal", btn_normal)
		btn.add_theme_stylebox_override("hover", btn_hover)
		btn.add_theme_stylebox_override("pressed", btn_press)
		btn.add_theme_stylebox_override("focus", btn_hover)
		btn.add_theme_color_override("font_color", Color.WHITE)
		btn.add_theme_color_override("font_hover_color", Color.WHITE)
		btn.add_theme_color_override("font_pressed_color", Color.WHITE)
		btn.add_theme_color_override("font_focus_color", Color.WHITE)
		# Heavy navy outline so the white label reads against any card hue
		# (bright green / orange / pink backgrounds all happen).
		var outline_color := Color(0.05, 0.07, 0.12, 0.95)
		btn.add_theme_color_override("font_outline_color", outline_color)
		btn.add_theme_constant_override("outline_size", 6)

func _propagate_mouse_ignore(node: Node) -> void:
	for child in node.get_children():
		if child is Button:
			continue
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		if child.get_child_count() > 0:
			_propagate_mouse_ignore(child)

func _format_role_tags(roles: Array) -> String:
	if roles.is_empty():
		return ""
	var parts: Array = []
	for r in roles:
		var key: String = String(r)
		if key == "":
			continue
		parts.append(Localization.tr_key(key, key))
	if parts.is_empty():
		return ""
	return "· " + " · ".join(parts) + " ·"

func _on_card_gui_input(event: InputEvent, idx: int) -> void:
	# Fire on release so a stray drag-out doesn't lock in a choice. On press
	# we play a tiny scale-down so the card visibly responds to touch — the
	# whole card is the tap target, but without feedback it felt dead.
	if event is InputEventScreenTouch:
		if event.pressed:
			_animate_card_press(idx, true)
		else:
			_animate_card_press(idx, false)
			_on_card_selected(idx)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_animate_card_press(idx, true)
		else:
			_animate_card_press(idx, false)
			_on_card_selected(idx)

func _animate_card_press(idx: int, pressed: bool) -> void:
	if idx >= _cards.size():
		return
	var card: PanelContainer = _cards[idx]
	if not is_instance_valid(card):
		return
	var target: Vector2 = Vector2(0.96, 0.96) if pressed else Vector2.ONE
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(card, "scale", target, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_card_selected(idx: int, bypass_debounce: bool = false) -> void:
	if not visible or not _accepting:
		return
	if idx < 0 or idx >= _options.size():
		return
	if not bypass_debounce and Time.get_ticks_msec() - _shown_at_msec < SELECT_DEBOUNCE_MSEC:
		return
	_accepting = false
	var opt: Dictionary = _options[idx]
	upgrade_chosen.emit(opt["id"])
	_pending_count = maxi(_pending_count - 1, 0)
	if _pending_count > 0:
		call_deferred("_show_next")
	else:
		visible = false
		get_tree().paused = false
