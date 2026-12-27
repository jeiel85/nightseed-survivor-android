extends RefCounted
class_name ButtonStyles

# Menu/result button color palette — applied at runtime via add_theme_stylebox_override.
# Tuned for the dark game background; each entry is the "normal" tone, hover lightens, pressed darkens.
const PLAY        := Color(0.86, 0.55, 0.20)   # warm amber — legacy CTA tone (kept for back-compat)
const CHARACTER   := Color(0.20, 0.55, 0.72)   # teal
const STAGE       := Color(0.58, 0.40, 0.22)   # earth/brass
const SHOP        := Color(0.22, 0.62, 0.36)   # green
const DIFFICULTY  := Color(0.52, 0.30, 0.72)   # violet
const LEADERBOARD := Color(0.78, 0.62, 0.20)   # gold (★)
const CODEX       := Color(0.30, 0.36, 0.72)   # indigo
const LANGUAGE    := Color(0.34, 0.42, 0.52)   # slate
const CREDITS     := Color(0.26, 0.26, 0.34)   # graphite
const VICTORY     := Color(0.86, 0.55, 0.20)   # amber (=PLAY)
const DEFEAT      := Color(0.82, 0.32, 0.32)   # red
const NEUTRAL     := Color(0.34, 0.42, 0.52)   # slate (back-to-menu, secondary)
const REWARD_AD   := Color(0.48, 0.30, 0.72)   # violet — rewarded-ad CTA

# Dark text on the ember-gold main action; navy panels with a coloured rim for the rest.
const MOON_TEXT         := Color(0.043, 0.078, 0.149)  # #0B1426 짙은 남색 텍스트
const STONE_PRIMARY     := Color(0.090, 0.104, 0.172)  # #141823 어두운 청회색
const STONE_SECONDARY   := Color(0.060, 0.070, 0.120)  # #0E1018 더 어두운 청회색
const STONE_TEXT        := Color(0.910, 0.940, 1.000)  # 거의 흰색 (살짝 푸른 기운)
const STONE_BORDER      := Color(0.380, 0.450, 0.580)  # 흐린 달빛 테두리

static func apply(button: Button, base: Color) -> void:
	button.add_theme_stylebox_override("normal",   _box(base, 0.0))
	button.add_theme_stylebox_override("hover",    _box(base, 0.16))
	button.add_theme_stylebox_override("pressed",  _box(base, -0.20))
	button.add_theme_stylebox_override("focus",    _focus_box(base))
	button.add_theme_stylebox_override("disabled", _box(base.darkened(0.45), 0.0))
	button.add_theme_color_override("font_color", Color(1, 1, 1))
	button.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	button.add_theme_color_override("font_pressed_color", Color(0.95, 0.95, 0.95))
	button.add_theme_color_override("font_focus_color", Color(1, 1, 1))

# The one main action on a screen: ember gold with dark text.
static func apply_amber(button: Button) -> void:
	button.add_theme_stylebox_override("normal",   _amber_box(0.0))
	button.add_theme_stylebox_override("hover",    _amber_box(0.10))
	button.add_theme_stylebox_override("pressed",  _amber_box(-0.14))
	button.add_theme_stylebox_override("focus",    _amber_box(0.06))
	button.add_theme_stylebox_override("disabled", _amber_box(-0.5))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, MOON_TEXT)

static func _amber_box(shift: float) -> StyleBoxFlat:
	var base := Color(1.0, 0.74, 0.32)
	var sb := StyleBoxFlat.new()
	sb.bg_color = base.lightened(shift) if shift > 0.0 else base.darkened(-shift)
	sb.border_color = Color(0.72, 0.38, 0.12)
	sb.border_width_bottom = 8 if shift >= 0.0 else 3
	sb.set_corner_radius_all(22)
	sb.shadow_color = Color(1.0, 0.55, 0.15, 0.35)
	sb.shadow_size = 16
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 8
	sb.content_margin_bottom = 14
	return sb

# Stone primary — dark stone fill with an accent border (uses the legacy CHARACTER/STAGE/… hue).
# `accent` is the per-button hue used for the border and a subtle hover tint.
static func apply_stone(button: Button, accent: Color) -> void:
	button.add_theme_stylebox_override("normal",   _stone_box(STONE_PRIMARY, accent, 0.0, true))
	button.add_theme_stylebox_override("hover",    _stone_box(STONE_PRIMARY, accent, 0.10, true))
	button.add_theme_stylebox_override("pressed",  _stone_box(STONE_PRIMARY, accent, -0.10, true))
	button.add_theme_stylebox_override("focus",    _stone_focus_box(accent, true))
	button.add_theme_stylebox_override("disabled", _stone_box(STONE_PRIMARY.darkened(0.30), accent.darkened(0.45), 0.0, true))
	button.add_theme_color_override("font_color", STONE_TEXT)
	button.add_theme_color_override("font_hover_color", STONE_TEXT)
	button.add_theme_color_override("font_pressed_color", STONE_TEXT.darkened(0.10))
	button.add_theme_color_override("font_focus_color", STONE_TEXT)

# Stone secondary — quieter recessed panel for story/leaderboard/language/credits.
static func apply_stone_secondary(button: Button, accent: Color = STONE_BORDER) -> void:
	button.add_theme_stylebox_override("normal",   _stone_box(STONE_SECONDARY, accent, 0.0, false))
	button.add_theme_stylebox_override("hover",    _stone_box(STONE_SECONDARY, accent, 0.08, false))
	button.add_theme_stylebox_override("pressed",  _stone_box(STONE_SECONDARY, accent, -0.10, false))
	button.add_theme_stylebox_override("focus",    _stone_focus_box(accent, false))
	button.add_theme_stylebox_override("disabled", _stone_box(STONE_SECONDARY.darkened(0.30), accent.darkened(0.45), 0.0, false))
	button.add_theme_color_override("font_color", STONE_TEXT.darkened(0.05))
	button.add_theme_color_override("font_hover_color", STONE_TEXT)
	button.add_theme_color_override("font_pressed_color", STONE_TEXT.darkened(0.15))
	button.add_theme_color_override("font_focus_color", STONE_TEXT)

static func _box(base: Color, shift: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	var c := base
	if shift > 0.0:
		c = c.lightened(shift)
	elif shift < 0.0:
		c = c.darkened(-shift)
	sb.bg_color = c
	sb.set_corner_radius_all(18)
	sb.border_width_bottom = 6
	sb.border_color = base.darkened(0.4)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 6
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb

static func _focus_box(base: Color) -> StyleBoxFlat:
	var sb := _box(base, 0.0)
	sb.border_color = Color(1, 1, 1, 0.85)
	sb.set_border_width_all(3)
	return sb

# Stone box — primary uses an emphasized top border ("rune line"), secondary uses a thin frame.
static func _stone_box(base: Color, accent: Color, shift: float, primary: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	var c := base
	if shift > 0.0:
		c = c.lightened(shift)
		# Bleed a hint of the accent hue on hover.
		c = c.lerp(accent, 0.08)
	elif shift < 0.0:
		c = c.darkened(-shift)
	sb.bg_color = c
	sb.set_corner_radius_all(18 if primary else 14)
	if primary:
		sb.border_width_top = 2
		sb.border_width_bottom = 5
		sb.border_width_left = 2
		sb.border_width_right = 2
		sb.border_color = accent.lightened(0.10)
	else:
		sb.set_border_width_all(2)
		sb.border_color = accent.darkened(0.10)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8 if primary else 6
	sb.content_margin_bottom = 8 if primary else 6
	return sb

static func _stone_focus_box(accent: Color, primary: bool) -> StyleBoxFlat:
	var sb := _stone_box(STONE_PRIMARY if primary else STONE_SECONDARY, accent, 0.0, primary)
	sb.border_color = Color(1, 1, 1, 0.85)
	sb.set_border_width_all(3)
	return sb
