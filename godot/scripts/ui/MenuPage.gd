class_name MenuPage
extends Control

## Base of every screen behind the title: name on the left, gold on the right
## where it matters, the content between, and the way back at the bottom.
## Subclasses fill `body` in `_build()`.

const MARGIN := 44.0
const MAX_WIDTH := 712.0

var body: VBoxContainer
var title_label: Label
var gold_label: Label
var btn_back: Button

var _column: VBoxContainer
var _scroll: ScrollContainer

func _ready() -> void:
	AudioManager.play_bgm("menu")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var night := ColorRect.new()
	night.color = UIKit.NIGHT
	night.set_anchors_preset(Control.PRESET_FULL_RECT)
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(night)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 0)
	add_child(_column)
	var head := HBoxContainer.new()
	head.custom_minimum_size = Vector2(0, 96)
	_column.add_child(head)
	title_label = UIKit.label("", 50, UIKit.INK, true)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(title_label)
	if _shows_gold():
		gold_label = UIKit.label("", 27)
		gold_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(gold_label)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 0)
	if _scrolls():
		_scroll = ScrollContainer.new()
		_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		_scroll.follow_focus = true
		_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_column.add_child(_scroll)
		_scroll.add_child(body)
	else:
		body.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_column.add_child(body)
	_column.add_child(UIKit.line())
	btn_back = Button.new()
	btn_back.custom_minimum_size = Vector2(0, 92)
	btn_back.add_theme_font_size_override("font_size", 27)
	ButtonStyles.plain(btn_back)
	btn_back.pressed.connect(_on_back_pressed)
	_column.add_child(btn_back)
	_build()
	_apply_text()
	Localization.language_changed.connect(func(_lang: String) -> void: _apply_text())
	resized.connect(_fit)
	# Wrapped text first reports the height it would have at no width at all;
	# without this the column would keep that size.
	_column.minimum_size_changed.connect(_fit, CONNECT_DEFERRED)
	_fit()

func _title_key() -> String:
	return ""

func _shows_gold() -> bool:
	return false

func _scrolls() -> bool:
	return true

func _build() -> void:
	pass

func _apply_text() -> void:
	title_label.text = Localization.tr_key(_title_key())
	btn_back.text = Localization.tr_key("btn_back")
	_refresh_gold()

func _refresh_gold() -> void:
	if gold_label != null:
		gold_label.text = Localization.tr_key("menu_gold_fmt") % GameData.gold

func _fit() -> void:
	var side := maxf(MARGIN, (size.x - MAX_WIDTH) * 0.5)
	var top := top_inset(size.y) + 14.0
	_column.position = Vector2(side, top)
	_column.size = Vector2(size.x - side * 2.0, size.y - top - 14.0)

## Room for a notch or a punch-hole camera, in units of a screen `height` tall.
static func top_inset(height: float) -> float:
	var win := DisplayServer.window_get_size()
	if win.y <= 0 or not OS.has_feature("mobile"):
		return 0.0
	return clampf(float(DisplayServer.get_display_safe_area().position.y), 0.0, win.y * 0.12) * height / win.y

func _gap(height: float) -> void:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(c)

# Empties the page to be filled again. Someone on a keyboard stays at the same
# place in the new list.
func _clear_body() -> void:
	var held := get_viewport().gui_get_focus_owner()
	if held != null and held.has_focus(true) and body.is_ancestor_of(held):
		_focus_at.call_deferred(_focusable().find(held))
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()

func _focusable() -> Array:
	return body.find_children("*", "Control", true, false).filter(
		func(c: Control) -> bool: return c.focus_mode == Control.FOCUS_ALL)

func _focus_at(index: int) -> void:
	var all := _focusable()
	if not all.is_empty():
		(all[clampi(index, 0, all.size() - 1)] as Control).grab_focus()

func _on_back_pressed() -> void:
	Transition.change_scene("res://scenes/ui/MainMenu.tscn")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_on_back_pressed()
