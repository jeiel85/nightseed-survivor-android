extends CanvasLayer
class_name HUD

@onready var top_bar: Control = $TopBar
@onready var hp_bar: ProgressBar = $TopBar/HPBar
@onready var hp_label: Label = $TopBar/HPLabel
@onready var xp_bar: ProgressBar = $TopBar/XPBar
@onready var time_label: Label = $TopBar/TimeRow/TimeLabel
@onready var level_label: Label = $TopBar/LevelLabel
@onready var kill_label: Label = $TopBar/StatsRow/KillCell/KillLabel
@onready var gold_label: Label = $TopBar/StatsRow/GoldCell/GoldLabel

@onready var loadout: HBoxContainer = $TopBar/Loadout
@onready var banner: Label = $Banner

const TOP_BAR_BASE_HEIGHT: float = 176.0

const HP_COLOR_FULL: Color = Color(0.36, 0.84, 0.42, 1.0)   # green
const HP_COLOR_WARN: Color = Color(0.95, 0.78, 0.25, 1.0)   # amber
const HP_COLOR_CRIT: Color = Color(0.92, 0.30, 0.30, 1.0)   # red
const HP_WARN_THRESHOLD: float = 0.55
const HP_CRIT_THRESHOLD: float = 0.30

var _last_hp: int = 0
var _last_max: int = 0
var _last_level: int = 1
var _last_kills: int = 0
var _last_gold: int = 0

var _hp_fill_style: StyleBoxFlat
var _hp_pulse_tween: Tween

func _ready() -> void:
	if Localization:
		Localization.language_changed.connect(_on_language_changed)
	_init_hp_bar_style()
	_init_xp_bar_style()
	_init_shade()
	_add_pause_button()
	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)

func _init_hp_bar_style() -> void:
	if not is_instance_valid(hp_bar):
		return
	var bg := _bar_box(Color(0.05, 0.05, 0.1, 0.85), 15)
	hp_bar.add_theme_stylebox_override("background", bg)
	_hp_fill_style = _bar_box(HP_COLOR_FULL, 15)
	hp_bar.add_theme_stylebox_override("fill", _hp_fill_style)

func _init_xp_bar_style() -> void:
	if not is_instance_valid(xp_bar):
		return
	xp_bar.add_theme_stylebox_override("background", _bar_box(Color(0.05, 0.06, 0.12, 0.85), 9))
	xp_bar.add_theme_stylebox_override("fill", _bar_box(Color(0.36, 0.72, 1.0), 9))

static func _bar_box(color: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.border_color = Color(0.02, 0.02, 0.05, 0.9)
	sb.set_border_width_all(2)
	return sb

# Text stays readable over a bright field without a solid bar across the top.
func _init_shade() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(0.02, 0.02, 0.06, 0.82))
	g.set_color(1, Color(0.02, 0.02, 0.06, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill_to = Vector2(0, 1)
	tex.width = 4
	tex.height = 64
	($TopBar/Shade as TextureRect).texture = tex

## Weapons and passives the player carries, with their levels.
func set_loadout(wm: WeaponManager) -> void:
	for c in loadout.get_children():
		c.queue_free()
	for w in wm.weapons:
		if LevelUpUI.WEAPON_DATA.has(w.weapon_name):
			_add_slot(LevelUpUI.WEAPON_DATA[w.weapon_name], "★" if w.evolved else str(w.level), w.evolved)
	for key in wm.passives:
		if int(wm.passives[key]) > 0 and LevelUpUI.PASSIVE_DATA.has(key):
			_add_slot(LevelUpUI.PASSIVE_DATA[key], str(wm.passives[key]), false)

func _add_slot(data: Dictionary, level: String, evolved: bool) -> void:
	var icon := TextureRect.new()
	icon.texture = load(data["icon"])
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 3)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var slot := Control.new()
	slot.custom_minimum_size = Vector2(46, 46)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate := Panel.new()
	plate.add_theme_stylebox_override("panel", UIKit.flat(Color(UIKit.SURFACE, 0.85)))
	plate.set_anchors_preset(Control.PRESET_FULL_RECT)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(plate)
	slot.add_child(icon)
	loadout.add_child(slot)
	var l := Label.new()
	l.text = level
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.offset_top = 14.0
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", Color(1.0, 0.7, 1.0) if evolved else Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color(UIKit.NIGHT, 0.92))
	l.add_theme_constant_override("outline_size", 6)
	slot.add_child(l)

signal pause_pressed

func _add_pause_button() -> void:
	var b := Button.new()
	b.name = "BtnPause"
	b.focus_mode = Control.FOCUS_NONE
	ButtonStyles.surface(b)
	$TopBar.add_child(b)
	b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	b.offset_left = -90.0
	b.offset_top = 214.0
	b.offset_right = -22.0
	b.offset_bottom = 282.0
	b.draw.connect(func() -> void:
		for x in [23.0, 38.0]:
			b.draw_rect(Rect2(x, 21, 8, 26), UIKit.INK))
	b.pressed.connect(func() -> void: pause_pressed.emit())

func place_gauge(gauge: Control) -> void:
	$TopBar.add_child(gauge)
	gauge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gauge.offset_left = -94.0
	gauge.offset_top = 126.0
	gauge.offset_right = -18.0
	gauge.offset_bottom = 202.0

var _banner_tween: Tween

func show_banner(text: String, color: Color) -> void:
	banner.text = text
	banner.add_theme_color_override("font_color", color)
	banner.visible = true
	banner.modulate.a = 0.0
	banner.pivot_offset = banner.size * 0.5
	banner.scale = Vector2(1.5, 1.5)
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(banner, "modulate:a", 1.0, 0.15)
	_banner_tween.parallel().tween_property(banner, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tween.tween_interval(1.4)
	_banner_tween.tween_property(banner, "modulate:a", 0.0, 0.4)
	_banner_tween.tween_callback(func() -> void: banner.visible = false)

# Push HUD away from display cutouts (notch / punch-hole) so the in-game
# time/HP do not collide with the system clock. On devices without a cutout
# the safe area equals the window, so the offsets resolve to zero.
func _apply_safe_area() -> void:
	if not is_instance_valid(top_bar):
		return
	var win: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	# Some desktop platforms return a screen-space rect; clamp to the window
	# so the offsets never go negative or larger than the viewport.
	var top_inset: float = clamp(float(safe.position.y), 0.0, float(win.y) * 0.25)
	var left_inset: float = clamp(float(safe.position.x), 0.0, float(win.x) * 0.25)
	var right_inset: float = clamp(float(win.x) - float(safe.position.x + safe.size.x), 0.0, float(win.x) * 0.25)
	top_bar.offset_top = top_inset
	top_bar.offset_bottom = TOP_BAR_BASE_HEIGHT + top_inset
	top_bar.offset_left = left_inset
	top_bar.offset_right = -right_inset

func _on_language_changed(_lang: String) -> void:
	set_hp(_last_hp, _last_max)
	set_level(_last_level)
	set_kills(_last_kills)
	set_gold(_last_gold)

var _hp_tween: Tween
var _xp_tween: Tween

func set_hp(current: int, max_val: int) -> void:
	_last_hp = current
	_last_max = max_val
	if not is_instance_valid(hp_bar):
		return
	hp_bar.max_value = max_val
	if _hp_tween and _hp_tween.is_valid():
		_hp_tween.kill()
	_hp_tween = create_tween()
	_hp_tween.tween_property(hp_bar, "value", float(current), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hp_label.text = "%d / %d" % [current, max_val]
	_update_hp_bar_color(current, max_val)

func _update_hp_bar_color(current: int, max_val: int) -> void:
	if _hp_fill_style == null or max_val <= 0:
		return
	var pct := float(current) / float(max_val)
	var target: Color
	if pct <= HP_CRIT_THRESHOLD:
		target = HP_COLOR_CRIT
	elif pct <= HP_WARN_THRESHOLD:
		# Lerp warn→crit between thresholds so the shift is gradual, not abrupt.
		var t := 1.0 - (pct - HP_CRIT_THRESHOLD) / (HP_WARN_THRESHOLD - HP_CRIT_THRESHOLD)
		target = HP_COLOR_WARN.lerp(HP_COLOR_CRIT, t)
	else:
		target = HP_COLOR_FULL
	_hp_fill_style.bg_color = target
	# Pulse the whole bar when critical — only at <= crit threshold, otherwise
	# leave at full opacity so re-entering safe HP cancels any residual fade.
	if _hp_pulse_tween and _hp_pulse_tween.is_valid():
		_hp_pulse_tween.kill()
	if pct <= HP_CRIT_THRESHOLD and current > 0:
		_hp_pulse_tween = create_tween().set_loops()
		_hp_pulse_tween.tween_property(hp_bar, "modulate:a", 0.55, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_hp_pulse_tween.tween_property(hp_bar, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		hp_bar.modulate.a = 1.0

func set_xp(current: int, needed: int) -> void:
	if not is_instance_valid(xp_bar):
		return
	xp_bar.max_value = needed
	if _xp_tween and _xp_tween.is_valid():
		_xp_tween.kill()
	_xp_tween = create_tween()
	_xp_tween.tween_property(xp_bar, "value", float(current), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func set_level(level: int) -> void:
	_last_level = level
	if is_instance_valid(level_label):
		level_label.text = Localization.tr_key("hud_level_fmt") % level

func set_time(seconds_remaining: float) -> void:
	if not is_instance_valid(time_label):
		return
	var total := maxi(int(seconds_remaining), 0)
	var m := total / 60
	var s := total % 60
	time_label.text = "%d:%02d" % [m, s]

func set_kills(count: int) -> void:
	_last_kills = count
	if is_instance_valid(kill_label):
		kill_label.text = str(count)

func set_gold(amount: int) -> void:
	_last_gold = amount
	if is_instance_valid(gold_label):
		gold_label.text = str(amount)
