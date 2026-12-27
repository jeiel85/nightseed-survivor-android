class_name UIKit
extends RefCounted

## Shared look for every screen: a dark painted backdrop, gold titles, deep navy
## cards with a thin metal rim, and one glow for "selected".

const BG_PATH := "res://assets/sprites/ui/story/bg_story_chamber.png"

const TITLE_GOLD := Color(0.98, 0.86, 0.58)
const TEXT_PRIMARY := Color(0.93, 0.95, 1.0)
const TEXT_MUTED := Color(0.68, 0.73, 0.84)
const OUTLINE_NAVY := Color(0.03, 0.04, 0.09, 0.92)
const CARD_FILL := Color(0.075, 0.085, 0.145, 0.95)
const CARD_RIM := Color(0.36, 0.41, 0.56)

static func apply_screen_chrome(screen: Control, title: Label, back_btn: Button) -> void:
	_add_backdrop(screen)
	if title != null:
		title.add_theme_color_override("font_color", TITLE_GOLD)
		title.add_theme_color_override("font_outline_color", OUTLINE_NAVY)
		title.add_theme_constant_override("outline_size", 8)
	if back_btn != null:
		ButtonStyles.apply_stone(back_btn, ButtonStyles.STONE_BORDER)

static func _add_backdrop(screen: Control) -> void:
	if screen.get_node_or_null("UIKitBackdrop") != null:
		return
	var bg := TextureRect.new()
	bg.name = "UIKitBackdrop"
	bg.texture = load(BG_PATH)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.75, 0.85, 1.25)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(bg)
	screen.move_child(bg, 0)

## Card with a rim that leans toward `accent`.
static func card_style(accent: Color = CARD_RIM) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = CARD_FILL.lerp(Color(accent.r, accent.g, accent.b, CARD_FILL.a), 0.07)
	sb.border_color = CARD_RIM.lerp(accent, 0.45)
	sb.set_border_width_all(2)
	sb.border_width_bottom = 4
	sb.set_corner_radius_all(18)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 5)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	sb.anti_aliasing_size = 1.2
	return sb

const GLOW_OUTSET := 3.0

## A bright rim with a halo around a card. Drawn through the card's `draw` signal:
## PanelContainer forces every child into its content rect, so an overlay node
## would sit on top of the text.
static func set_card_glow(card: PanelContainer, on: bool, color: Color = TITLE_GOLD) -> void:
	var box: StyleBoxFlat = null
	if on:
		box = StyleBoxFlat.new()
		box.draw_center = false
		box.border_color = color
		box.set_border_width_all(4)
		box.set_corner_radius_all(20)
		box.shadow_color = Color(color.r, color.g, color.b, 0.35)
		box.shadow_size = 16
	card.set_meta("uikit_glow_box", box)
	if not card.has_meta("uikit_glow_wired"):
		card.set_meta("uikit_glow_wired", true)
		card.draw.connect(func() -> void:
			var b = card.get_meta("uikit_glow_box") if card.has_meta("uikit_glow_box") else null
			if b is StyleBox:
				card.draw_style_box(b, Rect2(Vector2.ZERO, card.size).grow(GLOW_OUTSET))
		)
	card.queue_redraw()
