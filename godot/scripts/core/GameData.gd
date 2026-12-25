extends Node

var gold: int = 0
var permanent_upgrades: Dictionary = {
	"swift_boots": 0,
	"magnet_charm": 0,
	"iron_heart": 0,
	"battle_focus": 0,
	"power_core": 0,
}
var selected_character: String = "vagrant"
var unlocked_characters: Array = ["vagrant"]
var achievements_unlocked: Array = []
var selected_stage: String = "forest"
var unlocked_stages: Array = ["forest"]
# Per-stage difficulty clear records: { stage_id: ["normal", "hard", ...] }
# Used by GameRoot._on_victory() to detect first-clears and grant one-shot
# auto-unlock + difficulty gold bonuses.
var stages_cleared: Dictionary = {}
var difficulty: String = "normal"
var language: String = "auto"

# --- Settings (v0.31.0~) ---
# Linear 0..1. AudioManager는 시작 시 이 값을 dB로 변환해 적용한다.
# 진동은 Haptics.buzz()가 이 토글을 확인한 뒤 울린다(피격·레벨업·보스 등장).
var bgm_volume: float = 0.8
var sfx_volume: float = 0.8
var vibration_enabled: bool = true

# Unix time (`saved_at`) of the newest cloud snapshot this install has written
# or merged. 0 = this install has never synced. apply_cloud_payload() uses it
# to tell a snapshot that carries news (reinstall restore, another device)
# from a stale copy of what this device already knows. Local-only.
var cloud_seen_at: float = 0.0

# Transient (not saved): current run elapsed seconds, set by GameRoot each frame.
# EnemyBase reads this to apply time-based scaling (HP/speed/damage grow over time).
var run_elapsed: float = 0.0

const UPGRADE_COSTS: Array = [100, 200, 350, 550, 800, 1100, 1500, 2000, 2600, 3300]
const UPGRADE_MAX_LEVEL: int = 10
const SAVE_PATH: String = "user://save_data.json"

# Where the meta save lives. A variable so headless tests can point it at a
# scratch file instead of the player's real save.
var save_path: String = SAVE_PATH

func _ready() -> void:
	load_data()

func get_upgrade_cost(key: String) -> int:
	var level: int = permanent_upgrades.get(key, 0)
	if level >= UPGRADE_MAX_LEVEL:
		return -1
	return UPGRADE_COSTS[level]

func try_upgrade(key: String) -> bool:
	var cost: int = get_upgrade_cost(key)
	if cost < 0 or gold < cost:
		return false
	gold -= cost
	permanent_upgrades[key] += 1
	save_data()
	return true

func is_character_unlocked(key: String) -> bool:
	return unlocked_characters.has(key)

func try_unlock_character(key: String, cost: int) -> bool:
	if is_character_unlocked(key) or gold < cost:
		return false
	gold -= cost
	unlocked_characters.append(key)
	save_data()
	return true

func select_character(key: String) -> bool:
	if not is_character_unlocked(key):
		return false
	selected_character = key
	save_data()
	return true

func add_gold(amount: int) -> void:
	gold += amount
	save_data()

func is_stage_unlocked(id: String) -> bool:
	return unlocked_stages.has(id)

func try_unlock_stage(id: String, cost: int) -> bool:
	if is_stage_unlocked(id) or gold < cost:
		return false
	gold -= cost
	unlocked_stages.append(id)
	save_data()
	return true

func select_stage(id: String) -> bool:
	if not is_stage_unlocked(id):
		return false
	selected_stage = id
	save_data()
	return true

func is_stage_cleared(id: String, diff: String = "") -> bool:
	if not stages_cleared.has(id):
		return false
	if diff == "":
		return (stages_cleared[id] as Array).size() > 0
	return (stages_cleared[id] as Array).has(diff)

# Returns true if this is the first clear of (stage, difficulty). Persists.
func mark_stage_cleared(id: String, diff: String) -> bool:
	if not stages_cleared.has(id):
		stages_cleared[id] = []
	var arr: Array = stages_cleared[id]
	if arr.has(diff):
		return false
	arr.append(diff)
	stages_cleared[id] = arr
	save_data()
	return true

# Auto-unlocks a stage without charging gold. Returns true on a fresh unlock.
func auto_unlock_stage(id: String) -> bool:
	if id == "" or is_stage_unlocked(id):
		return false
	unlocked_stages.append(id)
	save_data()
	return true

func has_achievement(key: String) -> bool:
	return achievements_unlocked.has(key)

func try_unlock_achievement(key: String) -> bool:
	if has_achievement(key) or not Achievements.DATA.has(key):
		return false
	achievements_unlocked.append(key)
	gold += int(Achievements.DATA[key]["gold"])
	save_data()
	return true

func save_data() -> void:
	_write_local()
	# Mark cloud-dirty so PGS Snapshots flushes our meta progress within the
	# throttle window. No-op on non-Android or when not signed in.
	var cs := get_node_or_null("/root/CloudSave")
	if cs and cs.has_method("mark_dirty"):
		cs.mark_dirty()

func _write_local() -> bool:
	return SaveFile.write_json(save_path, {
		"gold": gold,
		"permanent_upgrades": permanent_upgrades.duplicate(),
		"selected_character": selected_character,
		"unlocked_characters": unlocked_characters.duplicate(),
		"achievements_unlocked": achievements_unlocked.duplicate(),
		"selected_stage": selected_stage,
		"unlocked_stages": unlocked_stages.duplicate(),
		"stages_cleared": stages_cleared.duplicate(true),
		"difficulty": difficulty,
		"language": language,
		"bgm_volume": bgm_volume,
		"sfx_volume": sfx_volume,
		"vibration_enabled": vibration_enabled,
		"cloud_seen_at": cloud_seen_at,
	})

# What goes into the cloud snapshot. Everything apply_cloud_payload() merges
# must be here — `stages_cleared` used to be missing, so a reinstall lost the
# clear marks and story unlocks and paid the first-clear bonuses again.
func build_cloud_payload(saved_at: float) -> Dictionary:
	return {
		"schema": 1,
		"saved_at": saved_at,
		"gold": gold,
		"permanent_upgrades": permanent_upgrades.duplicate(),
		"unlocked_characters": unlocked_characters.duplicate(),
		"unlocked_stages": unlocked_stages.duplicate(),
		"stages_cleared": stages_cleared.duplicate(true),
		"achievements_unlocked": achievements_unlocked.duplicate(),
		"selected_character": selected_character,
		"selected_stage": selected_stage,
		"difficulty": difficulty,
	}

# CloudSave calls this when it hands a snapshot to Play Games, so the copy
# that comes back on the next load is recognised as our own. Local write only
# (no mark_dirty — that would schedule another upload for a field the cloud
# never stores).
func note_cloud_snapshot_written(saved_at: float) -> void:
	if saved_at <= cloud_seen_at:
		return
	cloud_seen_at = saved_at
	_write_local()

# Merge a payload coming from PGS cloud into local state, then persist.
#
# Unlocks, achievements, clear records and upgrade levels only ever grow, so
# they always merge as union / per-key max. Gold and the menu selection can go
# down or change, so they are taken from the cloud only when the snapshot is
# news to this install (newer than anything it has written or merged: a
# reinstall restore, or a snapshot from another device). For a snapshot this
# device already knows, local is the newer truth — taking max(gold) there
# brought back gold the player had just spent, and re-adopting the selection
# undid a character/stage change that had not been uploaded yet.
#
# `adopt_selection` lets the caller keep the selection untouched regardless
# (CloudSave passes false while a run is on screen).
func apply_cloud_payload(payload: Dictionary, adopt_selection: bool = true) -> void:
	if payload.is_empty():
		return
	var cloud_saved_at: float = _as_float(payload.get("saved_at"), 0.0)
	var is_news: bool = cloud_seen_at <= 0.0 or cloud_saved_at > cloud_seen_at
	if is_news:
		gold = maxi(gold, _as_int(payload.get("gold"), 0))
	var saved_up = payload.get("permanent_upgrades")
	if saved_up is Dictionary:
		for key in permanent_upgrades:
			permanent_upgrades[key] = maxi(
				_as_int(permanent_upgrades.get(key), 0),
				clampi(_as_int(saved_up.get(key), 0), 0, UPGRADE_MAX_LEVEL))
	for c in _string_array(payload.get("unlocked_characters")):
		if not unlocked_characters.has(c):
			unlocked_characters.append(c)
	for s in _string_array(payload.get("unlocked_stages")):
		if not unlocked_stages.has(s):
			unlocked_stages.append(s)
	var cloud_cleared = payload.get("stages_cleared")
	if cloud_cleared is Dictionary:
		for sid in cloud_cleared.keys():
			var local_arr: Array = stages_cleared.get(sid, [])
			for d in _string_array(cloud_cleared[sid]):
				if not local_arr.has(d):
					local_arr.append(d)
			if not local_arr.is_empty():
				stages_cleared[sid] = local_arr
	for a in _string_array(payload.get("achievements_unlocked")):
		if not achievements_unlocked.has(a):
			achievements_unlocked.append(a)
	if is_news and adopt_selection:
		var cs_char: String = _as_string(payload.get("selected_character"), "")
		if cs_char != "" and unlocked_characters.has(cs_char):
			selected_character = cs_char
		var cs_stage: String = _as_string(payload.get("selected_stage"), "")
		if cs_stage != "" and unlocked_stages.has(cs_stage):
			selected_stage = cs_stage
		var cs_diff: String = _as_string(payload.get("difficulty"), "")
		if cs_diff != "" and Difficulty.DATA.has(cs_diff):
			difficulty = cs_diff
	cloud_seen_at = maxf(cloud_seen_at, cloud_saved_at)
	save_data()

func load_data() -> void:
	# SaveFile falls back to the .bak copy when the main file is missing or
	# unreadable. Every field is type-checked: a hand-edited or damaged file
	# must not put a String where the game does arithmetic.
	var result: Dictionary = SaveFile.read_json_dict(save_path)
	if result.is_empty():
		return
	gold = maxi(_as_int(result.get("gold"), 0), 0)
	var saved = result.get("permanent_upgrades")
	if saved is Dictionary:
		for key in permanent_upgrades:
			permanent_upgrades[key] = clampi(_as_int(saved.get(key), 0), 0, UPGRADE_MAX_LEVEL)
	selected_character = _as_string(result.get("selected_character"), "vagrant")
	unlocked_characters = _string_array(result.get("unlocked_characters"))
	if not unlocked_characters.has("vagrant"):
		unlocked_characters.append("vagrant")
	if not unlocked_characters.has(selected_character):
		selected_character = "vagrant"
	achievements_unlocked = _string_array(result.get("achievements_unlocked"))
	selected_stage = _as_string(result.get("selected_stage"), "forest")
	unlocked_stages = _string_array(result.get("unlocked_stages"))
	if not unlocked_stages.has("forest"):
		unlocked_stages.append("forest")
	if not unlocked_stages.has(selected_stage):
		selected_stage = "forest"
	stages_cleared = {}
	var saved_cleared = result.get("stages_cleared")
	if saved_cleared is Dictionary:
		for sid in saved_cleared.keys():
			var diffs: Array = _string_array(saved_cleared[sid])
			if not diffs.is_empty():
				stages_cleared[String(sid)] = diffs
	difficulty = _as_string(result.get("difficulty"), "normal")
	if not Difficulty.DATA.has(difficulty):
		difficulty = "normal"
	language = _as_string(result.get("language"), "auto")
	bgm_volume = clampf(_as_float(result.get("bgm_volume"), 0.8), 0.0, 1.0)
	sfx_volume = clampf(_as_float(result.get("sfx_volume"), 0.8), 0.0, 1.0)
	var vib = result.get("vibration_enabled")
	vibration_enabled = vib if vib is bool else true
	cloud_seen_at = maxf(_as_float(result.get("cloud_seen_at"), 0.0), 0.0)

# --- JSON value coercion (JSON numbers arrive as float; anything else that is
# not the expected type falls back instead of raising a conversion error) ---

static func _as_int(value, fallback: int) -> int:
	if value is int or value is float:
		return int(value)
	return fallback

static func _as_float(value, fallback: float) -> float:
	if value is int or value is float:
		return float(value)
	return fallback

static func _as_string(value, fallback: String) -> String:
	if value is String or value is StringName:
		return String(value)
	return fallback

static func _string_array(value) -> Array:
	var out: Array = []
	if value is Array:
		for item in value:
			if (item is String or item is StringName) and not out.has(String(item)):
				out.append(String(item))
	return out

func cycle_difficulty() -> String:
	difficulty = Difficulty.next_key(difficulty)
	save_data()
	return difficulty

func get_speed_bonus() -> float:
	return permanent_upgrades.get("swift_boots", 0) * 12.0

func get_magnet_bonus() -> float:
	return permanent_upgrades.get("magnet_charm", 0) * 20.0

func get_hp_bonus() -> int:
	return permanent_upgrades.get("iron_heart", 0) * 10

func get_cooldown_multiplier() -> float:
	return maxf(1.0 - permanent_upgrades.get("battle_focus", 0) * 0.04, 0.3)

func get_damage_multiplier() -> float:
	return 1.0 + permanent_upgrades.get("power_core", 0) * 0.05
