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

@onready var hit_area: Area2D = $HitArea
@onready var visual_body: Polygon2D = $Visual.get_node_or_null("Body")
@onready var visual_sprite: Sprite2D = $Visual.get_node_or_null("Sprite")

func _ready() -> void:
	var d: Dictionary = Difficulty.get_data(GameData.difficulty)
	# Time-based escalation: enemies grow stronger as the run progresses.
	# 2026-06 난이도 리워크: 무기 복리 성장이 적 성장을 추월해 후반이
	# 자동사냥 수준으로 무력화되던 것을 계수 상향으로 보정.
	# At 3 min: ~2.02x HP, 1.24x speed, 1.60x damage, 1.42x XP reward.
	# At 5 min: ~2.70x HP, 1.40x speed, 2.00x damage, 1.70x XP reward.
	var minutes: float = max(GameData.run_elapsed, 0.0) / 60.0
	var hp_t: float = 1.0 + minutes * 0.34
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
	if is_instance_valid(visual_sprite):
		# On-screen width is 16px * body_size / 7 (the original Kenney stretch).
		var s: float = SpriteArt.scale_for(visual_sprite.texture, 16.0 * body_size / 7.0)
		visual_sprite.scale = Vector2(s, s)
		return
	if not is_instance_valid(visual_body):
		return
	visual_body.color = body_color
	var pts := PackedVector2Array()
	for i in range(8):
		var a := float(i) * TAU / 8.0
		pts.append(Vector2(cos(a) * body_size, sin(a) * body_size))
	visual_body.polygon = pts

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		velocity = Vector2.ZERO
		return
	_update_velocity(delta)
	move_and_slide()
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
				visual_sprite.modulate = Color.WHITE
			elif is_instance_valid(visual_body):
				visual_body.color = body_color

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
	current_hp -= amount
	_flash_timer = 0.12
	if is_instance_valid(visual_sprite):
		visual_sprite.modulate = Color(3.0, 3.0, 3.0)
	elif is_instance_valid(visual_body):
		visual_body.color = Color.WHITE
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
	var burst := DeathBurst.new()
	burst.global_position = global_position
	burst.burst_color = body_color
	burst.particle_count = int(8 + body_size * 0.3)
	burst.spread = body_size * 6.0
	burst.lifetime = 0.45
	get_tree().current_scene.add_child(burst)

func _on_hit_area_body_entered(body: Node) -> void:
	if body.has_method("apply_damage"):
		body.apply_damage(contact_damage)
