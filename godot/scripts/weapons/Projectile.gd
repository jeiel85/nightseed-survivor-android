extends Area2D
class_name Projectile

@export var speed: float = 350.0
@export var damage: int = 15
@export var max_lifetime: float = 2.0
@export var pierce_count: int = 1

var direction: Vector2 = Vector2.RIGHT
var lifetime: float = 0.0
var hit_enemies: Array = []
var _trail_points: Array = []

@onready var _trail: Line2D = get_node_or_null("Trail")
@onready var _sprite: Sprite2D = get_node_or_null("Sprite")

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if _trail:
		_trail.top_level = true
		_trail.material = BattleFx.add_material()
		_trail.width_curve = _taper()
		_trail.global_position = Vector2.ZERO

func launch(dir: Vector2, dmg: int, spd: float = 350.0, lifetime_max: float = 2.0, pierce: int = 1) -> void:
	direction = dir.normalized()
	damage = dmg
	speed = spd
	max_lifetime = lifetime_max
	pierce_count = pierce
	rotation = direction.angle()

# display_px is the on-screen length along the flight direction. Redrawn
# projectile textures point right (+X), since launch() rotates the node.
func set_visual(texture: Texture2D, trail_color: Color = Color(0.95, 0.95, 0.5, 0.5), display_px: float = 22.4) -> void:
	if _sprite:
		_sprite.texture = texture
		var s: float = SpriteArt.scale_for(texture, display_px)
		_sprite.scale = Vector2(s, s)
	if _trail:
		_trail.default_color = trail_color
		_trail.width = display_px * 0.42

static var _taper_curve: Curve

# Trails thin out toward the tail.
static func _taper() -> Curve:
	if _taper_curve == null:
		_taper_curve = Curve.new()
		_taper_curve.add_point(Vector2(0.0, 0.0))
		_taper_curve.add_point(Vector2(1.0, 1.0))
	return _taper_curve

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime += delta
	_update_trail()
	if lifetime >= max_lifetime:
		queue_free()

func _update_trail() -> void:
	if _trail == null:
		return
	_trail_points.append(global_position)
	if _trail_points.size() > 8:
		_trail_points.pop_front()
	var pa := PackedVector2Array()
	for p in _trail_points:
		pa.append(p)
	_trail.points = pa

func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("enemies"):
		return
	if body in hit_enemies:
		return
	hit_enemies.append(body)
	if body.has_method("take_damage"):
		body.take_damage(damage)
		BattleFx.burst(global_position, _trail.default_color if _trail else Color.WHITE, 3, 90.0, 0.25)
	if hit_enemies.size() >= pierce_count:
		queue_free()
