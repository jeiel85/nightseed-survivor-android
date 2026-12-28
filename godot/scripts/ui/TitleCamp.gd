class_name TitleCamp
extends Control

## The title picture, made of the game's own art: the chosen hero beside a dying
## campfire on the chosen stage's ground, with what hunts at night standing just
## outside the light. The fire breathes; when it sinks the things come closer.
## Tapping the picture feeds the fire and drives them back.

const HERO_PATH := "res://assets/sprites/title/hero_%s.png"
const GROUND_PATH := "res://assets/sprites/ground_%s.webp"
const CAMPFIRE := preload("res://assets/sprites/title/campfire.png")
const LIGHT_SHADER := preload("res://shaders/campfire_light.gdshader")
const FLAME_SHADER := preload("res://shaders/low_flame.gdshader")

# The hero faces the fire; what hunts stays half in the dark.
const HERO_LIGHT := Color(1.35, 1.3, 1.25)
const FOE_SHADE := Color(0.62, 0.6, 0.66)
const RED := Color(1.0, 0.27, 0.18)
const BREATH_SECONDS := 9.0
const FLARE_SECONDS := 2.6

# at: feet; x from the middle in halves of the picture's width, y from the fire in `_unit`.
# eyes: left x, right x and y inside the sprite.
const FOES := [
	{"art": "enemy_bat", "at": Vector2(-0.02, -292), "h": 84.0, "eyes": Vector3(0.457, 0.56, 0.615), "color": RED},
	{"art": "enemy_bat", "at": Vector2(0.50, -262), "h": 72.0, "eyes": Vector3(0.457, 0.56, 0.615), "color": RED},
	{"art": "enemy_caster", "at": Vector2(-0.82, -180), "h": 176.0, "eyes": Vector3(0.48, 0.577, 0.43), "color": RED},
	{"art": "enemy_hound", "at": Vector2(0.72, -92), "h": 172.0, "eyes": Vector3(0.417, 0.62, 0.612), "color": Color(0.43, 0.8, 1.0)},
	{"art": "enemy_dasher", "at": Vector2(-0.76, 150), "h": 158.0, "eyes": Vector3(0.42, 0.637, 0.50), "color": Color(1.0, 0.66, 0.16), "flip": true},
	{"art": "enemy_caster", "at": Vector2(0.80, 142), "h": 160.0, "eyes": Vector3(0.48, 0.577, 0.43), "color": RED, "flip": true},
]

## Off on the hero screen: only the fire and whoever sits by it.
var watched := true
var hero_tint := Color.WHITE

var _ground: Texture2D
var _hero: Texture2D
var _art := {}
var _lit := ShaderMaterial.new()
var _flame := ShaderMaterial.new()
var _flame_rect := ColorRect.new()
var _glow := Control.new()
var _fire := Vector2.ZERO
var _unit := 1.0
var _time := 0.0
var _flare := 0.0
# Every pair of eyes blinks on its own clock.
var _next_blink: Array[float] = []

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	clip_contents = true
	_lit.shader = LIGHT_SHADER
	material = _lit
	_flame.shader = FLAME_SHADER
	_flame_rect.material = _flame
	_flame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flame_rect)
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.material = BattleFx.add_material()
	_glow.draw.connect(_draw_glow)
	add_child(_glow)
	for foe in FOES:
		_art[foe["art"]] = load("res://assets/sprites/%s.png" % foe["art"])
		_next_blink.append(randf_range(0.5, 5.0))

## Where the fire burns and how large a design pixel of the picture is.
func place(fire: Vector2, unit: float) -> void:
	_fire = fire
	_unit = unit
	_lit.set_shader_parameter("fire", fire)
	_flame_rect.size = Vector2(176, 200) * unit
	_flame_rect.position = fire + Vector2(-88, -174) * unit

func dress(hero: String, ground: String) -> void:
	_hero = load(HERO_PATH % hero)
	_ground = load(GROUND_PATH % ground)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_flare = 1.0

func _process(delta: float) -> void:
	_time += delta
	_flare = maxf(_flare - delta / FLARE_SECONDS, 0.0)
	for i in range(_next_blink.size()):
		if _time > _next_blink[i] + 0.16:
			_next_blink[i] = _time + randf_range(1.6, 6.5)
	var p := _power()
	_lit.set_shader_parameter("power", p)
	_lit.set_shader_parameter("reach", (440.0 + 90.0 * (p - 1.0)) * _unit)
	_flame.set_shader_parameter("power", p)
	queue_redraw()
	_glow.queue_redraw()

func _breath() -> float:
	return 0.5 + 0.5 * cos(_time * TAU / BREATH_SECONDS)

func _power() -> float:
	var flicker := 0.035 * sin(_time * 11.0) + 0.025 * sin(_time * 17.3 + 1.0)
	return 0.80 + 0.20 * _breath() + flicker + 0.75 * _flare * _flare

func _foe_rect(i: int) -> Rect2:
	var foe: Dictionary = FOES[i]
	var tex: Texture2D = _art[foe["art"]]
	var h: float = foe["h"] * _unit
	var from_fire := Vector2(foe["at"].x * minf(size.x, 860.0 * _unit) * 0.5 + size.x * 0.5 - _fire.x, foe["at"].y * _unit)
	# Closer in the dark, further back from a fed fire.
	from_fire *= 0.95 + 0.07 * _breath() + 0.14 * sqrt(_flare)
	if String(foe["art"]) == "enemy_bat":
		from_fire.y += sin(_time * 2.4 + i) * 7.0 * _unit
	var w := h * tex.get_width() / tex.get_height()
	return Rect2(_fire + from_fire - Vector2(w * 0.5, h), Vector2(w, h))

func _shadow(feet: Vector2, width: float) -> void:
	draw_set_transform(feet, 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, width * 0.5, Color(0, 0, 0, 0.55))
	draw_set_transform(Vector2.ZERO)

func _stand(tex: Texture2D, feet: Vector2, h: float, stretch: float = 1.0) -> void:
	var w := h * tex.get_width() / tex.get_height()
	draw_texture_rect(tex, Rect2(feet - Vector2(w * 0.5, h * stretch), Vector2(w, h * stretch)), false, HERO_LIGHT * hero_tint)

func _draw() -> void:
	if _ground == null or _hero == null:
		return
	var tile := 760.0 * _unit
	var start := _fire - Vector2(tile * 0.62, tile * 0.55)
	start -= Vector2(ceilf(start.x / tile), ceilf(start.y / tile)) * tile
	var y := start.y
	while y < size.y:
		var x := start.x
		while x < size.x:
			draw_texture_rect(_ground, Rect2(x, y, tile, tile), false)
			x += tile
		y += tile
	for i in range(FOES.size() if watched else 0):
		var r := _foe_rect(i)
		if String(FOES[i]["art"]) != "enemy_bat":
			_shadow(Vector2(r.get_center().x, r.end.y - 4.0 * _unit), r.size.x * 0.7)
		var tex: Texture2D = _art[FOES[i]["art"]]
		if FOES[i].get("flip", false):
			draw_texture_rect(tex, Rect2(r.position, Vector2(-r.size.x, r.size.y)), false, FOE_SHADE)
		else:
			draw_texture_rect(tex, r, false, FOE_SHADE)
	var feet := _fire + Vector2(-196, -8) * _unit
	_shadow(feet - Vector2(0, 5) * _unit, 170.0 * _unit)
	_stand(_hero, feet, 300.0 * _unit, 1.0 + 0.007 * sin(_time * 1.9))
	var w := 330.0 * _unit
	var h := w * CAMPFIRE.get_height() / CAMPFIRE.get_width()
	draw_texture_rect(CAMPFIRE, Rect2(_fire - Vector2(w * 0.5, h * 0.62), Vector2(w, h)), false)

func _draw_glow() -> void:
	var glow := BattleFx.glow_texture()
	var p := _power()
	var bed := Vector2(210, 110) * _unit * (0.9 + 0.1 * p)
	_glow.draw_texture_rect(glow, Rect2(_fire - bed + Vector2(0, -14) * _unit, bed * 2.0), false, Color(1.0, 0.34, 0.07, 0.24 * p))
	for i in range(FOES.size() if watched else 0):
		if _time > _next_blink[i]:
			continue
		var foe: Dictionary = FOES[i]
		var r := _foe_rect(i)
		for ex: float in [foe["eyes"].x, foe["eyes"].y]:
			var at := r.position + r.size * Vector2(1.0 - ex if foe.get("flip", false) else ex, foe["eyes"].z)
			var s := r.size.y * (0.07 if String(foe["art"]) == "enemy_bat" else 0.035)
			var c: Color = foe["color"]
			_glow.draw_texture_rect(glow, Rect2(at - Vector2.ONE * s * 3.2, Vector2.ONE * s * 6.4), false, Color(c, 0.35))
			_glow.draw_texture_rect(glow, Rect2(at - Vector2(s, s * 0.7), Vector2(s * 2.0, s * 1.4)), false, c.lightened(0.25))
	# Sparks: few and small, more of them right after the fire is fed.
	var count := 9 + int(16.0 * _flare)
	for i in range(count):
		var life := fmod(_time * (0.11 + 0.013 * (i % 6)) + i * 0.173, 1.0)
		var x := _fire.x + (sin(i * 12.9) * (36.0 + 80.0 * life) + sin(_time * 1.3 + i) * 12.0) * _unit
		var y := _fire.y - (30.0 + life * 330.0) * _unit
		var s := (2.6 + i % 3 * 1.3) * _unit * (1.0 - life * 0.5)
		_glow.draw_texture_rect(glow, Rect2(x - s, y - s, s * 2.0, s * 2.0), false, Color(1.0, 0.6, 0.24, sin(life * PI)))
