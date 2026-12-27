extends EnemyBase

# Final boss. Picks up an "enraged" phase once HP drops below ENRAGE_HP_RATIO:
#   - Aura swells to a hot red
#   - Spikes spin faster
#   - Body sprite pulses
#   - Contact damage and move speed scale up by a fixed multiplier
#   - Periodically emits a radial spread of slow projectiles so the last
#     30s feels like a real climax rather than a softer enemy with more HP.
# Per COMMERCIALIZATION_ANALYSIS.md §5.3: "the final boss should be a
# 30-second goal, not decoration."

const ENEMY_PROJECTILE_SCENE := preload("res://scenes/enemies/EnemyProjectile.tscn")
const ENRAGE_HP_RATIO: float = 0.30
const ENRAGE_DAMAGE_MULT: float = 1.45
const ENRAGE_SPEED_MULT: float = 1.35
const SPREAD_INTERVAL: float = 3.2
const SPREAD_PROJECTILE_DAMAGE: int = 14
const SPREAD_PROJECTILE_SPEED: float = 200.0
const SPREAD_PROJECTILE_COUNT: int = 8

var aura: Sprite2D
@onready var visual_root: Node2D = $Visual if has_node("Visual") else null

var _enraged: bool = false
var _spread_timer: float = 0.0
var _enrage_pulse_t: float = 0.0

func _ready() -> void:
	super()
	aura = BattleFx.glow_sprite(Vector2(260, 260), Color(0.6, 0.2, 1.0, 0.55))
	$Visual.add_child(aura)
	$Visual.move_child(aura, 0)

func _process(_delta: float) -> void:
	if is_instance_valid(aura):
		var t: float = float(Time.get_ticks_msec()) / 1000.0
		var amp: float = 0.14 if _enraged else 0.07
		var rate: float = 3.4 if _enraged else 1.6
		var s: float = 1.0 + amp * sin(t * rate)
		aura.scale = Vector2(s, s) * 260.0 / 96.0

func _physics_process(delta: float) -> void:
	super(delta)
	if not _enraged and float(current_hp) / float(max(max_hp, 1)) <= ENRAGE_HP_RATIO:
		_enter_enrage()
	if _enraged:
		_tick_enrage(delta)

func _enter_enrage() -> void:
	_enraged = true
	contact_damage = int(contact_damage * ENRAGE_DAMAGE_MULT)
	move_speed = move_speed * ENRAGE_SPEED_MULT
	if is_instance_valid(aura):
		aura.modulate = Color(1.0, 0.25, 0.20, 0.75)
	# Brief red flash on the boss body so the threshold reads as an event.
	if is_instance_valid(visual_sprite):
		visual_sprite.modulate = Color(2.4, 0.6, 0.6)
		var tw := visual_sprite.create_tween()
		tw.tween_property(visual_sprite, "modulate", Color.WHITE, 0.5)
	# Outward warning ring at the transition moment.
	BattleFx.burst(global_position, Color(1.0, 0.35, 0.30), 26, 220.0, 0.7)
	BattleFx.ring(global_position, Color(1.0, 0.35, 0.30), 240.0, 0.6, 9.0)
	BattleFx.shake(12.0)
	AudioManager.play("boss_appear", 0.0)
	# Stagger the first spread shot so the rage entrance isn't immediately
	# followed by a wall of bullets.
	_spread_timer = SPREAD_INTERVAL * 0.6

func _tick_enrage(delta: float) -> void:
	_enrage_pulse_t += delta * 6.0
	if is_instance_valid(visual_root):
		var s: float = 1.0 + 0.04 * sin(_enrage_pulse_t)
		visual_root.scale = Vector2(s, s)
	_spread_timer -= delta
	if _spread_timer <= 0.0:
		_spread_timer = SPREAD_INTERVAL
		_fire_radial_spread()

func _fire_radial_spread() -> void:
	var n: int = SPREAD_PROJECTILE_COUNT
	var phase: float = randf() * TAU / float(n)
	for i in range(n):
		var dir := Vector2.RIGHT.rotated(phase + float(i) * TAU / float(n))
		var proj := ENEMY_PROJECTILE_SCENE.instantiate() as EnemyProjectile
		get_tree().current_scene.add_child(proj)
		proj.global_position = global_position
		proj.launch(dir, SPREAD_PROJECTILE_DAMAGE, SPREAD_PROJECTILE_SPEED)

func _spawn_death_burst() -> void:
	for i in range(4):
		var at := global_position + Vector2(randf_range(-40, 40), randf_range(-50, 30))
		BattleFx.blast(at, Color(0.75, 0.35, 1.0), 120.0, 0.5 + 0.12 * i)
		BattleFx.burst(at, body_color.lightened(0.3), 18, 260.0, 0.9)
	BattleFx.ring(global_position, Color(1.0, 0.85, 0.5), 420.0, 0.9, 12.0)
	BattleFx.shake(20.0)
