extends Node2D
class_name BackgroundTiler

## Painted ground for the survival arena.
##
## One seamless painting per stage is repeated, then broken up with large patches
## of shade and light, drifting motes and landmarks (rocks and torches) at
## positions fixed by a hash, so the player can navigate by them.
##
## Redraws only when the target has moved REDRAW_THRESHOLD; between redraws the
## canvas item is cached.

@export var follow_target_path: NodePath
@export var decor_rock_texture: Texture2D
@export var decor_torch_texture: Texture2D

const GROUND_PATH := "res://assets/sprites/ground_%s.webp"
const DEFAULT_GROUND := "forest"
const REDRAW_THRESHOLD: float = 500.0
const DRAW_HALF: float = 1500.0
const GROUND_PX: float = 560.0
const PATCH_PX: float = 430.0
const DECOR_CHUNK_PX: float = 420.0
const HASH_X: int = 73856093
const HASH_Y: int = 19349663
# The ground stays darker than the figures standing on it.
const GROUND_TINT := Color(0.72, 0.72, 0.78)

var _ground: Texture2D
var _mote_color := Color(0.80, 0.95, 1.0)
var _glow_color := Color(1.0, 0.65, 0.30)
var _target: Node2D
var _drawn_center: Vector2 = Vector2(INF, INF)
var _light: Node2D

func _ready() -> void:
	z_index = -5
	if not follow_target_path.is_empty():
		_target = get_node_or_null(follow_target_path)
	if _ground == null:
		_ground = load(GROUND_PATH % DEFAULT_GROUND)
	_light = _Light.new()
	_light.tiler = self
	_light.material = BattleFx.add_material()
	add_child(_light)

## GameRoot calls this once with the active stage's "bg" block from stages.json.
func apply_tone(tone: Dictionary) -> void:
	var path: String = GROUND_PATH % String(tone.get("ground", DEFAULT_GROUND))
	if ResourceLoader.exists(path):
		_ground = load(path)
	_mote_color = _to_color(tone.get("firefly"), _mote_color)
	_glow_color = _to_color(tone.get("torch_glow"), _glow_color)
	_drawn_center = Vector2(INF, INF)
	queue_redraw()

func _to_color(value, fallback: Color) -> Color:
	if not (value is Array) or value.size() < 3:
		return fallback
	return Color(float(value[0]), float(value[1]), float(value[2]))

func _process(_delta: float) -> void:
	if not is_instance_valid(_target):
		return
	if _target.global_position.distance_to(_drawn_center) > REDRAW_THRESHOLD:
		_drawn_center = _target.global_position
		queue_redraw()
		_light.queue_redraw()

func _rng(ix: int, iy: int, salt: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = ((ix * HASH_X) ^ (iy * HASH_Y) ^ (salt * 982451653)) & 0x7FFFFFFF
	return rng

# Calls `fn(origin, rng)` for every `cell`-sized cell in the drawn area.
func _each_cell(cell: float, salt: int, fn: Callable) -> void:
	var center: Vector2 = _drawn_center if _drawn_center.x != INF else Vector2.ZERO
	var from := ((center - Vector2.ONE * DRAW_HALF) / cell).floor()
	var to := ((center + Vector2.ONE * DRAW_HALF) / cell).floor()
	for ix in range(int(from.x), int(to.x) + 1):
		for iy in range(int(from.y), int(to.y) + 1):
			fn.call(Vector2(ix, iy) * cell, _rng(ix, iy, salt))

func _draw() -> void:
	_each_cell(GROUND_PX, 1, func(at: Vector2, _r: RandomNumberGenerator) -> void:
		draw_texture_rect(_ground, Rect2(at, Vector2.ONE * GROUND_PX), false, GROUND_TINT))
	var glow := BattleFx.glow_texture()
	_each_cell(PATCH_PX, 3, func(at: Vector2, r: RandomNumberGenerator) -> void:
		var size := Vector2(r.randf_range(420.0, 900.0), r.randf_range(320.0, 700.0))
		var pos := at + Vector2(r.randf(), r.randf()) * PATCH_PX
		draw_texture_rect(glow, Rect2(pos - size * 0.5, size), false, Color(0, 0, 0.03, r.randf_range(0.15, 0.55))))
	_each_cell(DECOR_CHUNK_PX, 19, func(at: Vector2, r: RandomNumberGenerator) -> void:
		var spot := _decor(at, r)
		if spot.is_empty():
			return
		var tex: Texture2D = decor_torch_texture if spot["torch"] else decor_rock_texture
		var size: float = spot["size"]
		var pos: Vector2 = spot["pos"]
		draw_texture_rect(glow, Rect2(pos + Vector2(-size * 0.55, size * 0.18), Vector2(size * 1.1, size * 0.45)), false, Color(0, 0, 0, 0.75))
		draw_texture_rect(tex, Rect2(pos - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(0.85, 0.85, 0.92)))

# What stands in a landmark cell; shared by the picture and its light.
func _decor(at: Vector2, r: RandomNumberGenerator) -> Dictionary:
	if r.randf() > 0.55:
		return {}
	var torch: bool = r.randf() < 0.4
	return {
		"torch": torch,
		"size": r.randf_range(74.0, 92.0) if torch else r.randf_range(58.0, 104.0),
		"pos": at + Vector2(r.randf_range(0.15, 0.85), r.randf_range(0.15, 0.85)) * DECOR_CHUNK_PX,
	}

class _Light extends Node2D:
	var tiler: BackgroundTiler

	func _draw() -> void:
		var glow := BattleFx.glow_texture()
		var mote: Color = tiler._mote_color
		var warm: Color = tiler._glow_color
		tiler._each_cell(PATCH_PX, 7, func(at: Vector2, r: RandomNumberGenerator) -> void:
			for _i in range(r.randi_range(1, 4)):
				var pos := at + Vector2(r.randf(), r.randf()) * PATCH_PX
				var s := r.randf_range(8.0, 26.0)
				draw_texture_rect(glow, Rect2(pos - Vector2.ONE * s * 0.5, Vector2.ONE * s), false, Color(mote.r, mote.g, mote.b, r.randf_range(0.25, 0.7))))
		tiler._each_cell(DECOR_CHUNK_PX, 19, func(at: Vector2, r: RandomNumberGenerator) -> void:
			var spot := tiler._decor(at, r)
			if spot.is_empty() or not spot["torch"]:
				return
			var pos: Vector2 = spot["pos"] - Vector2(0, spot["size"] * 0.25)
			draw_texture_rect(glow, Rect2(pos - Vector2.ONE * 190.0, Vector2.ONE * 380.0), false, Color(warm.r, warm.g, warm.b, 0.32))
			draw_texture_rect(glow, Rect2(pos - Vector2.ONE * 60.0, Vector2.ONE * 120.0), false, Color(warm.r, warm.g, warm.b, 0.5)))
