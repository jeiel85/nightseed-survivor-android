class_name ChestUI
extends CanvasLayer

## The treasure chest screen. GameRoot has already applied the rewards when this
## opens (so closing the app here loses nothing); it only reveals them one by one.
## A tap skips ahead, a second tap closes. It also closes by itself.

signal closed

const OPEN_DELAY := 0.55
const REVEAL_STEP := 0.32
const AUTO_CLOSE := 6.0

var _root: Control
var _rays: Control
var _chest: TextureRect
var _list: VBoxContainer
var _hint: Label
var _t: float = 0.0
var _shown: int = 0
var _rewards: Array = []

func _ready() -> void:
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.gui_input.connect(_on_input)
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.06, 0.86)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	_rays = Control.new()
	_rays.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rays.material = BattleFx.add_material()
	_rays.draw.connect(_draw_rays)
	_root.add_child(_rays)
	_chest = TextureRect.new()
	_chest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_chest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_chest.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_chest.size = Vector2(280, 280)
	_chest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_chest)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 12)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_list)
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 24)
	_hint.add_theme_color_override("font_color", UIKit.TEXT_MUTED)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hint)

## `rewards`: [{icon, title, line, color}], already granted.
func open(rewards: Array) -> void:
	_rewards = rewards
	_shown = 0
	_t = 0.0
	for c in _list.get_children():
		c.queue_free()
	_chest.texture = load("res://assets/sprites/pickup_chest.png")
	_hint.text = Localization.tr_key("chest_continue")
	_hint.visible = false
	visible = true
	get_tree().paused = true
	AudioManager.play("chest", 0.0)
	_layout()

func _layout() -> void:
	var s := _root.size
	var top: float = s.y * 0.16
	_chest.position = Vector2(s.x * 0.5 - 140.0, top)
	_list.position = Vector2(maxf(s.x * 0.5 - 290.0, 30.0), top + 310.0)
	_list.size.x = minf(580.0, s.x - 60.0)
	_hint.position = Vector2(0, s.y - 120.0)
	_hint.size.x = s.x

func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	_layout()
	_rays.queue_redraw()
	_chest.pivot_offset = _chest.size * 0.5
	if _t < OPEN_DELAY:
		_chest.rotation = sin(_t * 55.0) * 0.07 * (_t / OPEN_DELAY)
		return
	_chest.rotation = 0.0
	if _shown == 0:
		_chest.texture = load("res://assets/sprites/ui/icon_reward/icon_reward_chest_open.png")
	while _shown < _rewards.size() and _t >= OPEN_DELAY + REVEAL_STEP * _shown:
		_reveal(_rewards[_shown])
		_shown += 1
	_hint.visible = _shown >= _rewards.size()
	if _t > OPEN_DELAY + REVEAL_STEP * _rewards.size() + AUTO_CLOSE:
		_close()

func _reveal(r: Dictionary) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIKit.card_style(r["color"]))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	card.add_child(row)
	var icon := TextureRect.new()
	icon.texture = load(r["icon"])
	icon.custom_minimum_size = Vector2(68, 68)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon)
	var text := VBoxContainer.new()
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(text)
	for part in [[r["title"], 30, Color.WHITE], [r["line"], 22, UIKit.TITLE_GOLD]]:
		var l := Label.new()
		l.text = part[0]
		l.add_theme_font_size_override("font_size", part[1])
		l.add_theme_color_override("font_color", part[2])
		text.add_child(l)
	_list.add_child(card)
	card.modulate.a = 0.0
	var tw := card.create_tween()
	tw.tween_property(card, "modulate:a", 1.0, 0.18)
	AudioManager.play("pickup_gold", -2.0)

func _draw_rays() -> void:
	if _t < OPEN_DELAY:
		return
	var c := _chest.position + Vector2(140, 130)
	var open_t: float = minf((_t - OPEN_DELAY) * 3.0, 1.0)
	_rays.draw_texture_rect(BattleFx.glow_texture(), Rect2(c - Vector2.ONE * 380.0 * open_t, Vector2.ONE * 760.0 * open_t), false, Color(1.0, 0.7, 0.3, 0.8))
	for i in range(12):
		var a := TAU * i / 12.0 + _t * 0.35
		var w: float = 0.07 + 0.03 * (i % 3)
		var tip := 560.0 * open_t
		_rays.draw_polygon(
			PackedVector2Array([c, c + Vector2.from_angle(a - w) * tip, c + Vector2.from_angle(a + w) * tip]),
			PackedColorArray([Color(1.0, 0.8, 0.4, 0.5), Color(1.0, 0.7, 0.3, 0.0), Color(1.0, 0.7, 0.3, 0.0)]))

func _on_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _shown < _rewards.size():
		_t = maxf(_t, OPEN_DELAY + REVEAL_STEP * _rewards.size())
	elif _t > OPEN_DELAY + 0.35:
		_close()

func _close() -> void:
	visible = false
	get_tree().paused = false
	closed.emit()
