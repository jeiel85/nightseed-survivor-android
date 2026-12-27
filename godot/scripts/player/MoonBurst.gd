class_name MoonBurst
extends CanvasLayer

## The player's one active skill. Every kill charges the moon; when it is full,
## the button (or Space) breaks it over the field: heavy damage and a push to
## everything on screen, and a moment of safety.
##
## The button reads raw touches. Godot only turns the first finger into mouse
## clicks, and that finger is on the joystick during a fight.

signal fired

const BASE_COST := 40
const COST_STEP := 15
const MAX_COST := 130
const RADIUS := 560.0
const SAFE_SECONDS := 1.2
const BUTTON_RADIUS := 62.0
const MARGIN := Vector2(98, 150)

var player: Player
var charge: int = 0
var uses: int = 0
var _pad: Control
var _icon: Texture2D = preload("res://assets/sprites/ui/icon_hud/icon_hud_ultimate.png")
var _ready_t: float = 0.0

func _ready() -> void:
	layer = 6
	_pad = Control.new()
	_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.draw.connect(_draw_button)
	add_child(_pad)

func cost() -> int:
	return mini(BASE_COST + uses * COST_STEP, MAX_COST)

func is_ready() -> bool:
	return charge >= cost()

func add_kill() -> void:
	if is_ready():
		return
	charge += 1
	if is_ready():
		_ready_t = 0.0
		AudioManager.play("ult_ready", -4.0)
	_pad.queue_redraw()

func restore(saved_charge: int, saved_uses: int) -> void:
	uses = clampi(saved_uses, 0, 99)
	charge = clampi(saved_charge, 0, cost())
	_pad.queue_redraw()

func damage() -> int:
	return int((55.0 + 13.0 * player.current_level) * player.weapon_manager._get_damage_mult())

func fire() -> bool:
	if not is_ready() or not is_instance_valid(player) or player.current_hp <= 0 or get_tree().paused:
		return false
	charge = 0
	uses += 1
	strike(player, RADIUS, damage())
	player.grant_safety(SAFE_SECONDS)
	AudioManager.play("ultimate", 0.0)
	Haptics.buzz(Haptics.LEVEL_UP_MS)
	_pad.queue_redraw()
	fired.emit()
	return true

## Hits everything within `radius` of `from` and shows the blast. Also what a
## picked-up bomb does.
static func strike(from: Node2D, radius: float, amount: int) -> void:
	var at := from.global_position
	BattleFx.blast(at, Color(0.55, 0.75, 1.0), radius * 0.9, 0.6)
	BattleFx.ring(at, Color(1.0, 0.68, 0.28), radius, 0.7, 14.0)
	BattleFx.burst(at, Color(1.0, 0.8, 0.5), 40, 420.0, 0.8)
	BattleFx.shake(14.0)
	for e in from.get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(e) and e.global_position.distance_to(at) <= radius:
			e.take_damage(amount)

func _center() -> Vector2:
	return _pad.size - MARGIN

func _process(delta: float) -> void:
	if is_ready():
		_ready_t += delta
		_pad.queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION):
		if event.position.distance_to(_center()) <= BUTTON_RADIUS * 1.25 and not get_tree().paused:
			# Taken even while charging, so a tap here never starts the joystick.
			fire()
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_SPACE:
		fire()

func _draw_button() -> void:
	var c := _center()
	var full := is_ready()
	var t: float = clampf(float(charge) / float(cost()), 0.0, 1.0)
	var r := BUTTON_RADIUS
	if full:
		var g := r * (2.5 + 0.25 * sin(_ready_t * 6.0))
		_pad.draw_texture_rect(BattleFx.glow_texture(), Rect2(c - Vector2.ONE * g, Vector2.ONE * g * 2.0), false, Color(1.0, 0.75, 0.35, 0.75))
	_pad.draw_circle(c, r, Color(0.05, 0.06, 0.12, 0.78), true, -1.0, true)
	var s := r * (1.55 if full else 1.4)
	_pad.draw_texture_rect(_icon, Rect2(c - Vector2.ONE * s * 0.5, Vector2.ONE * s), false, Color.WHITE if full else Color(0.42, 0.46, 0.6, 0.85))
	_pad.draw_arc(c, r, 0.0, TAU, 64, Color(0.35, 0.4, 0.55, 0.7), 5.0, true)
	if t > 0.0:
		_pad.draw_arc(c, r, -PI * 0.5, -PI * 0.5 + TAU * t, 64, Color(1.0, 0.8, 0.4) if full else Color(0.6, 0.78, 1.0), 6.0, true)
