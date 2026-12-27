extends Node2D
class_name XPGem

@export var xp_value: int = 2

var _target_pos: Vector2 = Vector2.ZERO
var _attracted: bool = false
var _attract_speed: float = 150.0
var _home: Node2D = null

const SPRITE := preload("res://assets/sprites/pickup_xp.png")
const GLOW_COLOR := Color(0.2, 0.75, 1.0, 0.6)
const SPRITE_DISPLAY_PX := 30.0

var _vis: Sprite2D
var _glow: Node2D

func _ready() -> void:
	add_to_group("xp_gems")
	_build_visual()
	_start_idle_motion()

func _build_visual() -> void:
	_glow = BattleFx.glow_sprite(Vector2(64, 64), GLOW_COLOR)
	add_child(_glow)
	_vis = Sprite2D.new()
	_vis.texture = SPRITE
	# Bigger rewards look bigger.
	var s: float = SpriteArt.scale_for(SPRITE, SPRITE_DISPLAY_PX * (1.0 if xp_value < 10 else (1.25 if xp_value < 60 else 1.7)))
	_vis.scale = Vector2(s, s)
	add_child(_vis)

func _start_idle_motion() -> void:
	var t := create_tween()
	t.set_loops()
	t.tween_property(_vis, "position:y", -4.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_vis, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var g := create_tween()
	g.set_loops()
	g.tween_property(_glow, "modulate:a", 0.45, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	g.tween_property(_glow, "modulate:a", 1.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func attract(toward: Vector2) -> void:
	_attracted = true
	_target_pos = toward

func collect(p: Node) -> void:
	if p.has_method("add_xp"):
		p.add_xp(xp_value)
	AudioManager.play("pickup_xp", -8.0)
	queue_free()

# A magnet pickup calls everything on the field to the player.
func home_to(who: Node2D) -> void:
	_home = who

func _process(delta: float) -> void:
	if is_instance_valid(_home):
		attract(_home.global_position)
	if _attracted:
		# Picks up speed on the way in, so nothing trails behind a running player.
		_attract_speed = minf(_attract_speed + 900.0 * delta, 760.0)
		global_position = global_position.move_toward(_target_pos, _attract_speed * delta)
