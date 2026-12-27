extends WeaponBase
class_name ThornRing

const PROJ_SCENE := preload("res://scenes/weapons/Projectile.tscn")
const PROJ_TEX := preload("res://assets/sprites/proj_thorn.png")

var spike_count: int = 8
var proj_speed: float = 230.0
func _ready() -> void:
	weapon_name = "Thorn Ring"
	base_damage = 10
	base_cooldown = 3.5

func fire() -> void:
	_fire_ring(0.0, proj_speed)
	if evolved:
		_fire_ring(PI / float(spike_count), proj_speed * 1.45)

func _fire_ring(phase: float, speed: float) -> void:
	for i in range(spike_count):
		var angle := phase + TAU * float(i) / float(spike_count)
		var dir := Vector2.RIGHT.rotated(angle)
		var proj := PROJ_SCENE.instantiate() as Projectile
		get_tree().current_scene.add_child(proj)
		proj.global_position = player.global_position
		proj.set_visual(PROJ_TEX, Color(0.95, 0.3, 0.4, 0.5), 34.0)
		proj.launch(dir, get_damage(), speed, 0.9, 3 if evolved else 1)

func upgrade() -> void:
	super()
	spike_count += 2
