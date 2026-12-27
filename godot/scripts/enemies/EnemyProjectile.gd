extends Area2D
class_name EnemyProjectile

## Projectile fired by enemies (e.g., Caster). Damages the player on contact.

const PROJ_TEX := preload("res://assets/sprites/proj_enemy.png")
const SPRITE_DISPLAY_PX := 34.0

@export var damage: int = 8
@export var speed: float = 240.0
@export var lifetime: float = 4.5
@export var radius: float = 6.0
@export var color: Color = Color(1.0, 0.4, 0.95, 1.0)

var _direction: Vector2 = Vector2.RIGHT
var _alive: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1  # Player layer
	body_entered.connect(_on_body_entered)
	add_child(BattleFx.glow_sprite(Vector2(60, 60), Color(color.r, color.g, color.b, 0.5)))
	var sprite := Sprite2D.new()
	sprite.texture = PROJ_TEX
	var s: float = SpriteArt.scale_for(PROJ_TEX, SPRITE_DISPLAY_PX)
	sprite.scale = Vector2(s, s)
	add_child(sprite)
	# Collision
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)

func launch(dir: Vector2, dmg: int, spd: float) -> void:
	_direction = dir.normalized()
	damage = dmg
	speed = spd

func _physics_process(delta: float) -> void:
	_alive += delta
	if _alive >= lifetime:
		queue_free()
		return
	global_position += _direction * speed * delta

func _on_body_entered(body: Node) -> void:
	if body.has_method("apply_damage"):
		body.apply_damage(damage)
		queue_free()
