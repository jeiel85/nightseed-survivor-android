extends CharacterBody2D
class_name EnemyBase

signal died(xp: int, gold: int, pos: Vector2)

@export var move_speed: float = 70.0
@export var contact_damage: int = 8
@export var max_hp: int = 12
@export var xp_reward: int = 2
@export var gold_drop_chance: float = 0.05
@export var gold_drop_amount: int = 1
@export var body_color: Color = Color(0.9, 0.2, 0.2, 1.0)
@export var body_size: float = 12.0
# 보스/미니보스처럼 재배치(EnemySpawner의 circle-kiting 차단 스윕)에서
# 제외해야 하는 적은 씬에서 true로 설정한다.
@export var recycle_exempt: bool = false

var current_hp: int
var target: Node2D
var _flash_timer: float = 0.0
# Pushed back by hits; fades within a few frames.
var _knock: Vector2 = Vector2.ZERO
var _step_t: float = randf() * TAU
var _sprite_scale: float = 1.0
var _sprite_y: float = 0.0

## How much wider than its body the painted figure is drawn.
const ART_SCALE := 1.45
## Lifts the painted figures off the dark ground.
const FIGURE_TINT := Color(1.3, 1.3, 1.36)
const CRIT_CHANCE := 0.08
const CRIT_MULT := 2
const KNOCK_SPEED := 130.0

@onready var hit_area: Area2D = $HitArea
@onready var visual_sprite: Sprite2D = $Visual.get_node_or_null("Sprite")

func _ready() -> void:
	var d: Dictionary = Difficulty.get_data(GameData.difficulty)
	# Time-based escalation: enemies grow stronger as the run progresses.
	# 2026-06 난이도 리워크: 무기 복리 성장이 적 성장을 추월해 후반이
	# 자동사냥 수준으로 무력화되던 것을 계수 상향으로 보정.
	# HP rises faster than linear: evolved weapons do too.
	# At 3 min: ~2.29x HP, 1.24x speed, 1.60x damage, 1.42x XP reward.
	# At 5 min: ~3.45x HP, 1.40x speed, 2.00x damage, 1.70x XP reward.
	var minutes: float = max(GameData.run_elapsed, 0.0) / 60.0
	var hp_t: float = 1.0 + minutes * 0.34 + minutes * minutes * 0.03
	var spd_t: float = 1.0 + minutes * 0.08
	var dmg_t: float = 1.0 + minutes * 0.20
	var xp_t: float = 1.0 + minutes * 0.14
	max_hp = int(max_hp * float(d["hp_mult"]) * hp_t)
	contact_damage = int(contact_damage * float(d["dmg_mult"]) * dmg_t)
	xp_reward = int(xp_reward * float(d["reward_mult"]) * xp_t)
	move_speed = move_speed * spd_t
	current_hp = max_hp
	add_to_group("enemies")
	hit_area.body_entered.connect(_on_hit_area_body_entered)
	_update_visual()

func _update_visual() -> void:
	if not is_instance_valid(visual_sprite):
		return
	var width: float = 16.0 * body_size / 7.0 * ART_SCALE
	# Wide, flat figures (bats) would look tiny if only their width counted.
	width *= clampf(sqrt(float(visual_sprite.texture.get_width()) / visual_sprite.texture.get_height()), 1.0, 1.4)
	_sprite_scale = SpriteArt.scale_for(visual_sprite.texture, width)
	visual_sprite.scale = Vector2(_sprite_scale, _sprite_scale)
	# Feet stay near the bottom of the body circle, so tall figures rise above it.
	var height: float = visual_sprite.texture.get_height() * _sprite_scale
	_sprite_y = body_size - height * 0.5
	visual_sprite.position.y = _sprite_y
	visual_sprite.modulate = FIGURE_TINT
	var shadow := BattleFx.glow_sprite(Vector2(width * 1.05, width * 0.42), Color(0, 0, 0, 0.6), false)
	shadow.position.y = body_size
	$Visual.add_child(shadow)
	$Visual.move_child(shadow, 0)

# A hopping gait and a lean, faster for faster enemies.
func _animate(delta: float) -> void:
	if not is_instance_valid(visual_sprite):
		return
	_step_t += delta * (5.0 + move_speed * 0.05)
	var hop: float = absf(sin(_step_t))
	visual_sprite.position.y = _sprite_y - hop * body_size * 0.22
	visual_sprite.rotation = sin(_step_t) * 0.06
	var facing: float = -1.0 if velocity.x < -4.0 else (1.0 if velocity.x > 4.0 else signf(visual_sprite.scale.x))
	var squash: float = 1.0 + (0.5 - hop) * 0.07
	visual_sprite.scale = Vector2(facing * _sprite_scale * squash, _sprite_scale / squash)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		velocity = Vector2.ZERO
		return
	_update_velocity(delta)
	velocity += _knock
	move_and_slide()
	velocity -= _knock
	_knock = _knock.lerp(Vector2.ZERO, minf(delta * 9.0, 1.0))
	_animate(delta)
	_update_flash(delta)

# Override in subclasses for custom behavior (dash, kite, etc.).
# Default: walk straight at the player.
func _update_velocity(_delta: float) -> void:
	var dir := global_position.direction_to(target.global_position)
	velocity = dir * move_speed

func _update_flash(delta: float) -> void:
	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			if is_instance_valid(visual_sprite):
				visual_sprite.modulate = FIGURE_TINT

func set_target(t: Node2D) -> void:
	target = t

# Set when the killing blow lands. queue_free() only removes the node at the
# end of the frame, so a second hit in the same frame (two projectiles, an orb
# plus an explosion) used to run _die() again: double XP/gold/kill count, and
# a Splitter spawned its offspring twice.
var _dead: bool = false

func take_damage(amount: int) -> void:
	if _dead:
		return
	var critical: bool = randf() < CRIT_CHANCE
	if critical:
		amount *= CRIT_MULT
	current_hp -= amount
	BattleFx.number(global_position - Vector2(0, body_size), amount, critical)
	if not recycle_exempt and is_instance_valid(target):
		_knock = target.global_position.direction_to(global_position) * KNOCK_SPEED * (1.6 if critical else 1.0)
	_flash_timer = 0.12
	if is_instance_valid(visual_sprite):
		visual_sprite.modulate = Color(3.0, 3.0, 3.0)
	if current_hp <= 0:
		_dead = true
		_die()

func _die() -> void:
	var gold_drop: int = gold_drop_amount if randf() < gold_drop_chance else 0
	_spawn_death_burst()
	AudioManager.play("kill", -14.0)
	died.emit(xp_reward, gold_drop, global_position)
	queue_free()

func _spawn_death_burst() -> void:
	BattleFx.burst(global_position, body_color.lightened(0.15), int(5 + body_size * 0.35), 60.0 + body_size * 5.0)
	BattleFx.ring(global_position, body_color, body_size * 1.8, 0.25, 3.0)

func _on_hit_area_body_entered(body: Node) -> void:
	if body.has_method("apply_damage"):
		body.apply_damage(contact_damage)
