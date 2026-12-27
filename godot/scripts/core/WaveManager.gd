extends Node
class_name WaveManager

signal boss_spawned
signal elite_spawned
signal swarm_spawned

@export var slime_scene: PackedScene
@export var bat_scene: PackedScene
@export var knight_scene: PackedScene
@export var hound_scene: PackedScene
@export var boss_scene: PackedScene
@export var dasher_scene: PackedScene
@export var caster_scene: PackedScene
@export var splitter_scene: PackedScene
@export var miniboss_scene: PackedScene

const MINI_BOSS_TIMES: Array = [60.0, 120.0, 180.0, 240.0]
var _mini_boss_idx: int = 0
# A ring of enemies closes in from every side at once.
const SWARMS: Array = [
	{"time": 88.0, "count": 18}, {"time": 150.0, "count": 24}, {"time": 212.0, "count": 30},
]
var _swarm_idx: int = 0

var _elapsed: float = 0.0
var _current_wave_idx: int = -1
var _boss_spawned: bool = false
# True once the stage boss has died. Saved with the run: enemies are not part
# of a run save, so a resume past boss_time must bring the boss back unless it
# was already beaten.
var boss_defeated: bool = false
var _spawner: EnemySpawner
var _stage: Dictionary = {}
var _waves: Array = []
var _scene_map: Dictionary = {}
var _boss_time: float = 270.0
var _total_time: float = 300.0

func _ready() -> void:
	_scene_map = {
		"slime": slime_scene,
		"bat": bat_scene,
		"knight": knight_scene,
		"hound": hound_scene,
		"boss": boss_scene,
		"dasher": dasher_scene,
		"caster": caster_scene,
		"splitter": splitter_scene,
		"miniboss": miniboss_scene,
	}

func setup(spawner: EnemySpawner, stage_id: String = "") -> void:
	_spawner = spawner
	if stage_id.is_empty():
		stage_id = GameData.selected_stage if GameData.selected_stage else Stages.get_default_id()
	_stage = Stages.get_stage(stage_id)
	if _stage.is_empty():
		push_error("WaveManager: stage '%s' not found" % stage_id)
		return
	_waves = _stage.get("waves", [])
	_boss_time = float(_stage.get("boss_time", 270.0))
	_total_time = float(_stage.get("total_time", 300.0))

func get_total_time() -> float:
	return _total_time

func update(delta: float) -> void:
	_elapsed += delta
	_check_wave_transitions()
	# Mini-boss spawns at fixed intervals, separate from wave timeline
	if miniboss_scene != null and _mini_boss_idx < MINI_BOSS_TIMES.size():
		if _elapsed >= float(MINI_BOSS_TIMES[_mini_boss_idx]) and _elapsed < _boss_time:
			_mini_boss_idx += 1
			_spawner.spawn_specific(miniboss_scene)
			AudioManager.play("boss_appear", 0.0)
			elite_spawned.emit()
	if _swarm_idx < SWARMS.size() and _elapsed >= float(SWARMS[_swarm_idx]["time"]):
		_spawner.spawn_ring(int(SWARMS[_swarm_idx]["count"]))
		_swarm_idx += 1
		swarm_spawned.emit()
	if _elapsed >= _boss_time and not _boss_spawned and boss_scene != null:
		_boss_spawned = true
		var boss_type: String = String(_stage.get("boss_type", "boss"))
		var bs: PackedScene = _scene_map.get(boss_type, boss_scene)
		var boss := _spawner.spawn_specific(bs)
		if boss != null and boss.has_signal("died"):
			boss.died.connect(_on_boss_died)
		AudioManager.play("boss_appear", 0.0)
		AudioManager.play_bgm("boss")
		boss_spawned.emit()

func _on_boss_died(_xp: int, _gold: int, _pos: Vector2) -> void:
	boss_defeated = true

# Seeds the timeline from a run save. Wave index is derived from `_elapsed` on
# the next update(). Mini-boss times already passed are skipped so they don't
# all fire at once. The boss is different: if the save is past boss_time and
# the boss was still alive, `_boss_spawned` stays false and the next update()
# spawns it again (full HP) — otherwise the run would end without a boss fight.
func restore_state(elapsed: float, was_boss_defeated: bool) -> void:
	_elapsed = maxf(elapsed, 0.0)
	_mini_boss_idx = 0
	while _mini_boss_idx < MINI_BOSS_TIMES.size() \
			and float(MINI_BOSS_TIMES[_mini_boss_idx]) < _elapsed:
		_mini_boss_idx += 1
	_swarm_idx = 0
	while _swarm_idx < SWARMS.size() and float(SWARMS[_swarm_idx]["time"]) < _elapsed:
		_swarm_idx += 1
	boss_defeated = was_boss_defeated
	_boss_spawned = was_boss_defeated

func _check_wave_transitions() -> void:
	if _waves.is_empty():
		return
	var new_idx: int = 0
	for i in range(_waves.size()):
		if _elapsed >= float(_waves[i].get("time", 0.0)):
			new_idx = i
	if new_idx != _current_wave_idx:
		_current_wave_idx = new_idx
		_apply_wave(new_idx)

func _apply_wave(idx: int) -> void:
	var wave: Dictionary = _waves[idx]
	var pool: Array = []
	for type_str in wave.get("types", []):
		var sc: PackedScene = _scene_map.get(String(type_str), null)
		if sc != null:
			pool.append(sc)
	if pool.is_empty():
		return
	_spawner.set_wave(pool, float(wave.get("interval", 1.0)), int(wave.get("count", 2)))
