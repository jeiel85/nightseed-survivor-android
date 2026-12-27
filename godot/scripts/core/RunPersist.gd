extends Node

## Run-in-progress persistence (v0.29.0).
##
## Lets the player back out of a run (Android Back, app paused, app killed) and
## resume later from the main menu. Stores the minimum state needed to rebuild
## a coherent battle: player stats, weapons + passives, wave-manager elapsed
## time, and GameRoot run flags. Enemies / projectiles / pickups are NOT saved
## — on resume the wave manager re-spawns from `_elapsed` so combat continues
## naturally without state-restore complexity.
##
## Save lifecycle:
##   - capture_*() takes a snapshot into `_pending` (no I/O yet)
##   - commit() writes _pending to disk (cheap; called on pause/quit-to-menu)
##   - clear() removes the file (called on run end or explicit "give up")
##   - has_save() lets MainMenu show the "이어하기" CTA
##   - load_save() reads the file for GameRoot to apply during _ready()

const SAVE_PATH := "user://run_save.json"
# Schema 1 is still the only layout. Fields added since (character_passive,
# boss_defeated, pending_level_ups) are optional and read with defaults, so
# saves written by older builds keep loading.
const SCHEMA_VERSION := 1

# Where the run save lives. A variable so headless tests can point it at a
# scratch file instead of the player's real save.
var save_path: String = SAVE_PATH

var _pending: Dictionary = {}
var _has_disk_save: bool = false

func _ready() -> void:
	_has_disk_save = SaveFile.exists(save_path)

# --- Public API ---

func has_save() -> bool:
	return _has_disk_save

func load_save() -> Dictionary:
	var parsed: Dictionary = SaveFile.read_json_dict(save_path)
	if parsed.is_empty():
		return {}
	if int(parsed.get("schema", 0)) != SCHEMA_VERSION:
		# Future migration point. For now, treat other schemas as invalid.
		return {}
	if not (parsed.get("player", null) is Dictionary):
		return {}
	return parsed

func capture_from(root: Node2D) -> void:
	# Snapshots the live run into _pending. Call from GameRoot before the
	# pause menu shows or when the app is about to background. The actual
	# disk write happens in commit() so we don't pay I/O on every back press
	# that the user might immediately reverse with "Resume".
	if not is_instance_valid(root):
		return
	var player = root.get("player")
	var wave_manager = root.get("wave_manager")
	if player == null or wave_manager == null:
		return
	var passive_state: Dictionary = {}
	if is_instance_valid(player.character_passive):
		passive_state = player.character_passive.get_state()
	var level_up_ui = root.get("level_up_ui")
	var pending_level_ups: int = 0
	if is_instance_valid(level_up_ui):
		pending_level_ups = int(level_up_ui.get_pending_count())
	_pending = {
		"schema": SCHEMA_VERSION,
		"saved_at": Time.get_unix_time_from_system(),
		"stage": GameData.selected_stage,
		"character": GameData.selected_character,
		"difficulty": GameData.difficulty,
		"player": _capture_player(player),
		"weapons": _capture_weapons(player.weapon_manager),
		"passives": (player.weapon_manager.passives as Dictionary).duplicate(),
		"weapon_manager": {
			"init_damage_mult": float(player.weapon_manager._init_damage_mult),
			"init_cooldown_mult": float(player.weapon_manager._init_cooldown_mult),
			"passive_damage_mult": float(player.weapon_manager.passive_damage_mult),
			"passive_cooldown_mult": float(player.weapon_manager.passive_cooldown_mult),
		},
		"character_passive": passive_state,
		"wave_elapsed": float(wave_manager._elapsed),
		"boss_defeated": bool(wave_manager.boss_defeated),
		# Level-ups earned but not yet chosen (cards were on screen or queued
		# when the run was saved). Re-offered on resume.
		"pending_level_ups": pending_level_ups,
		"survival_time": float(root._survival_time),
		"run_flags": {
			"damage_taken_at_lv5": bool(root._run_damage_taken_at_lv5),
			"lv5_locked":          bool(root._run_lv5_locked),
			"evolved":             bool(root._run_evolved),
			"boss_killed":         bool(root._run_boss_killed),
			"revive_used":         bool(root._revive_used),
			"double_gold_used":    bool(root._double_gold_used),
			"banked_gold":         int(root._banked_gold),
			"chests_opened":       int(root._chests_opened),
			"rerolls_left":        int(root.level_up_ui.rerolls_left),
			"moon_charge":         int(root.moon_burst.charge),
			"moon_uses":           int(root.moon_burst.uses),
			"newly_unlocked":      (root._newly_unlocked_achievements as Array).duplicate(),
		},
	}

func commit() -> bool:
	if _pending.is_empty():
		return false
	if not SaveFile.write_json(save_path, _pending):
		return false
	_has_disk_save = true
	return true

func clear() -> void:
	_pending.clear()
	_has_disk_save = false
	SaveFile.remove(save_path)

# --- Capture helpers ---

func _capture_player(player) -> Dictionary:
	return {
		"pos_x": player.global_position.x,
		"pos_y": player.global_position.y,
		"current_hp": int(player.current_hp),
		"max_hp": int(player.max_hp),
		"move_speed": float(player.move_speed),
		"xp_radius": float(player.xp_radius),
		"current_xp": int(player.current_xp),
		"current_level": int(player.current_level),
		"kill_count": int(player.kill_count),
		"session_gold": int(player.session_gold),
	}

func _capture_weapons(wm) -> Array:
	var arr: Array = []
	for w in wm.weapons:
		if not is_instance_valid(w):
			continue
		arr.append({
			"name": String(w.weapon_name),
			"level": int(w.level),
			"evolved": bool(w.evolved),
			# Informational only: restore replays upgrade()/evolve() from
			# `level` + `evolved` (WeaponBase.restore_progress), which also
			# rebuilds orb/spike/needle counts and explosion size. The
			# multipliers are recomputed from passives on resume.
			"base_damage": int(w.base_damage),
			"base_cooldown": float(w.base_cooldown),
			"damage_multiplier": float(w.damage_multiplier),
			"cooldown_multiplier": float(w.cooldown_multiplier),
		})
	return arr

# --- Helpers for MainMenu CTA ---

func get_save_summary() -> Dictionary:
	# Returns the loaded save trimmed to what MainMenu needs to show:
	# stage_id, level, elapsed seconds. Empty dict if no save.
	var save := load_save()
	if save.is_empty():
		return {}
	var player: Dictionary = save.get("player", {})
	return {
		"stage": String(save.get("stage", "")),
		"level": int(player.get("current_level", 1)),
		"elapsed": int(save.get("survival_time", 0.0)),
		"unbanked_gold": unbanked_gold(save),
	}

# Gold the saved run collected that has not reached GameData yet. A run that
# hit the result panel banks its gold there; if the player then revived and
# saved, only the part earned since (and the Double Gold bonus, if it was
# claimed) is still owed.
static func unbanked_gold(save: Dictionary) -> int:
	var player = save.get("player", {})
	var flags = save.get("run_flags", {})
	if not (player is Dictionary) or not (flags is Dictionary):
		return 0
	var owed: int = maxi(int(player.get("session_gold", 0)), 0)
	if bool(flags.get("double_gold_used", false)):
		owed *= 2
	return maxi(owed - maxi(int(flags.get("banked_gold", 0)), 0), 0)

# Drops the saved run but banks the gold it had collected, so choosing to
# start over doesn't also throw away what the abandoned run earned. Returns
# the amount banked.
func discard_and_bank_gold() -> int:
	var summary := get_save_summary()
	var banked: int = int(summary.get("unbanked_gold", 0))
	clear()
	if banked > 0:
		GameData.add_gold(banked)
	return banked
