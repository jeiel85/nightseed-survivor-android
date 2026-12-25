extends Node

## Cloud backup for meta progress via Play Games Services Snapshots (v0.29.0).
##
## Wraps PlayGamesSnapshotsClient so the rest of the code never imports the PGS
## addon directly. On non-Android platforms or when PGS isn't signed in, every
## operation is a silent no-op — the local user://save_data.json file remains
## the source of truth.
##
## Order of operations (v0.38.0):
##   1. Load first. Once the plugin is ready and the player is signed in, the
##      snapshot is loaded and merged into GameData (apply_cloud_payload).
##      Sign-in is asynchronous, so this is retried from the tick timer rather
##      than attempted once from the first menu frame.
##   2. Write only after that. Until a load has come back, nothing is uploaded:
##      a fresh install used to push its empty state over the player's real
##      snapshot as soon as anything was saved locally.
##   3. Merge policy lives in GameData.apply_cloud_payload(): unlocks/upgrades
##      union-or-max, gold and selection only from a snapshot that is news to
##      this install. The cloud snapshot is for restore-on-reinstall, not
##      live multi-device sync.
##
## We do NOT cloud-save the run-in-progress save (RunPersist) — that's
## device-local by nature and changes too often to be worth the PGS quota.

signal cloud_loaded(meta: Dictionary)
signal cloud_saved(success: bool)

const SnapshotsClientScript = preload("res://addons/GodotPlayGameServices/scripts/snapshots/snapshots_client.gd")
const SNAPSHOT_NAME := "nightseed_meta"
const SNAPSHOT_DESC := "Nightseed Survivor — meta progress"
const RUN_SCENE_PATH := "res://scenes/main/GameRoot.tscn"

var _client: Node = null
var _supported: bool = false
var _retry_count: int = 0
# Debounce: avoid hitting PGS on every coin pickup. We coalesce writes to one
# every ~10s, and flush immediately when the app backgrounds (NOTIFICATION_
# APPLICATION_PAUSED in MainMenu / GameRoot).
var _dirty: bool = false
var _last_save_ts: float = 0.0
const SAVE_THROTTLE_SECONDS := 10.0

# Load-before-write gate. `_initial_load_done` flips only when Play Games has
# actually answered (a snapshot, or a freshly created empty one). A failed or
# unanswered load leaves it false, so the device keeps its hands off the cloud
# copy and tries again later.
var _initial_load_done: bool = false
var _load_in_flight: bool = false
var _load_started_ts: float = 0.0
var _next_load_ts: float = 0.0
var _load_retry_delay: float = LOAD_RETRY_MIN_SECONDS
const LOAD_TIMEOUT_SECONDS := 20.0
const LOAD_RETRY_MIN_SECONDS := 15.0
const LOAD_RETRY_MAX_SECONDS := 120.0

func _ready() -> void:
	if OS.get_name() != "Android":
		return
	# LeaderboardManager initializes the PGS plugin first. We piggy-back on
	# its is_supported() once it's ready by polling on the next idle frame.
	call_deferred("_init_client")
	# Drives the initial load (waits for sign-in) and the throttled writes.
	var t := Timer.new()
	t.wait_time = 1.0
	t.autostart = true
	t.timeout.connect(_on_tick)
	add_child(t)

func _init_client() -> void:
	# LeaderboardManager owns the plugin handle. Wait for it to be ready.
	if not is_instance_valid(LeaderboardManager) or not LeaderboardManager.is_supported():
		# Try again next frame — the autoload order isn't strictly guaranteed
		# and PGS init is deferred. After ~3s give up silently.
		if _retry_count < 30:
			_retry_count += 1
			call_deferred("_init_client")
		return
	_client = SnapshotsClientScript.new()
	_client.name = "SnapshotsClient"
	add_child(_client)
	_client.game_saved.connect(_on_game_saved)
	_client.game_loaded.connect(_on_game_loaded)
	_client.conflict_emitted.connect(_on_conflict)
	_supported = true

# --- Public API ---

func is_supported() -> bool:
	return _supported and LeaderboardManager.is_signed_in()

## True once the cloud copy has been read and merged — the point from which
## this device is allowed to upload.
func is_synced() -> bool:
	return _initial_load_done

func request_load() -> void:
	# Asks the cloud for the latest meta snapshot. The merge into GameData is
	# done here; listeners get cloud_loaded(meta) afterwards to refresh their
	# labels — an empty dict means "nothing was merged".
	if not is_supported() or _client == null:
		cloud_loaded.emit({})
		return
	if _load_in_flight:
		return
	_start_load()

func mark_dirty() -> void:
	_dirty = true

func flush() -> void:
	# Immediate write — call when the app is about to background and we can't
	# afford to wait for the next throttle tick.
	if not _dirty or not _can_write():
		return
	_save_now()

# --- Internals ---

func _can_write() -> bool:
	return _initial_load_done and _client != null and is_supported()

func _on_tick() -> void:
	var now := Time.get_unix_time_from_system()
	if _load_in_flight and now - _load_started_ts > LOAD_TIMEOUT_SECONDS:
		# Play Games never answered (the plugin reports some failures only to
		# logcat). Treat as failed and schedule another attempt.
		_load_failed()
	if not _initial_load_done:
		if is_supported() and _client != null and not _load_in_flight and now >= _next_load_ts:
			_start_load()
		return
	if not _dirty or now - _last_save_ts < SAVE_THROTTLE_SECONDS:
		return
	if _can_write():
		_save_now()

func _start_load() -> void:
	_load_in_flight = true
	_load_started_ts = Time.get_unix_time_from_system()
	# create_if_not_found = true: a player without a snapshot gets an empty
	# one back (-> "nothing to merge, uploads may start"), which a failed load
	# (null / no answer) can then be told apart from.
	_client.load_game(SNAPSHOT_NAME, true)

func _load_failed() -> void:
	_load_in_flight = false
	_next_load_ts = Time.get_unix_time_from_system() + _load_retry_delay
	_load_retry_delay = minf(_load_retry_delay * 2.0, LOAD_RETRY_MAX_SECONDS)

func _save_now() -> void:
	if _client == null:
		return
	var saved_at := Time.get_unix_time_from_system()
	var payload: String = JSON.stringify(GameData.build_cloud_payload(saved_at))
	_last_save_ts = saved_at
	_dirty = false
	# Remember the stamp before handing over, so this snapshot is recognised
	# as our own when it is loaded back.
	GameData.note_cloud_snapshot_written(saved_at)
	_client.save_game(SNAPSHOT_NAME, SNAPSHOT_DESC, payload.to_utf8_buffer(), 0, GameData.gold)

func _on_game_saved(success: bool, _name: String, _desc: String) -> void:
	if not success:
		# Keep the change queued; the throttle spaces out the retries.
		_dirty = true
	cloud_saved.emit(success)

func _on_game_loaded(snapshot) -> void:
	if snapshot == null:
		# The plugin reports a failed open as "no data". Not proof that the
		# cloud is empty — stay gated and retry.
		_load_failed()
		cloud_loaded.emit({})
		return
	_load_in_flight = false
	_load_retry_delay = LOAD_RETRY_MIN_SECONDS
	var was_first_load: bool = not _initial_load_done
	_initial_load_done = true
	var meta: Dictionary = _merge_snapshot(snapshot)
	if was_first_load and not meta.is_empty():
		# Local may now hold more than the snapshot (union with what this
		# install already had) — make sure that reaches the cloud.
		_dirty = true
	cloud_loaded.emit(meta)

func _on_conflict(conflict) -> void:
	# Two diverged copies. Every field merges by union/max, so taking both in
	# is safe; the plugin's own resolution policy settles the snapshot itself.
	_load_in_flight = false
	_initial_load_done = true
	var merged: Dictionary = {}
	if conflict != null:
		for snapshot in [conflict.server_snapshot, conflict.conflicting_snapshot]:
			var meta: Dictionary = _merge_snapshot(snapshot)
			if not meta.is_empty():
				merged = meta
	_dirty = true
	cloud_loaded.emit(merged)

# Parses one snapshot and merges it into GameData. Returns the parsed meta,
# or {} when the snapshot holds nothing usable (new/empty/corrupt).
func _merge_snapshot(snapshot) -> Dictionary:
	if snapshot == null:
		return {}
	var content: PackedByteArray = snapshot.content
	if content.is_empty():
		return {}
	# JSON.new().parse() instead of JSON.parse_string(): the latter logs an
	# engine error for a snapshot that is not valid JSON.
	var json := JSON.new()
	if json.parse(content.get_string_from_utf8()) != OK:
		return {}
	var parsed = json.data
	if not (parsed is Dictionary) or (parsed as Dictionary).is_empty():
		return {}
	GameData.apply_cloud_payload(parsed, not _run_on_screen())
	return parsed

# The selection (character/stage/difficulty) feeds the run in progress — its
# leaderboard, clear record and next-goal text — so it is not swapped mid-run.
func _run_on_screen() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.scene_file_path == RUN_SCENE_PATH
