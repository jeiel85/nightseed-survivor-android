extends SceneTree

## Headless check for the battlefield art. The sprites are painted at several
## times their on-screen size (they used to be pixel art that had to land on 1:1),
## so the rule to hold is: a sprite is shown at the width the code asks for, and
## never enlarged past its own pixels under the 2x camera zoom.
## Run: godot --headless --path godot -s tests/verify_sprite_art.gd

const ZOOM := 2.0
const ENEMIES := ["Slime", "Bat", "Caster", "Dasher", "Hound", "Splitter", "Splitterling", "Knight", "MiniBoss", "Boss"]
const OTHERS := {
	"player": 46.0, "enemy_projectile": 26.0, "pickup_xp": 26.0, "pickup_coin": 26.0, "pickup_chest": 66.0,
	"proj_moon_dagger": 40.0, "proj_star_needle": 36.0, "proj_thorn": 32.0, "proj_spirit_orb": 40.0,
}

var _failures: Array = []

func _initialize() -> void:
	var tex := ImageTexture.create_from_image(Image.create(200, 120, false, Image.FORMAT_RGBA8))
	if not is_equal_approx(SpriteArt.scale_for(tex, 50.0), 0.25):
		_failures.append("scale_for: width must drive the scale")
	if SpriteArt.scale_for(null, 50.0) != 1.0:
		_failures.append("scale_for: null texture must give 1.0")
	for n in ENEMIES:
		_check_enemy(n)
	for n in OTHERS:
		var path := "res://assets/sprites/%s.png" % n
		if ResourceLoader.exists(path):
			_check_size(n, load(path), OTHERS[n])
	if _failures.is_empty():
		print("VERIFY_SPRITE_ART: ALL OK")
	else:
		for f in _failures:
			printerr(f)
	quit(0 if _failures.is_empty() else 1)

func _check_enemy(n: String) -> void:
	var packed := load("res://scenes/enemies/Enemy%s.tscn" % n) as PackedScene
	if packed == null:
		_failures.append("LOAD FAIL: %s" % n)
		return
	var enemy: Node = packed.instantiate()
	var sprite := enemy.find_child("Sprite", true, false) as Sprite2D
	if sprite == null or sprite.texture == null:
		_failures.append("%s: no sprite texture" % n)
	else:
		_check_size(n, sprite.texture, 16.0 * float(enemy.get("body_size")) / 7.0 * float(load("res://scripts/enemies/EnemyBase.gd").get_script_constant_map()["ART_SCALE"]))
	enemy.free()

func _check_size(label: String, tex: Texture2D, shown: float) -> void:
	if tex == null or shown * ZOOM > tex.get_width() * 1.05:
		_failures.append("%s: %.0f px art shown %.0f px wide" % [label, tex.get_width() if tex else 0.0, shown * ZOOM])
