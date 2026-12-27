class_name MoonBurst
extends Node2D

## The player's one big strike, worked by movement alone. Every kill charges the
## moon. A full moon draws a ring around the player; when enough enemies are
## inside it (or the player is badly hurt with any enemy in it) the moon breaks:
## heavy damage and a push to everything on screen, and a moment of safety.
## So the skill is to lead a crowd in before it goes off.

signal fired

const BASE_COST := 40
const COST_STEP := 15
const MAX_COST := 130
const RADIUS := 560.0
const TRIGGER_RADIUS := 170.0
const TRIGGER_CROWD := 8
const TRIGGER_HP := 0.35
const CHECK_INTERVAL := 0.12
const SAFE_SECONDS := 1.2

var player: Player
var charge: int = 0
var uses: int = 0
## Shown in the HUD. GameRoot places it.
var gauge: Control
var _icon: Texture2D = preload("res://assets/sprites/ui/icon_hud/icon_hud_ultimate.png")
var _t: float = 0.0
var _check: float = 0.0

func _init() -> void:
	gauge = Control.new()
	gauge.custom_minimum_size = Vector2(76, 76)
	gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge.draw.connect(_draw_gauge)

func _ready() -> void:
	material = BattleFx.add_material()
	z_index = -1

func cost() -> int:
	return mini(BASE_COST + uses * COST_STEP, MAX_COST)

func is_ready() -> bool:
	return charge >= cost()

func add_kill() -> void:
	if is_ready():
		return
	charge += 1
	if is_ready():
		AudioManager.play("ult_ready", -4.0)
	gauge.queue_redraw()

func restore(saved_charge: int, saved_uses: int) -> void:
	uses = clampi(saved_uses, 0, 99)
	charge = clampi(saved_charge, 0, cost())
	gauge.queue_redraw()

func damage() -> int:
	return int((55.0 + 13.0 * player.current_level) * player.weapon_manager._get_damage_mult())

func fire() -> void:
	charge = 0
	uses += 1
	strike(player, RADIUS, damage())
	player.grant_safety(SAFE_SECONDS)
	AudioManager.play("ultimate", 0.0)
	Haptics.buzz(Haptics.LEVEL_UP_MS)
	gauge.queue_redraw()
	queue_redraw()
	fired.emit()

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

func _process(delta: float) -> void:
	if not is_ready() or player.current_hp <= 0:
		return
	_t += delta
	queue_redraw()
	gauge.queue_redraw()
	_check -= delta
	if _check > 0.0:
		return
	_check = CHECK_INTERVAL
	var inside := 0
	for e in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(e) and e.global_position.distance_to(player.global_position) <= TRIGGER_RADIUS:
			inside += 1
	if inside >= TRIGGER_CROWD or (inside > 0 and float(player.current_hp) <= player.max_hp * TRIGGER_HP):
		fire()

func _draw() -> void:
	if not is_ready():
		return
	var a := 0.5 + 0.2 * sin(_t * 5.0)
	draw_arc(Vector2.ZERO, TRIGGER_RADIUS, 0.0, TAU, 96, Color(1.0, 0.78, 0.42, a * 0.45), 2.0, true)
	for i in range(3):
		var from := _t * 0.9 + TAU * i / 3.0
		draw_arc(Vector2.ZERO, TRIGGER_RADIUS, from, from + 0.9, 24, Color(1.0, 0.82, 0.5, a), 4.0, true)

func _draw_gauge() -> void:
	var c := gauge.size * 0.5
	var r := minf(c.x, c.y) - 4.0
	var full := is_ready()
	if full:
		var g := r * (2.2 + 0.25 * sin(_t * 6.0))
		gauge.draw_texture_rect(BattleFx.glow_texture(), Rect2(c - Vector2.ONE * g, Vector2.ONE * g * 2.0), false, Color(1.0, 0.75, 0.35, 0.7))
	gauge.draw_circle(c, r, Color(0.05, 0.06, 0.12, 0.8), true, -1.0, true)
	var s := r * 1.6
	gauge.draw_texture_rect(_icon, Rect2(c - Vector2.ONE * s * 0.5, Vector2.ONE * s), false, Color.WHITE if full else Color(0.5, 0.54, 0.68, 0.9))
	gauge.draw_arc(c, r, 0.0, TAU, 48, Color(0.35, 0.4, 0.55, 0.7), 4.0, true)
	var t: float = clampf(float(charge) / float(cost()), 0.0, 1.0)
	if t > 0.0:
		gauge.draw_arc(c, r, -PI * 0.5, -PI * 0.5 + TAU * t, 48, Color(1.0, 0.8, 0.4) if full else Color(0.6, 0.78, 1.0), 5.0, true)
