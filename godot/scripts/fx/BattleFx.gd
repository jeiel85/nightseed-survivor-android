class_name BattleFx
extends Node2D

## Every short-lived battle effect, drawn from one place: sparks, rings, blasts,
## damage numbers and camera shake. A node per spark was the most expensive thing
## on screen in the last minute, so effects are plain records drawn by two layers
## (additive light, then numbers).
##
## GameRoot owns the only instance. Callers use the static functions, which do
## nothing when no battle is running (menus, unit checks).

const MAX_SPARKS := 260
const MAX_NUMBERS := 60
const FONT := preload("res://assets/fonts/ui_font.tres")

static var current: BattleFx
static var _glow: GradientTexture2D

var _sparks: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _blasts: Array[Dictionary] = []
var _numbers: Array[Dictionary] = []
var _shake: float = 0.0
var _light := _Layer.new()
var _text := _Layer.new()

## Soft round light, white in the middle and clear at the edge. Shared by
## shadows, auras, pickups and effects.
static func glow_texture() -> GradientTexture2D:
	if _glow == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
		g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0)])
		_glow = GradientTexture2D.new()
		_glow.gradient = g
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
		_glow.width = 96
		_glow.height = 96
	return _glow

## A glow sprite `size` pixels across; additive unless it is a shadow.
static func glow_sprite(size: Vector2, color: Color, additive: bool = true) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = glow_texture()
	s.scale = size / 96.0
	s.modulate = color
	if additive:
		s.material = add_material()
	return s

static var _add_mat: CanvasItemMaterial

static func add_material() -> CanvasItemMaterial:
	if _add_mat == null:
		_add_mat = CanvasItemMaterial.new()
		_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add_mat

static func burst(pos: Vector2, color: Color, count: int, spread: float, life: float = 0.45) -> void:
	if not is_instance_valid(current):
		return
	for _i in range(mini(count, MAX_SPARKS - current._sparks.size())):
		var dir := Vector2.RIGHT.rotated(randf() * TAU)
		current._sparks.append({
			"p": pos, "v": dir * randf_range(spread * 0.5, spread * 1.7),
			"c": color, "s": randf_range(7.0, 15.0), "t": 0.0, "l": life * randf_range(0.7, 1.25),
		})

static func ring(pos: Vector2, color: Color, radius: float, life: float = 0.4, width: float = 5.0) -> void:
	if is_instance_valid(current):
		current._rings.append({"p": pos, "c": color, "r": radius, "t": 0.0, "l": life, "w": width})

static func blast(pos: Vector2, color: Color, radius: float, life: float = 0.38) -> void:
	if not is_instance_valid(current):
		return
	current._blasts.append({"p": pos, "c": color, "r": radius, "t": 0.0, "l": life})
	ring(pos, color.lightened(0.35), radius, life, 6.0)

static func number(pos: Vector2, amount: int, critical: bool) -> void:
	if not is_instance_valid(current):
		return
	if current._numbers.size() >= MAX_NUMBERS:
		if not critical:
			return
		current._numbers.pop_front()
	current._numbers.append({
		"p": pos + Vector2(randf_range(-12.0, 12.0), -14.0), "x": randf_range(-16.0, 16.0),
		"s": str(amount), "c": critical, "t": 0.0, "l": 0.75 if critical else 0.5,
	})

static func label(pos: Vector2, text: String, color: Color) -> void:
	if is_instance_valid(current):
		current._numbers.append({"p": pos + Vector2(0, -22), "x": 0.0, "s": text, "c": true, "k": color, "t": 0.0, "l": 1.0})

static func shake(amount: float) -> void:
	if is_instance_valid(current):
		current._shake = maxf(current._shake, amount)

func _enter_tree() -> void:
	current = self

func _exit_tree() -> void:
	if current == self:
		current = null

func _ready() -> void:
	z_index = 20
	_light.material = add_material()
	_light.painter = _paint_light
	_text.painter = _paint_text
	add_child(_light)
	add_child(_text)

func _process(delta: float) -> void:
	_age(_sparks, delta)
	_age(_rings, delta)
	_age(_blasts, delta)
	_age(_numbers, delta)
	for s in _sparks:
		s["p"] += s["v"] * delta
		s["v"] *= maxf(1.0 - delta * 4.5, 0.0)
	_light.queue_redraw()
	_text.queue_redraw()
	var cam := get_viewport().get_camera_2d()
	if cam != null:
		_shake = move_toward(_shake, 0.0, delta * 34.0)
		cam.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))

func _age(list: Array[Dictionary], delta: float) -> void:
	for i in range(list.size() - 1, -1, -1):
		list[i]["t"] += delta
		if list[i]["t"] >= list[i]["l"]:
			list.remove_at(i)

func _paint_light(on: Node2D) -> void:
	var tex := glow_texture()
	for b in _blasts:
		var t: float = b["t"] / b["l"]
		var r: float = b["r"] * (0.55 + 0.75 * ease(t, 0.3))
		var c: Color = b["c"]
		on.draw_texture_rect(tex, Rect2(b["p"] - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(c.r, c.g, c.b, (1.0 - t) * 0.95))
		var core := r * 0.55 * (1.0 - t)
		on.draw_texture_rect(tex, Rect2(b["p"] - Vector2(core, core), Vector2(core, core) * 2.0), false, Color(1, 0.95, 0.85, 1.0 - t))
	for g in _rings:
		var t: float = g["t"] / g["l"]
		var c: Color = g["c"]
		on.draw_arc(g["p"], maxf(g["r"] * ease(t, 0.35), 1.0), 0.0, TAU, 96 if g["r"] > 150.0 else 40, Color(c.r, c.g, c.b, (1.0 - t) * 0.9), g["w"] * (1.0 - t * 0.7), true)
	for s in _sparks:
		var t: float = s["t"] / s["l"]
		var r: float = s["s"] * (1.0 - t * 0.7)
		var c: Color = s["c"]
		on.draw_texture_rect(tex, Rect2(s["p"] - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(c.r, c.g, c.b, 1.0 - t))

func _paint_text(on: Node2D) -> void:
	for n in _numbers:
		var t: float = n["t"] / n["l"]
		var critical: bool = n["c"]
		var pop: float = 1.0 + 0.7 * maxf(1.0 - t * 6.0, 0.0)
		# Drawn large and scaled down so the glyphs stay sharp under the camera zoom.
		var k: float = (0.46 if critical else 0.31) * pop
		var alpha: float = clampf((1.0 - t) * 2.5, 0.0, 1.0)
		var color: Color = n.get("k", Color(1.0, 0.82, 0.32) if critical else Color(0.94, 0.96, 1.0))
		var text: String = n["s"]
		var w := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x
		on.draw_set_transform(n["p"] + Vector2(n["x"] * t, -30.0 * ease(t, 0.4)), 0.0, Vector2(k, k))
		on.draw_string_outline(FONT, Vector2(-w * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, 12, Color(0.05, 0.04, 0.09, alpha * 0.9))
		on.draw_string(FONT, Vector2(-w * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(color.r, color.g, color.b, alpha))
	on.draw_set_transform(Vector2.ZERO)

class _Layer extends Node2D:
	var painter: Callable

	func _draw() -> void:
		if painter.is_valid():
			painter.call(self)
