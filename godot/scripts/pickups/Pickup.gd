class_name Pickup
extends Node2D

## Special drops: heart, magnet, bomb and treasure chest. The player walks over
## one to take it; GameRoot decides what it does.

signal collected(kind: String, pos: Vector2)

const DATA := {
	"heart": {"tex": "res://assets/sprites/ui/icon_reward/icon_reward_potion.png", "glow": Color(1.0, 0.25, 0.3), "size": 40.0},
	"magnet": {"tex": "res://assets/sprites/shop_magnet.png", "glow": Color(0.7, 0.35, 1.0), "size": 40.0},
	"bomb": {"tex": "res://assets/sprites/ui/icon_reward/icon_reward_bomb.png", "glow": Color(1.0, 0.55, 0.2), "size": 42.0},
	"chest": {"tex": "res://assets/sprites/pickup_chest.png", "glow": Color(1.0, 0.8, 0.3), "size": 66.0},
}
const TAKE_DISTANCE := 34.0

var kind: String = "heart"
var player: Node2D

var _sprite: Sprite2D
var _glow: Sprite2D
var _t: float = randf() * TAU

static func create(pickup_kind: String, for_player: Node2D) -> Pickup:
	var p := Pickup.new()
	p.kind = pickup_kind
	p.player = for_player
	return p

func _ready() -> void:
	add_to_group("pickups")
	var d: Dictionary = DATA[kind]
	var size: float = d["size"]
	var shadow := BattleFx.glow_sprite(Vector2(size, size * 0.4), Color(0, 0, 0, 0.6), false)
	shadow.position.y = size * 0.45
	add_child(shadow)
	_glow = BattleFx.glow_sprite(Vector2.ONE * size * 2.6, d["glow"])
	add_child(_glow)
	_sprite = Sprite2D.new()
	_sprite.texture = load(d["tex"])
	_sprite.scale = Vector2.ONE * SpriteArt.scale_for(_sprite.texture, size)
	add_child(_sprite)

func _process(delta: float) -> void:
	_t += delta * 3.0
	_sprite.position.y = -4.0 + sin(_t) * 4.0
	_glow.modulate.a = 0.55 + 0.25 * sin(_t * 1.7)
	if is_instance_valid(player) and global_position.distance_to(player.global_position) <= TAKE_DISTANCE:
		collected.emit(kind, global_position)
		queue_free()
