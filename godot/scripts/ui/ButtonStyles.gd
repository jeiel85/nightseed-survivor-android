class_name ButtonStyles
extends RefCounted

## Three kinds of button and no more: `solid` for the one main action on a
## screen, `surface` for the rest, `plain` for type that can be pressed.

static func solid(button: Button) -> void:
	_boxes(button, UIKit.flat(UIKit.EMBER), UIKit.flat(UIKit.EMBER.lightened(0.06)), UIKit.flat(UIKit.EMBER.darkened(0.22)), UIKit.flat(UIKit.SURFACE))
	_ink(button, UIKit.CHAR)

static func surface(button: Button) -> void:
	_boxes(button, UIKit.flat(UIKit.SURFACE_UP), UIKit.flat(UIKit.SURFACE_UP.lightened(0.05)), UIKit.flat(UIKit.SURFACE), UIKit.flat(UIKit.SURFACE))
	_ink(button, UIKit.INK)

static func plain(button: Button) -> void:
	_boxes(button, StyleBoxEmpty.new(), StyleBoxEmpty.new(), UIKit.flat(Color(UIKit.INK, 0.10)), StyleBoxEmpty.new())
	_ink(button, UIKit.INK)

static func _boxes(button: Button, normal: StyleBox, hover: StyleBox, pressed: StyleBox, disabled: StyleBox) -> void:
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

static func _ink(button: Button, color: Color) -> void:
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, color)
	button.add_theme_color_override("font_disabled_color", UIKit.INK_FAINT)
