class_name UIKit
extends RefCounted

## Shared look: warm off-white type on near-black, one ember colour, flat
## surfaces with small corners. No rims, bevels or halos.

const TITLE_FONT := preload("res://assets/fonts/title_font.tres")

const INK := Color(0.925, 0.886, 0.816)
const INK_QUIET := Color(0.925, 0.886, 0.816, 0.62)
const INK_FAINT := Color(0.925, 0.886, 0.816, 0.34)
const LINE := Color(0.925, 0.886, 0.816, 0.15)
const EMBER := Color(0.86, 0.41, 0.16)
const EMBER_TEXT := Color(0.96, 0.56, 0.28)
const CHAR := Color(0.09, 0.045, 0.025)
const NIGHT := Color(0.027, 0.027, 0.039)
const SURFACE := Color(0.082, 0.075, 0.078)
const SURFACE_UP := Color(0.155, 0.14, 0.138)

static func flat(color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	return sb

static func panel_style() -> StyleBoxFlat:
	var sb := flat(Color(SURFACE, 0.97))
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	return sb

## A panel whose left edge carries `mark`, the way the level-up cards show
## what kind of card they are.
static func marked_style(mark: Color) -> StyleBoxFlat:
	var sb := panel_style()
	sb.border_width_left = 6
	sb.border_color = mark
	sb.content_margin_left = 26
	return sb

## Outline around whatever the keyboard is on. Godot leaves it out after a tap.
static func focus_style() -> StyleBoxFlat:
	var sb := flat(INK)
	sb.draw_center = false
	sb.set_border_width_all(3)
	return sb

static func label(text: String, size: int, color: Color = INK, title: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if title:
		l.add_theme_font_override("font", TITLE_FONT)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func paragraph(text: String, size: int, color: Color = INK) -> Label:
	var l := label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_constant_override("line_spacing", int(size * 0.35))
	return l

static func line() -> ColorRect:
	var r := ColorRect.new()
	r.color = LINE
	r.custom_minimum_size = Vector2(0, 2)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func picture(path: String, size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.custom_minimum_size = size
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

## A pill with a round knob, for switches; with width == height it is just the
## knob, for sliders.
static func knob_texture(width: int, height: int, on: bool) -> ImageTexture:
	var img := Image.create(width, height, false, Image.FORMAT_RGBA8)
	var r := height * 0.5
	var track := EMBER if on else SURFACE_UP
	var knob := Vector2(width - r if on else r, r)
	var gap := 0.0 if width == height else 5.0
	for y in range(height):
		for x in range(width):
			var p := Vector2(x + 0.5, y + 0.5)
			var spine := Vector2(clampf(p.x, r, width - r), r)
			var c := Color(track, clampf(r - p.distance_to(spine), 0.0, 1.0))
			c = c.lerp(INK, clampf(r - gap - p.distance_to(knob), 0.0, 1.0))
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)
