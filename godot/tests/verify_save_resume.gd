extends SceneTree

## Headless regression test for everything that survives a save → load round
## trip: the meta save (GameData), the cloud snapshot merge (CloudSave), and a
## run in progress (RunPersist → GameRoot resume). Also pins the small rules
## that were wrong before v0.38.0 (single level-up pick per touch, one `died`
## per enemy, run gold banked when the result opens, …).
##
## Run: godot --headless --path godot -s tests/verify_save_resume.gd
## Exit code 0 = all checks passed.
##
## Both save files are redirected to user://test_save_resume/ before the
## autoloads become ready, so the player's real save is never read or written.
## NOTE: autoload singletons are not compile-time identifiers in -s scripts —
## they are fetched from the root window instead.

const SCRATCH_DIR := "user://test_save_resume"
const META_PATH := SCRATCH_DIR + "/save_data.json"
const RUN_PATH := SCRATCH_DIR + "/run_save.json"
const GAME_SCENE := "res://scenes/main/GameRoot.tscn"
const MENU_SCENE := "res://scenes/ui/MainMenu.tscn"
const CREDITS_SCENE := "res://scenes/ui/CreditsUI.tscn"

# Game scripts are load()ed at run time, never preload()ed: this script is
# compiled before the autoload names exist, and so would be anything it
# preloads.
var SaveFileScript: Script
var RunPersistScript: Script
var EvolutionsScript: Script
var _achievement_keys: Array = []
var _evolution_rules: Dictionary = {}

class FakeSnapshot extends RefCounted:
	var content: PackedByteArray = PackedByteArray()

var gd: Node
var rp: Node
var cs: Node
var loc: Node

var _failures: Array = []
var _checks: int = 0
var _section: String = ""
var _died_count: int = 0

func _initialize() -> void:
	# Autoload nodes already hang off the root here, but their _ready has not
	# run yet — the right moment to move the save files out of the way.
	gd = root.get_node_or_null("GameData")
	rp = root.get_node_or_null("RunPersist")
	cs = root.get_node_or_null("CloudSave")
	loc = root.get_node_or_null("Localization")
	if gd == null or rp == null or cs == null or loc == null:
		printerr("VERIFY_SAVE_RESUME: autoloads missing")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(SCRATCH_DIR)
	_wipe_scratch()
	gd.set("save_path", META_PATH)
	rp.set("save_path", RUN_PATH)
	_run()

func _run() -> void:
	await process_frame
	await process_frame
	if String(gd.get("save_path")) != META_PATH or String(rp.get("save_path")) != RUN_PATH:
		printerr("VERIFY_SAVE_RESUME: save paths were not redirected — refusing to run")
		quit(1)
		return
	SaveFileScript = load("res://scripts/core/SaveFile.gd")
	RunPersistScript = load("res://scripts/core/RunPersist.gd")
	EvolutionsScript = load("res://scripts/core/Evolutions.gd")
	_evolution_rules = EvolutionsScript.get_script_constant_map()["RULES"]
	_achievement_keys = (load("res://scripts/core/Achievements.gd").get_script_constant_map()["DATA"] as Dictionary).keys()
	# Every achievement pre-unlocked: an unlock adds bonus gold, which would
	# blur the gold arithmetic below. Tests that need one locked erase it.
	gd.achievements_unlocked = _achievement_keys.duplicate()

	_test_save_file()
	_test_meta_save()
	_test_cloud_merge()
	_test_cloud_gate()
	_test_project_consistency()
	_test_localization()
	await _test_run_round_trip()
	await _test_run_rules()
	await _test_battle_rewards()
	await _test_result_banking()
	await _test_menu_discard()
	await _test_credits()

	paused = false
	_wipe_scratch()
	DirAccess.remove_absolute(SCRATCH_DIR)
	if _failures.is_empty():
		print("VERIFY_SAVE_RESUME: ALL OK (%d checks)" % _checks)
	else:
		for f in _failures:
			printerr("FAIL: " + String(f))
		print("VERIFY_SAVE_RESUME: %d FAILURE(S) of %d checks" % [_failures.size(), _checks])
	quit(0 if _failures.is_empty() else 1)

# --- helpers ---

func _wipe_scratch() -> void:
	var dir := DirAccess.open(SCRATCH_DIR)
	if dir == null:
		return
	for f in dir.get_files():
		dir.remove(f)

func _check(cond: bool, what: String) -> void:
	_checks += 1
	if not cond:
		_failures.append("[%s] %s" % [_section, what])

func _eq(actual, expected, what: String) -> void:
	# `==` between unrelated Variant types is a runtime error, not `false`.
	var comparable: bool = typeof(actual) == typeof(expected) \
			or (typeof(actual) in [TYPE_INT, TYPE_FLOAT] and typeof(expected) in [TYPE_INT, TYPE_FLOAT])
	_check(comparable and actual == expected, "%s — expected %s, got %s" % [what, str(expected), str(actual)])

func _near(actual: float, expected: float, tolerance: float, what: String) -> void:
	_check(absf(actual - expected) <= tolerance, "%s — expected %s ±%s, got %s" % [what, str(expected), str(tolerance), str(actual)])

func _write_text(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()

# Replaces the current scene and waits until the new one has run _ready.
func _goto(path: String) -> Node:
	paused = false
	var old := current_scene
	change_scene_to_file(path)
	for _i in range(600):
		await process_frame
		if current_scene != null and current_scene != old and current_scene.scene_file_path == path:
			break
	await process_frame
	return current_scene

# Transition ignores change_scene() while a fade is still running.
func _wait_transition_idle() -> void:
	var transition := root.get_node_or_null("Transition")
	if transition == null:
		return
	await _wait_until(func(): return not bool(transition.get("_busy")), 5.0)

func _wait_until(predicate: Callable, timeout_sec: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_sec * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await process_frame
	return bool(predicate.call())

func _reset_meta() -> void:
	gd.gold = 0
	for key in gd.permanent_upgrades:
		gd.permanent_upgrades[key] = 0
	gd.selected_character = "vagrant"
	gd.unlocked_characters = ["vagrant"]
	gd.selected_stage = "forest"
	gd.unlocked_stages = ["forest"]
	gd.stages_cleared = {}
	gd.difficulty = "normal"
	gd.cloud_seen_at = 0.0
	gd.achievements_unlocked = _achievement_keys.duplicate()

# --- SaveFile: atomic write + backup fallback ---

func _test_save_file() -> void:
	_section = "SaveFile"
	var path := SCRATCH_DIR + "/atomic.json"
	_check(SaveFileScript.write_json(path, {"v": 1}), "first write succeeds")
	_eq(SaveFileScript.read_json_dict(path).get("v"), 1.0, "first write reads back")
	_check(SaveFileScript.write_json(path, {"v": 2}), "second write succeeds")
	_eq(SaveFileScript.read_json_dict(path).get("v"), 2.0, "second write reads back")
	_check(FileAccess.file_exists(path + ".bak"), "previous file kept as .bak")
	_check(not FileAccess.file_exists(path + ".tmp"), "no .tmp left behind")
	# A torn/corrupt main file must fall back to the last good copy.
	_write_text(path, "{\"v\": 3, \"trunc")
	_eq(SaveFileScript.read_json_dict(path).get("v"), 1.0, "corrupt file falls back to .bak")
	_write_text(path, "")
	_eq(SaveFileScript.read_json_dict(path).get("v"), 1.0, "empty file falls back to .bak")
	_write_text(path, "[1, 2, 3]")
	_eq(SaveFileScript.read_json_dict(path).get("v"), 1.0, "non-object JSON falls back to .bak")
	# Saving over a damaged main file must not replace the good backup with it.
	_write_text(path, "{\"v\": 3, \"trunc")
	_check(SaveFileScript.write_json(path, {"v": 4}), "write over a corrupt file succeeds")
	_eq(SaveFileScript.read_json_dict(path).get("v"), 4.0, "write over a corrupt file reads back")
	var kept_bak = SaveFileScript._parse_file(path + ".bak")
	_check(kept_bak is Dictionary and kept_bak.get("v") == 1.0, "corrupt file is not promoted over the good .bak")
	_check(SaveFileScript.write_json(path, {"v": 5}), "next write succeeds")
	var next_bak = SaveFileScript._parse_file(path + ".bak")
	_check(next_bak is Dictionary and next_bak.get("v") == 4.0, "healthy file becomes the new .bak")
	SaveFileScript.remove(path)
	_check(not SaveFileScript.exists(path), "remove() clears file and backup")
	_check(SaveFileScript.read_json_dict(path).is_empty(), "missing file reads as empty")

# --- GameData: local round trip + damaged values ---

func _test_meta_save() -> void:
	_section = "GameData save/load"
	_reset_meta()
	gd.gold = 1234
	gd.permanent_upgrades["power_core"] = 4
	gd.unlocked_characters = ["vagrant", "pyromancer"]
	gd.selected_character = "pyromancer"
	gd.unlocked_stages = ["forest", "frozen_wastes"]
	gd.selected_stage = "frozen_wastes"
	gd.stages_cleared = {"forest": ["normal", "hard"]}
	gd.difficulty = "hard"
	gd.vibration_enabled = false
	gd.cloud_seen_at = 777.0
	gd.save_data()
	_reset_meta()
	gd.vibration_enabled = true
	gd.load_data()
	_eq(gd.gold, 1234, "gold")
	_eq(gd.permanent_upgrades["power_core"], 4, "upgrade level")
	_eq(typeof(gd.permanent_upgrades["power_core"]), TYPE_INT, "upgrade level stays an int")
	_eq(gd.selected_character, "pyromancer", "selected character")
	_eq(gd.selected_stage, "frozen_wastes", "selected stage")
	_eq(gd.stages_cleared.get("forest"), ["normal", "hard"], "stages_cleared")
	_eq(gd.difficulty, "hard", "difficulty")
	_eq(gd.vibration_enabled, false, "vibration toggle")
	_eq(gd.cloud_seen_at, 777.0, "cloud_seen_at")

	# Wrong types everywhere: must load as defaults, not raise.
	_write_text(META_PATH, JSON.stringify({
		"gold": "lots",
		"permanent_upgrades": [1, 2, 3],
		"selected_character": 7,
		"unlocked_characters": "vagrant",
		"achievements_unlocked": {"a": 1},
		"selected_stage": ["forest"],
		"unlocked_stages": [1, 2, "frozen_wastes", "frozen_wastes"],
		"stages_cleared": {"forest": "normal", "frozen_wastes": ["hard", 5]},
		"difficulty": "impossible",
		"language": 3,
		"bgm_volume": "loud",
		"vibration_enabled": "yes",
		"cloud_seen_at": "now",
	}))
	# From defaults, as at app start (load_data() runs once, in _ready).
	_reset_meta()
	gd.load_data()
	_eq(gd.gold, 0, "bad gold -> 0")
	_eq(gd.permanent_upgrades["power_core"], 0, "bad upgrades -> 0")
	_eq(gd.selected_character, "vagrant", "bad character -> vagrant")
	_eq(gd.unlocked_characters, ["vagrant"], "bad unlocked list -> default")
	_eq(gd.unlocked_stages, ["frozen_wastes", "forest"], "non-string / duplicate stage ids dropped")
	_eq(gd.selected_stage, "forest", "bad stage -> forest")
	_eq(gd.stages_cleared, {"frozen_wastes": ["hard"]}, "bad clear records dropped")
	_eq(gd.difficulty, "normal", "unknown difficulty -> normal")
	_eq(gd.language, "auto", "bad language -> auto")
	_near(gd.bgm_volume, 0.8, 0.001, "bad volume -> default")
	_eq(gd.vibration_enabled, true, "bad vibration flag -> default")
	_eq(gd.cloud_seen_at, 0.0, "bad cloud stamp -> 0")

	_write_text(META_PATH, JSON.stringify({"gold": -50, "permanent_upgrades": {"power_core": 99, "iron_heart": -3}}))
	_reset_meta()
	gd.load_data()
	_eq(gd.gold, 0, "negative gold clamped")
	_eq(gd.permanent_upgrades["power_core"], gd.UPGRADE_MAX_LEVEL, "upgrade level clamped to max")
	_eq(gd.permanent_upgrades["iron_heart"], 0, "negative upgrade level clamped")
	_check(gd.get_upgrade_cost("power_core") == -1, "maxed upgrade reports no cost")
	_reset_meta()
	gd.save_data()

# --- Cloud snapshot: payload contents + merge policy ---

func _test_cloud_merge() -> void:
	_section = "cloud merge"
	_reset_meta()
	gd.gold = 640
	gd.stages_cleared = {"forest": ["normal"]}
	var payload: Dictionary = gd.build_cloud_payload(1000.0)
	for key in ["saved_at", "gold", "permanent_upgrades", "unlocked_characters", "unlocked_stages",
			"stages_cleared", "achievements_unlocked", "selected_character", "selected_stage", "difficulty"]:
		_check(payload.has(key), "payload has '%s'" % key)
	_eq(payload["stages_cleared"], {"forest": ["normal"]}, "payload carries stages_cleared")
	# Through JSON, the way it travels.
	var cloud: Dictionary = JSON.parse_string(JSON.stringify({
		"schema": 1, "saved_at": 1000.0, "gold": 5000,
		"permanent_upgrades": {"power_core": 3, "swift_boots": 1},
		"unlocked_characters": ["vagrant", "pyromancer"],
		"unlocked_stages": ["forest", "frozen_wastes"],
		"stages_cleared": {"forest": ["normal", "hard"], "frozen_wastes": ["normal"]},
		"achievements_unlocked": [],
		"selected_character": "pyromancer", "selected_stage": "frozen_wastes", "difficulty": "hard",
	}))

	# 1. Reinstall: this install has never synced -> take everything.
	_reset_meta()
	gd.gold = 30
	gd.permanent_upgrades["swift_boots"] = 2
	gd.stages_cleared = {"forest": ["nightmare"]}
	gd.apply_cloud_payload(cloud)
	_eq(gd.gold, 5000, "restore: cloud gold adopted")
	_eq(gd.permanent_upgrades["power_core"], 3, "restore: upgrades per-key max (cloud higher)")
	_eq(gd.permanent_upgrades["swift_boots"], 2, "restore: upgrades per-key max (local higher)")
	_check(gd.unlocked_characters.has("pyromancer"), "restore: characters union")
	_check(gd.unlocked_stages.has("frozen_wastes"), "restore: stages union")
	_check((gd.stages_cleared.get("forest", []) as Array).has("hard"), "restore: clear records union (cloud)")
	_check((gd.stages_cleared.get("forest", []) as Array).has("nightmare"), "restore: clear records union (local kept)")
	_check(gd.is_stage_cleared("frozen_wastes", "normal"), "restore: new stage clear record")
	_eq(gd.selected_character, "pyromancer", "restore: selection adopted")
	_eq(gd.difficulty, "hard", "restore: difficulty adopted")
	_eq(gd.cloud_seen_at, 1000.0, "restore: snapshot stamp remembered")
	_eq(SaveFileScript.read_json_dict(META_PATH).get("gold"), 5000.0, "restore: merge persisted")

	# 2. The same snapshot again after spending gold and switching character:
	#    local is newer than a snapshot we already know.
	gd.gold = 200
	gd.selected_character = "vagrant"
	gd.difficulty = "normal"
	gd.apply_cloud_payload(cloud)
	_eq(gd.gold, 200, "known snapshot: spent gold does not come back")
	_eq(gd.selected_character, "vagrant", "known snapshot: selection not reverted")
	_eq(gd.difficulty, "normal", "known snapshot: difficulty not reverted")

	# 3. Our own upload being read back.
	gd.note_cloud_snapshot_written(1500.0)
	_eq(gd.cloud_seen_at, 1500.0, "own upload: stamp recorded")
	_eq(SaveFileScript.read_json_dict(META_PATH).get("cloud_seen_at"), 1500.0, "own upload: stamp persisted")
	var own: Dictionary = cloud.duplicate(true)
	own["saved_at"] = 1500.0
	own["gold"] = 900
	gd.gold = 150
	gd.apply_cloud_payload(own)
	_eq(gd.gold, 150, "own upload: gold stays local")

	# 4. A snapshot newer than anything seen (another device).
	var newer: Dictionary = cloud.duplicate(true)
	newer["saved_at"] = 2000.0
	newer["gold"] = 900
	gd.apply_cloud_payload(newer, false)
	_eq(gd.gold, 900, "newer snapshot: gold max")
	_eq(gd.selected_character, "vagrant", "adopt_selection=false keeps the selection")
	_eq(gd.cloud_seen_at, 2000.0, "newer snapshot: stamp advanced")

	# 5. Garbage in the snapshot must not raise or wipe anything.
	var before_gold: int = gd.gold
	gd.apply_cloud_payload({"saved_at": "soon", "gold": "x", "permanent_upgrades": 5,
		"unlocked_characters": 3, "unlocked_stages": {"a": 1}, "stages_cleared": [1],
		"achievements_unlocked": "all", "selected_character": 9})
	_eq(gd.gold, before_gold, "garbage snapshot: gold untouched")
	_check(gd.unlocked_stages.has("frozen_wastes"), "garbage snapshot: unlocks untouched")
	gd.apply_cloud_payload({})
	_eq(gd.gold, before_gold, "empty snapshot: no-op")

# --- CloudSave: nothing is uploaded before the first load came back ---

func _test_cloud_gate() -> void:
	_section = "cloud load-before-write"
	_reset_meta()
	gd.gold = 10
	gd.save_data()
	_check(not cs.is_synced(), "starts unsynced")
	_check(not cs._can_write(), "no upload before the first load")
	cs.flush()
	_check(cs._dirty, "flush() before the first load keeps the change queued")
	# Failed load (plugin reports null): still gated.
	cs._on_game_loaded(null)
	_check(not cs.is_synced(), "failed load keeps the gate closed")
	# Successful load with data: merged, gate open.
	var snap := FakeSnapshot.new()
	snap.content = JSON.stringify({
		"schema": 1, "saved_at": 3000.0, "gold": 4321,
		"stages_cleared": {"forest": ["normal"]},
		"unlocked_stages": ["forest", "frozen_wastes"],
	}).to_utf8_buffer()
	cs._on_game_loaded(snap)
	_check(cs.is_synced(), "successful load opens the gate")
	_eq(gd.gold, 4321, "loaded snapshot merged into GameData")
	_check(gd.is_stage_cleared("forest", "normal"), "loaded snapshot restores clear records")
	_eq(gd.cloud_seen_at, 3000.0, "loaded snapshot stamp remembered")
	# Empty snapshot (new player): nothing merged, no error.
	var before: int = gd.gold
	cs._on_game_loaded(FakeSnapshot.new())
	_eq(gd.gold, before, "empty snapshot merges nothing")
	_check(cs.is_synced(), "empty snapshot still counts as a completed load")

# --- project.godot / export_presets.cfg ---

func _test_project_consistency() -> void:
	_section = "project"
	var version := String(ProjectSettings.get_setting("application/config/version", ""))
	_check(version != "", "application/config/version is set")
	var presets := ConfigFile.new()
	_eq(presets.load("res://export_presets.cfg"), OK, "export_presets.cfg loads")
	var android_presets := 0
	for section in presets.get_sections():
		if not section.ends_with(".options") and String(presets.get_value(section, "platform", "")) == "Android":
			android_presets += 1
			var opts: String = section + ".options"
			_eq(String(presets.get_value(opts, "version/name", "")), version,
				"%s version/name matches project version" % section)
			_eq(presets.get_value(opts, "permissions/vibrate", false), true,
				"%s grants VIBRATE (Settings > Vibration)" % section)
	_eq(android_presets, 2, "both Android presets checked")
	_eq(load("res://scripts/core/GameRoot.gd").get_script_constant_map().get("SPEED_RUNNER_SECONDS"), 180.0,
		"speed_runner threshold is 3 minutes")

# --- Localization: no key without both languages; fixed strings ---

func _test_localization() -> void:
	_section = "localization"
	var strings: Dictionary = loc.get_script().get_script_constant_map()["STRINGS"]
	var incomplete: Array = []
	for key in strings:
		var entry: Dictionary = strings[key]
		if String(entry.get("en", "")) == "" or String(entry.get("ko", "")) == "":
			incomplete.append(key)
	_check(incomplete.is_empty(), "keys missing a language: %s" % str(incomplete))
	var previous: String = String(loc.get("current_lang"))
	loc.set("current_lang", "ko")
	for weapon_name in _evolution_rules:
		var rule: Dictionary = _evolution_rules[weapon_name]
		_check(EvolutionsScript.display_name(weapon_name) != String(rule["evolved_name"]),
			"evolved name of %s is translated" % weapon_name)
		_check(EvolutionsScript.display_desc(weapon_name) != String(rule["desc"]),
			"evolved description of %s is translated" % weapon_name)
	var level_up_script: Script = load("res://scripts/ui/LevelUpUI.gd")
	var passive_data: Dictionary = level_up_script.get_script_constant_map()["PASSIVE_DATA"]
	for pkey in passive_data:
		var line_key := String(passive_data[pkey].get("per_level_key", ""))
		_check(strings.has(line_key), "passive %s has a per-level line key" % pkey)
	_eq(level_up_script.weapon_display_name("Moon Dagger"), String(strings["weapon_moon_dagger"]["ko"]),
		"weapon key resolves to its Korean name")
	var summary: String = load("res://scripts/core/Characters.gd").stat_summary("vagrant")
	_check(summary.find("SPD") < 0 and summary.find("Magnet") < 0, "character stat line is translated: %s" % summary)
	loc.set("current_lang", previous)

# --- Run in progress: capture -> commit -> load -> resume ---

func _weapon(wm: Node, weapon_name: String) -> Node:
	for w in wm.weapons:
		if String(w.weapon_name) == weapon_name:
			return w
	return null

func _weapon_snapshot(wm: Node) -> Dictionary:
	var out: Dictionary = {}
	for w in wm.weapons:
		var entry: Dictionary = {
			"level": int(w.level),
			"evolved": bool(w.evolved),
			"base_damage": int(w.base_damage),
			"base_cooldown": float(w.base_cooldown),
			"damage_multiplier": float(w.damage_multiplier),
			"cooldown_multiplier": float(w.cooldown_multiplier),
		}
		for prop in ["orb_count", "orbit_radius", "orbit_speed", "explosion_radius",
				"explosion_count", "spike_count", "needle_count"]:
			if prop in w:
				entry[prop] = w.get(prop)
		if "_orbs" in w:
			entry["orb_nodes"] = (w.get("_orbs") as Array).size()
		out[String(w.weapon_name)] = entry
	return out

# Builds a mid-run state worth saving on a fresh GameRoot.
func _build_run(gr: Node) -> void:
	var player = gr.player
	var wm = player.weapon_manager
	for weapon_name in ["Spirit Orb", "Fire Wisp", "Thorn Ring", "Star Needle"]:
		wm.add_weapon(gr._create_weapon_by_name(weapon_name))
	for _i in range(3):
		wm.apply_passive("battle_focus")
		wm.apply_passive("magnet_charm")
	wm.apply_passive("power_core")
	wm.apply_passive("iron_heart")
	wm.apply_passive("swift_boots")
	for spec in [["Moon Dagger", 4], ["Spirit Orb", 4], ["Fire Wisp", 5], ["Thorn Ring", 2], ["Star Needle", 3]]:
		for _i in range(int(spec[1])):
			wm.upgrade_weapon(String(spec[0]))
	wm.evolve_weapon("Moon Dagger")
	wm.evolve_weapon("Spirit Orb")
	player.current_level = 9
	player.current_xp = 11
	player.kill_count = 137
	player.session_gold = 88
	player.current_hp = 61
	player.global_position = Vector2(140.0, -220.0)
	player.character_passive.apply_state({"stacks": 2, "stack_remaining": 6.0, "kill_progress": 3})
	gr.wave_manager._elapsed = 150.0
	gr._survival_time = 150.0
	gr._run_evolved = true
	gr._revive_used = true
	gr._banked_gold = 20

func _test_run_round_trip() -> void:
	_section = "run resume"
	_reset_meta()
	gd.save_data()
	rp.clear()
	var gr: Node = await _goto(GAME_SCENE)
	_check(gr != null and gr.get("player") != null, "GameRoot loads")
	_build_run(gr)
	gr.level_up_ui.rerolls_left = 1
	gr._chests_opened = 2
	gr.moon_burst.restore(17, 3)
	var expected_weapons: Dictionary = _weapon_snapshot(gr.player.weapon_manager)
	var expected_passives: Dictionary = (gr.player.weapon_manager.passives as Dictionary).duplicate()
	var expected_speed: float = gr.player.move_speed
	var expected_radius: float = gr.player.xp_radius
	var expected_max_hp: int = gr.player.max_hp
	_eq(expected_weapons["Spirit Orb"]["orb_count"], 6, "fixture: evolved Lv5 Spirit Orb has 6 orbs")
	_eq(expected_weapons["Thorn Ring"]["spike_count"], 12, "fixture: Lv3 Thorn Ring has 12 spikes")
	_eq(gr.level_up_ui.get_pending_count(), 0, "fixture: no level-up pending")
	rp.capture_from(gr)
	_check(rp.commit(), "run save written")
	_check(rp.has_save(), "has_save() after commit")
	var summary: Dictionary = rp.get_save_summary()
	_eq(summary.get("level"), 9, "summary level")
	_eq(summary.get("unbanked_gold"), 68, "summary: gold not banked yet (88 - 20)")

	# --- resume #1: nothing pending -> no cards, no pause ---
	gr = await _goto(GAME_SCENE)
	var player = gr.player
	var wm = player.weapon_manager
	_check(not gr.level_up_ui.visible, "resume does not open level-up cards (free upgrade bug)")
	_check(not paused, "resume does not pause the game")
	_eq(player.current_level, 9, "level")
	_eq(player.current_xp, 11, "xp")
	_eq(player.kill_count, 137, "kill count")
	_eq(player.session_gold, 88, "session gold")
	_eq(player.max_hp, expected_max_hp, "max hp")
	_check(player.current_hp <= 61 and player.current_hp > 0, "current hp restored (61, got %d)" % player.current_hp)
	_near(player.move_speed, expected_speed, 0.001, "move speed")
	_near(player.xp_radius, expected_radius, 0.001, "xp radius")
	_eq(wm.passives, expected_passives, "passive levels")
	var got_weapons: Dictionary = _weapon_snapshot(wm)
	_eq(got_weapons.keys().size(), expected_weapons.keys().size(), "weapon count")
	for weapon_name in expected_weapons:
		_check(got_weapons.has(weapon_name), "weapon %s restored" % weapon_name)
		if not got_weapons.has(weapon_name):
			continue
		var want: Dictionary = expected_weapons[weapon_name]
		var got: Dictionary = got_weapons[weapon_name]
		for prop in want:
			if want[prop] is float:
				_near(float(got.get(prop, -1.0)), float(want[prop]), 0.0001, "%s.%s" % [weapon_name, prop])
			else:
				_eq(got.get(prop), want[prop], "%s.%s" % [weapon_name, prop])
	var passive_state: Dictionary = player.character_passive.get_state()
	_eq(passive_state.get("stacks"), 2, "Blade Dance stacks restored (not fed the whole kill total)")
	_eq(passive_state.get("kill_progress"), 3, "Blade Dance kill progress restored")
	_near(float(passive_state.get("stack_remaining", 0.0)), 6.0, 1.5, "Blade Dance timer restored")
	_near(wm.passive_damage_mult, 1.10, 0.0001, "passive damage multiplier matches the stacks")
	_near(gr.wave_manager._elapsed, 150.0, 1.5, "wave timer")
	_near(gr._survival_time, 150.0, 1.5, "survival time")
	_eq(gr.wave_manager._mini_boss_idx, 2, "mini-bosses already passed are not re-fired")
	_eq(gr._banked_gold, 20, "banked gold restored")
	_eq(gr._revive_used, true, "revive flag restored")
	_eq(gr._run_evolved, true, "evolved flag restored")
	_eq(gr._unbanked_gold(), 68, "only the unbanked part is still owed")
	_eq(gr.level_up_ui.rerolls_left, 1, "rerolls left restored")
	_eq(gr._chests_opened, 2, "opened chests restored")
	_eq(gr.moon_burst.charge, 17, "moon charge restored")
	_eq(gr.moon_burst.uses, 3, "moon uses restored")

	# --- resume #2: two level-ups were waiting when the run was saved ---
	gr.level_up_ui.show_for_player(gr.player)
	gr.level_up_ui.show_for_player(gr.player)
	_eq(gr.level_up_ui.get_pending_count(), 2, "fixture: two level-ups pending")
	var level_before: int = gr.player.current_level
	rp.capture_from(gr)
	rp.commit()
	gr = await _goto(GAME_SCENE)
	_check(gr.level_up_ui.visible, "pending level-ups are offered again on resume")
	_eq(gr.level_up_ui.get_pending_count(), 2, "exactly the saved number of level-ups, no more")
	_eq(gr.player.current_level, level_before, "level unchanged by resume")
	_check(paused, "cards pause the game")

	# One touch = one pick: the same release arrives as ScreenTouch and as an
	# emulated mouse button.
	var lui = gr.level_up_ui
	lui._shown_at_msec = Time.get_ticks_msec() - 1000
	lui._on_card_selected(0)
	lui._on_card_selected(0)
	_eq(lui.get_pending_count(), 1, "second select in the same touch is ignored")
	await process_frame
	await process_frame
	_check(lui.visible, "next card set is shown")
	lui._shown_at_msec = Time.get_ticks_msec()
	lui._on_card_selected(0)
	_eq(lui.get_pending_count(), 1, "a tap right after the cards appear is ignored (debounce)")
	lui._on_card_selected(0, true)
	_eq(lui.get_pending_count(), 0, "last pending level-up resolved")
	_check(not lui.visible, "cards close")
	_check(not paused, "game resumes after the last pick")
	lui._on_card_selected(0, true)
	_eq(lui.get_pending_count(), 0, "select with no cards on screen does nothing")

	# --- boss: respawns on resume unless it was already beaten ---
	var wave = gr.wave_manager
	var boss_time: float = float(wave._boss_time)
	wave._elapsed = boss_time + 5.0
	wave._boss_spawned = true
	wave.boss_defeated = false
	gr._survival_time = boss_time + 5.0
	rp.capture_from(gr)
	rp.commit()
	gr = await _goto(GAME_SCENE)
	await _wait_until(func(): return bool(gr.wave_manager._boss_spawned), 3.0)
	_check(bool(gr.wave_manager._boss_spawned), "boss is spawned again after a resume past boss time")
	_check(not bool(gr.wave_manager.boss_defeated), "boss not marked defeated")
	gr.wave_manager.boss_defeated = true
	rp.capture_from(gr)
	rp.commit()
	_eq(rp.load_save().get("boss_defeated"), true, "boss_defeated saved")
	gr.wave_manager.restore_state(boss_time + 5.0, true)
	_check(bool(gr.wave_manager._boss_spawned), "a beaten boss is not spawned again")
	# Saves from before `boss_defeated` existed fall back to the boss_killed flag.
	var old_save: Dictionary = rp.load_save()
	old_save.erase("boss_defeated")
	old_save.erase("character_passive")
	old_save.erase("pending_level_ups")
	(old_save["run_flags"] as Dictionary).erase("banked_gold")
	(old_save["run_flags"] as Dictionary)["boss_killed"] = true
	SaveFileScript.write_json(RUN_PATH, old_save)
	gr = await _goto(GAME_SCENE)
	_check(bool(gr.wave_manager.boss_defeated), "old save: boss_killed flag is honoured")
	_eq(gr._banked_gold, 0, "old save: banked gold defaults to 0")
	_check(not gr.level_up_ui.visible, "old save: no cards on resume")
	_eq(gr.player.weapon_manager.weapons.size(), 5, "old save: weapons restored")

	# --- damaged run save: start clean instead of crashing ---
	_write_text(RUN_PATH, "{\"schema\": 1, \"player\": \"oops\"")
	_write_text(RUN_PATH + ".bak", "not json")
	_check(rp.load_save().is_empty(), "damaged run save reads as no save")
	_check(rp.get_save_summary().is_empty(), "damaged run save has no summary")
	rp.clear()
	_check(not rp.has_save(), "clear() removes the run save")

# --- Rules checked on a live run ---

func _on_test_enemy_died(_xp: int, _gold: int, _pos: Vector2) -> void:
	_died_count += 1

func _test_run_rules() -> void:
	_section = "run rules"
	_reset_meta()
	rp.clear()
	var gr: Node = await _goto(GAME_SCENE)

	# speed_runner: "under 3 minutes" used to be checked against 126 s.
	gd.achievements_unlocked.erase("speed_runner")
	gr._survival_time = 150.0
	gr._on_player_leveled_up(10)
	_check(gd.has_achievement("speed_runner"), "Level 10 at 2:30 unlocks speed_runner")
	gr.level_up_ui._on_card_selected(0, true)
	gd.achievements_unlocked.erase("speed_runner")
	gr._survival_time = 181.0
	gr._on_player_leveled_up(10)
	_check(not gd.has_achievement("speed_runner"), "Level 10 at 3:01 does not")
	gd.achievements_unlocked.append("speed_runner")

	# Level-up cards own the pause: coming back from the background must not
	# stack the pause menu on top, and closing a pause menu must not unpause.
	_check(gr.level_up_ui.visible and paused, "fixture: cards up, game paused")
	gr._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_check(not gr._pause_open, "app resume with cards up does not open the pause menu")
	gr._open_pause_menu()
	gr._close_pause_menu()
	_check(paused, "closing the pause menu keeps the level-up pause")
	gr.level_up_ui._on_card_selected(0, true)
	_check(not paused, "last pick unpauses")
	gr._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_check(gr._pause_open and paused, "app resume during play opens the pause menu")
	gr._close_pause_menu()
	_check(not gr._pause_open and not paused, "closing it resumes play")

	# One death per enemy, even with two hits in the same frame.
	for scene_path in ["res://scenes/enemies/EnemySlime.tscn", "res://scenes/enemies/EnemySplitter.tscn"]:
		var enemy: Node = (load(scene_path) as PackedScene).instantiate()
		gr.add_child(enemy)
		enemy.global_position = gr.player.global_position + Vector2(4000.0, 0.0)
		enemy.died.connect(_on_test_enemy_died)
		_died_count = 0
		var enemies_before: int = get_nodes_in_group("enemies").size()
		enemy.take_damage(999999)
		var enemies_after_first: int = get_nodes_in_group("enemies").size()
		enemy.take_damage(999999)
		_eq(_died_count, 1, "%s emits died once" % scene_path.get_file())
		_eq(get_nodes_in_group("enemies").size(), enemies_after_first,
			"%s: second hit spawns nothing more (before=%d)" % [scene_path.get_file(), enemies_before])

	# Run gold is added to the meta save as a difference, any number of times.
	var gold_before: int = gd.gold
	gr.player.session_gold = 120
	gr._commit_run_results()
	gr._commit_run_results()
	_eq(gd.gold, gold_before + 120, "committing twice banks the run once")
	gr._double_gold_used = true
	gr._commit_run_results()
	gr._commit_run_results()
	_eq(gd.gold, gold_before + 240, "Double Gold adds only the second half")
	gr.player.session_gold = 130
	_eq(gr._unbanked_gold(), 20, "gold earned after a revive is the only part owed")

	# Static helper used by the menu for a saved run.
	_eq(RunPersistScript.unbanked_gold({"player": {"session_gold": 100}, "run_flags": {}}), 100, "unbanked: plain")
	_eq(RunPersistScript.unbanked_gold({"player": {"session_gold": 100},
		"run_flags": {"double_gold_used": true, "banked_gold": 150}}), 50, "unbanked: doubled minus banked")
	_eq(RunPersistScript.unbanked_gold({"player": {"session_gold": 10},
		"run_flags": {"banked_gold": 40}}), 0, "unbanked: never negative")
	_eq(RunPersistScript.unbanked_gold({"player": "x", "run_flags": []}), 0, "unbanked: damaged save")

# --- Dying banks the run when the result panel opens ---

func _test_result_banking() -> void:
	_section = "result banking"
	_reset_meta()
	rp.clear()
	var gr: Node = await _goto(GAME_SCENE)
	gr.player.session_gold = 64
	rp.capture_from(gr)
	rp.commit()
	var gold_before: int = gd.gold
	gr.player._invincible_timer = 0.0
	gr.player.apply_damage(999999)
	_check(gr._is_game_over, "player death ends the run")
	_check(not rp.has_save(), "run save dropped at death")
	var xp_before: int = gr.player.current_xp
	var level_before: int = gr.player.current_level
	await _wait_until(func(): return gr.result_panel.visible, 5.0)
	_check(gr.result_panel.visible, "result panel opens")
	_check(not gr.level_up_ui.visible, "no level-up cards while down")
	_eq(gr.player.current_xp, xp_before, "no XP picked up while down")
	_eq(gr.player.current_level, level_before, "no level gained while down")
	_eq(gd.gold, gold_before + 64, "run gold is banked when the result opens")
	_eq(SaveFileScript.read_json_dict(META_PATH).get("gold"), float(gold_before + 64), "…and already on disk")
	gr._commit_run_results()
	_eq(gd.gold, gold_before + 64, "leaving the result screen banks nothing twice")

# --- Main menu: "Start" asks before dropping a saved run, and keeps its gold ---

func _test_menu_discard() -> void:
	_section = "menu discard"
	_reset_meta()
	rp.clear()
	var gr: Node = await _goto(GAME_SCENE)
	gr.player.session_gold = 45
	gr.player.current_level = 4
	rp.capture_from(gr)
	rp.commit()
	var gold_before: int = gd.gold
	var menu: Node = await _goto(MENU_SCENE)
	_check(menu._resume_btn.get_parent().visible, "resume button shown")
	menu._on_play_pressed()
	_check(is_instance_valid(menu._dialog_layer), "Start with a saved run opens a confirm dialog")
	_check(rp.has_save(), "saved run untouched while the dialog is open")
	_eq(gd.gold, gold_before, "no gold moved yet")
	var body: Label = menu._dialog_layer.find_child("Body", true, false) as Label
	var gold_line: String = String(loc.tr_key("resume_run_discard_gold_fmt")) % 45
	_check(body != null and body.text.find(gold_line) >= 0, "dialog names the gold that will be kept")
	_check(body != null and body.text.find(String(loc.tr_key("resume_run_discard"))) >= 0,
		"dialog shows the discard warning")
	# Language switch repaints the resume button and drops the stale dialog.
	var previous: String = String(loc.get("current_lang"))
	var other: String = "en" if previous == "ko" else "ko"
	loc.set_language(other)
	var strings: Dictionary = loc.get_script().get_script_constant_map()["STRINGS"]
	_eq(menu._resume_btn.text, String(strings["btn_resume_run"][other]), "resume button follows the language")
	await process_frame
	_check(not is_instance_valid(menu._dialog_layer), "open dialog closed on language change")
	loc.set_language(previous)
	# Cancel keeps everything.
	menu._on_play_pressed()
	(menu._dialog_layer.find_child("BtnCancel", true, false) as Button).pressed.emit()
	await process_frame
	_check(not is_instance_valid(menu._dialog_layer), "cancel closes the dialog")
	_check(rp.has_save(), "cancel keeps the saved run")
	# Android Back closes the dialog instead of stacking the quit dialog.
	menu._on_play_pressed()
	menu._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await process_frame
	_check(not is_instance_valid(menu._dialog_layer), "Back closes the dialog")
	# Confirm: run dropped, its gold banked, a fresh run starts.
	menu._on_play_pressed()
	(menu._dialog_layer.find_child("BtnConfirm", true, false) as Button).pressed.emit()
	_check(not rp.has_save(), "confirm drops the saved run")
	_eq(gd.gold, gold_before + 45, "confirm banks the gold of the dropped run")
	await _wait_until(func(): return current_scene != null and current_scene.scene_file_path == GAME_SCENE, 6.0)
	_check(current_scene != null and current_scene.scene_file_path == GAME_SCENE, "a new run starts")
	await process_frame
	if current_scene != null and current_scene.get("player") != null:
		_eq(current_scene.player.current_level, 1, "new run starts at level 1")
		_eq(current_scene.player.session_gold, 0, "new run starts with no gold")
	# Without a saved run, Start goes straight in (no dialog).
	await _wait_transition_idle()
	menu = await _goto(MENU_SCENE)
	_check(not menu._resume_btn.get_parent().visible, "no resume button without a save")
	menu._on_play_pressed()
	_check(not is_instance_valid(menu._dialog_layer), "no dialog without a saved run")
	await _wait_until(func(): return current_scene != null and current_scene.scene_file_path == GAME_SCENE, 6.0)
	_check(current_scene != null and current_scene.scene_file_path == GAME_SCENE, "Start without a saved run starts a run")
	await _wait_transition_idle()

# --- Credits: current version, nothing left from the old screen ---

func _test_credits() -> void:
	_section = "credits"
	var credits: Node = await _goto(CREDITS_SCENE)
	var version := String(ProjectSettings.get_setting("application/config/version", ""))
	_eq(credits.version_label.text, "v" + version, "credits show the project version")
	var all_text: String = ""
	for node in credits.find_children("*", "Label", true, false):
		_check((node as Label).text.strip_edges() != "", "label %s has text" % node.name)
		all_text += (node as Label).text + "\n"
	for stale in ["0.5.0", "4.2.2", "Sprites: Kenney"]:
		_check(all_text.find(stale) < 0, "credits no longer say '%s'" % stale)
	var engine: Dictionary = Engine.get_version_info()
	_check(all_text.find("%d.%d" % [int(engine["major"]), int(engine["minor"])]) >= 0, "credits name the running engine version")
	_check(String(credits.PRIVACY_URL).begins_with("https://"), "privacy policy link is https")
	_check((credits.btn_privacy as Button).text != "", "privacy button has a label")

# --- chests, evolutions and the moon burst ---

func _test_battle_rewards() -> void:
	_section = "battle rewards"
	_reset_meta()
	rp.clear()
	var gr: Node = await _goto(GAME_SCENE)
	var wm = gr.player.weapon_manager
	for weapon_name in ["Fire Wisp", "Thorn Ring", "Star Needle"]:
		gr._on_upgrade_chosen("new:" + weapon_name)
	# An evolution that is due comes out of the chest first.
	for _i in range(4):
		gr._on_upgrade_chosen("up:Fire Wisp")
	for _i in range(3):
		gr._on_upgrade_chosen("passive:power_core")
	_eq(gr._pick_chest_upgrade(), "evolve:Fire Wisp", "a due evolution is what the chest gives")
	for weapon_name in ["Fire Wisp", "Thorn Ring", "Star Needle"]:
		gr._on_upgrade_chosen("evolve:" + weapon_name)
		_check(_weapon(wm, weapon_name).evolved, "%s evolves" % weapon_name)
		_check(gr._describe_upgrade("evolve:" + weapon_name)["title"] != "", "%s has an evolved name" % weapon_name)
	_check(not String(gr._pick_chest_upgrade()).contains("Fire Wisp"), "an evolved weapon is not offered again")

	var gold_before: int = gr.player.session_gold
	gr._open_chest()
	_check(gr.chest_ui.visible and paused, "the chest pauses the battle")
	_eq(gr.chest_ui._rewards.size(), 4, "the first chest holds three upgrades and gold")
	_check(gr.player.session_gold > gold_before, "chest gold is added at once")
	gr.chest_ui._close()
	_check(not paused, "closing the chest resumes the battle")

	var burst = gr.moon_burst
	burst.restore(0, 0)
	for _i in range(burst.cost() + 5):
		burst.add_kill()
	_check(burst.is_ready(), "kills fill the moon")
	_eq(burst.charge, burst.cost(), "a full moon does not overfill")
	var first_cost: int = burst.cost()
	burst.fire()
	_eq(burst.charge, 0, "the burst empties the moon")
	_check(burst.cost() > first_cost, "the next burst costs more")
	rp.clear()
