extends CharacterBody2D
class_name Player

signal hp_changed(current: int, max_val: int)
signal died
signal xp_changed(current: int, needed: int)
signal leveled_up(level: int)
signal gold_changed(total: int)
signal kill_count_changed(count: int)

@export var move_speed: float = 160.0
@export var max_hp: int = 100
# 2026-06 난이도 리워크: 0.5초 i-frame은 후반 스폰 간격(0.5초)과 맞물려
# 군집 접촉 피해를 사실상 절반으로 깎아줬다. 0.35초로 단축.
@export var invincible_duration: float = 0.35

const SPRITE_DISPLAY_PX := 54.0

var current_hp: int
var xp_radius: float = 80.0
# Character signature passives (SoulEcho specifically) stamp a transient
# bonus here. _handle_pickups adds it to the base xp_radius so the magnet
# pull respects both shop-bought magnet_charm and conditional passives.
var passive_xp_radius_bonus: float = 0.0
var current_xp: int = 0
var current_level: int = 1
var kill_count: int = 0
var session_gold: int = 0
var _invincible_timer: float = 0.0
# Signature passive node (null for characters without one). GameRoot/RunPersist
# read it to save and restore the passive's mid-run state.
var character_passive: CharacterPassive = null

@onready var weapon_manager: WeaponManager = $WeaponManager
var aura: Sprite2D
@onready var sprite_visual: Sprite2D = $Visual/Sprite
@onready var aim_visual: Polygon2D = $Visual/Aim

var _sprite_scale: float = 1.0
var _sprite_y: float = 0.0
var _step_t: float = 0.0
var _facing: float = 1.0
var _hurt_t: float = 0.0
var _hp_bar: Node2D

func _ready() -> void:
	var ch: Dictionary = Characters.get_data(GameData.selected_character)
	max_hp = int(ch["max_hp"]) + GameData.get_hp_bonus()
	move_speed = float(ch["move_speed"]) + GameData.get_speed_bonus()
	xp_radius = float(ch["xp_radius"]) + GameData.get_magnet_bonus()
	weapon_manager._init_damage_mult = float(ch["damage_mult"]) * GameData.get_damage_multiplier()
	weapon_manager._init_cooldown_mult = float(ch["cooldown_mult"]) * GameData.get_cooldown_multiplier()
	current_hp = max_hp
	hp_changed.emit(current_hp, max_hp)
	xp_changed.emit(0, get_xp_needed())
	if sprite_visual and ch.has("sprite"):
		var tex: Texture2D = load(String(ch["sprite"]))
		if tex:
			sprite_visual.texture = tex
			_sprite_scale = SpriteArt.scale_for(tex, SPRITE_DISPLAY_PX)
			_sprite_y = 18.0 - tex.get_height() * _sprite_scale * 0.5
	var aura_c: Color = ch["color"]
	aura = BattleFx.glow_sprite(Vector2(260, 260), Color(aura_c.r, aura_c.g, aura_c.b, 0.3).lerp(Color(1.0, 0.75, 0.45, 0.3), 0.45))
	$Visual.add_child(aura)
	$Visual.move_child(aura, 0)
	var shadow := BattleFx.glow_sprite(Vector2(54, 22), Color(0, 0, 0, 0.75), false)
	shadow.position.y = 18.0
	$Visual.add_child(shadow)
	$Visual.move_child(shadow, 1)
	_hp_bar = Node2D.new()
	_hp_bar.position = Vector2(0, 28)
	_hp_bar.draw.connect(_draw_hp_bar)
	add_child(_hp_bar)
	hp_changed.connect(func(_c: int, _m: int) -> void: _hp_bar.queue_redraw())
	var w := _create_starting_weapon(ch["starting_weapon"])
	if w:
		weapon_manager.add_weapon(w)
	# Signature passive — instantiated AFTER the starting weapon so EmberRenewal
	# can connect to weapon_manager.weapon_fired in time for the first shot.
	var passive_id: String = String(ch.get("passive_id", ""))
	if not passive_id.is_empty():
		var passive_node := _create_passive(passive_id)
		if passive_node:
			add_child(passive_node)
			passive_node.setup(self)
			character_passive = passive_node

func _create_starting_weapon(weapon_name: String) -> WeaponBase:
	match weapon_name:
		"Moon Dagger":  return MoonDagger.new()
		"Spirit Orb":   return SpiritOrb.new()
		"Fire Wisp":    return FireWisp.new()
		"Thorn Ring":   return ThornRing.new()
		"Star Needle":  return StarNeedle.new()
	return MoonDagger.new()

func _create_passive(id: String) -> CharacterPassive:
	match id:
		"blade_dance":   return BladeDance.new()
		"soul_echo":     return SoulEcho.new()
		"flee_reload":   return FleeAndReload.new()
		"reckless_fury": return RecklessFury.new()
		"ember_renewal": return EmberRenewal.new()
	return null

func _physics_process(delta: float) -> void:
	if current_hp <= 0:
		# Downed: no movement and no pickups during the half-second before the
		# result panel — an XP gem collected here would open the level-up cards
		# underneath it. revive() puts HP back above 0 and this resumes.
		velocity = Vector2.ZERO
		return
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input.is_zero_approx():
		input = TouchInput.move_vector
	if input.length() > 1.0:
		input = input.normalized()
	velocity = input * move_speed
	move_and_slide()
	if _invincible_timer > 0.0:
		_invincible_timer = maxf(_invincible_timer - delta, 0.0)
	_handle_pickups()
	_update_visuals(delta)

func _update_visuals(delta: float) -> void:
	aura.modulate.a = 0.3 + 0.06 * sin(Time.get_ticks_msec() / 400.0)
	_animate(delta)
	if aim_visual:
		var nearest := _find_nearest_enemy()
		if is_instance_valid(nearest):
			aim_visual.visible = true
			var dir: Vector2 = global_position.direction_to(nearest.global_position)
			aim_visual.rotation = dir.angle()
			aim_visual.position = dir * 40.0
		else:
			aim_visual.visible = false

# Walks with a bob and a lean, breathes when still, turns toward its movement and
# blinks while it cannot be hurt.
func _animate(delta: float) -> void:
	if not is_instance_valid(sprite_visual):
		return
	var moving: bool = velocity.length() > 8.0
	_step_t += delta * (11.0 if moving else 2.4)
	if absf(velocity.x) > 8.0:
		_facing = signf(velocity.x)
	var hop: float = absf(sin(_step_t)) if moving else 0.0
	var squash: float = 1.0 + (0.5 - hop) * 0.06 if moving else 1.0 + 0.015 * sin(_step_t)
	sprite_visual.position.y = _sprite_y - hop * 5.0
	sprite_visual.rotation = sin(_step_t) * 0.05 if moving else 0.0
	sprite_visual.scale = Vector2(_facing * _sprite_scale * squash, _sprite_scale / squash)
	_hurt_t = maxf(_hurt_t - delta, 0.0)
	sprite_visual.modulate = Color(2.2, 0.5, 0.5) if _hurt_t > 0.0 else Color(1.55, 1.5, 1.45)
	sprite_visual.modulate.a = 0.55 if _invincible_timer > 0.0 and int(_invincible_timer * 14.0) % 2 == 0 else 1.0

func _draw_hp_bar() -> void:
	if current_hp >= max_hp or current_hp <= 0:
		return
	var t: float = float(current_hp) / float(max_hp)
	_hp_bar.draw_rect(Rect2(-23, -1, 46, 7), Color(0.03, 0.03, 0.07, 0.85))
	_hp_bar.draw_rect(Rect2(-22, 0, 44.0 * t, 5), Color(0.95, 0.3, 0.3).lerp(Color(0.4, 0.88, 0.45), clampf((t - 0.25) * 2.0, 0.0, 1.0)))

func heal(ratio: float) -> void:
	var amount: int = mini(maxi(int(max_hp * ratio), 1), max_hp - current_hp)
	current_hp += amount
	BattleFx.label(global_position, "+%d" % amount, Color(0.5, 1.0, 0.55))
	BattleFx.burst(global_position, Color(0.4, 1.0, 0.5), 12, 90.0, 0.6)
	hp_changed.emit(current_hp, max_hp)

## No damage for `seconds`, on top of whatever safety is already running.
func grant_safety(seconds: float) -> void:
	_invincible_timer = maxf(_invincible_timer, seconds)

func _find_nearest_enemy() -> Node2D:
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest: Node2D = null
	var nd: float = INF
	for e in enemies:
		if not is_instance_valid(e):
			continue
		var d: float = global_position.distance_squared_to(e.global_position)
		if d < nd:
			nd = d
			nearest = e
	return nearest

func _handle_pickups() -> void:
	var effective_radius: float = xp_radius + passive_xp_radius_bonus
	for gem in get_tree().get_nodes_in_group("xp_gems"):
		if not is_instance_valid(gem):
			continue
		var dist := global_position.distance_to(gem.global_position)
		if dist <= effective_radius and gem.has_method("attract"):
			gem.attract(global_position)
		if dist <= 22.0 and gem.has_method("collect"):
			gem.collect(self)

	for coin in get_tree().get_nodes_in_group("gold_coins"):
		if not is_instance_valid(coin):
			continue
		var dist := global_position.distance_to(coin.global_position)
		if dist <= effective_radius and coin.has_method("attract"):
			coin.attract(global_position)
		if dist <= 22.0 and coin.has_method("collect"):
			coin.collect(self)

func apply_damage(amount: int) -> void:
	if _invincible_timer > 0.0 or current_hp <= 0:
		return
	current_hp = maxi(current_hp - amount, 0)
	_invincible_timer = invincible_duration
	_hurt_t = 0.14
	BattleFx.shake(7.0)
	BattleFx.burst(global_position, Color(1.0, 0.25, 0.25), 8, 130.0, 0.35)
	AudioManager.play("damage", -4.0)
	Haptics.buzz(Haptics.HIT_MS)
	hp_changed.emit(current_hp, max_hp)
	if current_hp <= 0:
		died.emit()

# Called by GameRoot after a rewarded-ad revive grant. Heals to half max
# and grants a longer-than-normal invincibility window so the player can
# re-orient before re-engaging.
func revive(hp_ratio: float = 0.5, invincibility_seconds: float = 3.0) -> void:
	current_hp = maxi(int(float(max_hp) * hp_ratio), 1)
	_invincible_timer = invincibility_seconds
	hp_changed.emit(current_hp, max_hp)

func add_xp(amount: int) -> void:
	current_xp += amount
	var needed := get_xp_needed()
	while current_xp >= needed:
		current_xp -= needed
		current_level += 1
		needed = get_xp_needed()
		leveled_up.emit(current_level)
	xp_changed.emit(current_xp, get_xp_needed())

func add_gold(amount: int) -> void:
	session_gold += amount
	gold_changed.emit(session_gold)

func add_kill() -> void:
	kill_count += 1
	kill_count_changed.emit(kill_count)

func get_xp_needed() -> int:
	# Levels come fast while the build takes shape, then slow down so that the
	# last minutes are about the fight and not about cards.
	return 5 + current_level * 4 + int(0.4 * pow(maxi(current_level - 6, 0), 2.0))
