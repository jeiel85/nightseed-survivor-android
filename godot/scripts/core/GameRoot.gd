extends Node2D

const XP_GEM_SCENE := preload("res://scenes/pickups/XPGem.tscn")
const GOLD_COIN_SCENE := preload("res://scenes/pickups/GoldCoin.tscn")

# Result-panel artwork (Phase UI-5). Loaded with the same graceful-fallback
# idiom as LevelUpUI/MainMenu: missing texture → the procedural look stays.
const RESULT_BANNER_PATH     := "res://assets/sprites/ui/panel/banner_stage_clear.png"
const RESULT_PANEL_TEX_PATH  := "res://assets/sprites/ui/panel/panel_card_dark.9.png"
const RESULT_GOLD_ICON_PATH  := "res://assets/sprites/ui/icon_reward/icon_reward_coins.png"

@onready var player: Player = $Player
@onready var hud: HUD = $HUD
@onready var enemy_spawner: EnemySpawner = $EnemySpawner
@onready var wave_manager: WaveManager = $WaveManager
@onready var level_up_ui: LevelUpUI = $LevelUpUI
@onready var story_banner: StoryBanner = $StoryBanner
@onready var background_rect: ColorRect = $Background
@onready var ground_tiler: BackgroundTiler = $GroundTiler
@onready var result_panel: CanvasLayer = $ResultPanel
@onready var result_backdrop: ColorRect = $ResultPanel/Backdrop
@onready var result_panel_box: PanelContainer = $ResultPanel/Panel
@onready var result_title: Label = $ResultPanel/Panel/VBox/TitleWrap/Title
@onready var result_title_banner: TextureRect = $ResultPanel/Panel/VBox/TitleWrap/TitleBanner
@onready var result_subtitle: Label = $ResultPanel/Panel/VBox/Subtitle
@onready var result_stats: Label = $ResultPanel/Panel/VBox/Stats
@onready var result_gold_icon: TextureRect = $ResultPanel/Panel/VBox/GoldRow/GoldIcon
@onready var result_gold_label: Label = $ResultPanel/Panel/VBox/GoldRow/GoldLabel
@onready var result_next_goal: Label = $ResultPanel/Panel/VBox/NextGoal
@onready var result_achievements: Label = $ResultPanel/Panel/VBox/Achievements
@onready var btn_revive: Button = $ResultPanel/Panel/VBox/BtnRevive
@onready var btn_double_gold: Button = $ResultPanel/Panel/VBox/BtnDoubleGold
@onready var btn_restart: Button = $ResultPanel/Panel/VBox/BtnRestart
@onready var btn_menu: Button = $ResultPanel/Panel/VBox/BtnMenu

var _survival_time: float = 0.0
var _total_time: float = 300.0
var _is_game_over: bool = false
var _is_victory: bool = false

var _run_damage_taken_at_lv5: bool = false
var _run_lv5_locked: bool = false
var _run_evolved: bool = false
var _run_boss_killed: bool = false
var _last_seen_hp: int = -1
var _newly_unlocked_achievements: Array = []

# One-shot first-clear gold bonuses by difficulty. Stage auto-unlock fires
# regardless of difficulty (the first clear on ANY difficulty unlocks next).
const FIRST_CLEAR_BONUS: Dictionary = {
	"normal": 0,
	"hard": 500,
	"nightmare": 1000,
}

# Stage clear bookkeeping for the result panel.
var _newly_unlocked_stage: String = ""
var _newly_first_clear_diff: String = ""
var _first_clear_bonus_gold: int = 0
var _newly_finished_campaign: bool = false

# Rewarded-ad gates — each is one-shot per run so the player can't
# repeatedly farm a single ad slot for free progress.
var _revive_used: bool = false
var _double_gold_used: bool = false
var _displayed_session_gold: int = 0  # what we showed on the result panel
# Session gold already added to GameData.gold. The run is banked as soon as the
# result panel opens (closing the app there used to lose it); later events
# — Double Gold, a revive followed by more play — only add the difference.
var _banked_gold: int = 0
var _leaderboard_submitted: bool = false

# speed_runner: "reach Level 10 in under 3 minutes" (ach_speed_runner_desc).
const SPEED_RUNNER_SECONDS := 180.0

# Pause menu — built programmatically in _build_pause_menu(). Visible only
# while paused via Android Back. Distinct from the LevelUpUI pause (which
# also flips get_tree().paused) so the two don't trample each other.
var _pause_layer: CanvasLayer = null
var _pause_open: bool = false

func _ready() -> void:
	AudioManager.play_bgm("game")
	randomize()
	_apply_stage_background()
	enemy_spawner.setup(player)
	wave_manager.setup(enemy_spawner, GameData.selected_stage)
	_total_time = wave_manager.get_total_time()

	player.hp_changed.connect(hud.set_hp)
	player.hp_changed.connect(_on_hp_changed_track)
	player.xp_changed.connect(_on_player_xp_changed)
	player.leveled_up.connect(_on_player_leveled_up)
	player.gold_changed.connect(hud.set_gold)
	player.kill_count_changed.connect(hud.set_kills)
	player.died.connect(_on_player_died)

	enemy_spawner.enemy_killed.connect(_on_enemy_killed)
	level_up_ui.upgrade_chosen.connect(_on_upgrade_chosen)
	wave_manager.boss_spawned.connect(_on_boss_spawned)

	btn_restart.pressed.connect(_on_restart_pressed)
	btn_menu.pressed.connect(_on_menu_pressed)
	btn_revive.pressed.connect(_on_revive_pressed)
	btn_double_gold.pressed.connect(_on_double_gold_pressed)
	if AdManager:
		AdManager.rewarded_granted.connect(_on_rewarded_granted)
		AdManager.rewarded_failed.connect(_on_rewarded_failed)
		AdManager.rewarded_dismissed.connect(_on_rewarded_dismissed)

	result_panel.visible = false
	result_subtitle.text = ""
	_apply_result_panel_art()

	hud.set_hp(player.current_hp, player.max_hp)
	hud.set_time(_total_time)
	hud.set_level(1)
	hud.set_kills(0)
	hud.set_gold(0)

	_build_pause_menu()

	# Resume from RunPersist if MainMenu set the flag. Must happen after the
	# normal _ready chain (player + weapon_manager + wave_manager) so we can
	# overwrite live state in place. Skips if no save or save is for a
	# different stage/character (user switched in main menu).
	var resumed: bool = false
	if RunPersist.has_save():
		var save := RunPersist.load_save()
		if not save.is_empty() and _save_matches_loadout(save):
			_apply_resume(save)
			resumed = true
		else:
			# Unreadable, or saved for another loadout: it cannot be resumed
			# here. Keep the gold it had collected.
			RunPersist.discard_and_bank_gold()

	if not resumed:
		# Story intro only on a fresh run; resuming mid-run shouldn't re-play
		# the stage opener (player has already seen it).
		_play_stage_intro()

func _apply_stage_background() -> void:
	var stage: Dictionary = Stages.get_stage(GameData.selected_stage)
	if stage.is_empty():
		return
	var tone = stage.get("bg", null)
	if not (tone is Dictionary) or tone.is_empty():
		return
	if is_instance_valid(ground_tiler):
		ground_tiler.apply_tone(tone)
	if is_instance_valid(background_rect) and tone.has("void"):
		var arr = tone["void"]
		if arr is Array and arr.size() >= 3:
			var a: float = float(arr[3]) if arr.size() >= 4 else 1.0
			background_rect.color = Color(float(arr[0]), float(arr[1]), float(arr[2]), a)

func _play_stage_intro() -> void:
	if not is_instance_valid(story_banner):
		return
	var lines: Array = Story.get_stage_lines(GameData.selected_stage, "intro")
	if lines.is_empty():
		var hint: String = Story.get_repeat_hint()
		if hint.is_empty():
			return
		lines = [{"speaker": "", "text": hint}]
	story_banner.play_lines(lines)

func _on_boss_spawned() -> void:
	if not is_instance_valid(story_banner):
		return
	Haptics.buzz(Haptics.BOSS_MS)
	var lines: Array = [{"speaker": "", "text": Localization.tr_key("boss_warning")}]
	lines.append_array(Story.get_stage_lines(GameData.selected_stage, "boss_intro"))
	story_banner.play_lines(lines)

func _process(delta: float) -> void:
	if _is_game_over or _is_victory:
		return
	_survival_time += delta
	GameData.run_elapsed = _survival_time
	wave_manager.update(delta)
	hud.set_time(_total_time - _survival_time)
	if _survival_time >= _total_time:
		_on_victory()

func _on_player_xp_changed(current: int, needed: int) -> void:
	hud.set_xp(current, needed)

func _on_player_leveled_up(level: int) -> void:
	hud.set_level(level)
	level_up_ui.show_for_player(player)
	AudioManager.play("level_up", -4.0)
	Haptics.buzz(Haptics.LEVEL_UP_MS)
	if level == 5 and not _run_damage_taken_at_lv5:
		_run_lv5_locked = true
		_try_unlock("untouchable")
	elif level == 5:
		_run_lv5_locked = true
	if level == 10 and _survival_time < SPEED_RUNNER_SECONDS:
		_try_unlock("speed_runner")
	if level >= 20:
		_try_unlock("completionist")

func _on_hp_changed_track(current: int, _max_val: int) -> void:
	if _last_seen_hp >= 0 and current < _last_seen_hp and not _run_lv5_locked:
		_run_damage_taken_at_lv5 = true
	_last_seen_hp = current

func _try_unlock(key: String) -> void:
	if GameData.try_unlock_achievement(key):
		_newly_unlocked_achievements.append(key)

func _on_enemy_killed(xp: int, gold: int, pos: Vector2) -> void:
	player.add_kill()
	if xp >= 100:
		_run_boss_killed = true
		_try_unlock("boss_slayer")
	var gem := XP_GEM_SCENE.instantiate() as XPGem
	gem.xp_value = xp
	gem.global_position = pos
	add_child(gem)
	if gold > 0:
		var coin := GOLD_COIN_SCENE.instantiate() as GoldCoin
		coin.gold_value = gold
		coin.global_position = pos + Vector2(randf_range(-12.0, 12.0), randf_range(-12.0, 12.0))
		add_child(coin)

func _on_player_died() -> void:
	_is_game_over = true
	# Run is over — drop the resume save so the player can't reopen the app
	# and resume into a 0-HP state. Result panel still drives the restart /
	# menu / revive flow.
	RunPersist.clear()
	await get_tree().create_timer(0.5).timeout
	_show_result(false)

func _on_victory() -> void:
	_is_victory = true
	RunPersist.clear()
	_process_stage_clear_rewards()
	_show_result(true)

# Records the (stage, difficulty) clear and grants one-shot meta rewards on
# the first clear: auto-unlock the next stage and a difficulty-based gold
# bonus. Persists immediately via GameData so a player who closes the app
# after the victory screen keeps the rewards.
func _process_stage_clear_rewards() -> void:
	var stage_id := GameData.selected_stage
	var diff := GameData.difficulty
	if not GameData.mark_stage_cleared(stage_id, diff):
		return
	_newly_first_clear_diff = diff
	_first_clear_bonus_gold = int(FIRST_CLEAR_BONUS.get(diff, 0))
	if _first_clear_bonus_gold > 0:
		GameData.add_gold(_first_clear_bonus_gold)
	var next_id := Stages.get_next_stage(stage_id)
	if next_id != "" and not GameData.is_stage_unlocked(next_id):
		if GameData.auto_unlock_stage(next_id):
			_newly_unlocked_stage = next_id
	if Stages.is_last_stage(stage_id):
		_newly_finished_campaign = true

func _show_result(victory: bool) -> void:
	get_tree().paused = true
	if victory:
		_try_unlock("first_survivor")
		if GameData.difficulty != "normal":
			_try_unlock("hard_mode_clear")
	if player.kill_count >= 200:
		_try_unlock("killer_instinct")
	if player.session_gold >= 500:
		_try_unlock("wealthy")
	if player.weapon_manager.weapons.size() >= 4:
		_try_unlock("combo_master")
	# Bank the run now. Waiting for the Restart/Menu press lost the gold and
	# the leaderboard entry when the app was closed on this screen (RunPersist
	# is already cleared, so nothing else remembers the run). Double Gold and
	# revive still work: _commit_run_results() only adds what isn't banked yet.
	_commit_run_results()
	result_panel.visible = true
	_refresh_ad_buttons(victory)
	if is_instance_valid(result_backdrop):
		result_backdrop.color = Color(0.22, 0.12, 0.04, 0.82) if victory else Color(0.18, 0.04, 0.04, 0.84)
	# Victory shows the trophy banner behind the title; defeat keeps the bare
	# red title so the two states read differently at a glance.
	if is_instance_valid(result_title_banner):
		result_title_banner.visible = victory and result_title_banner.texture != null
	if victory:
		result_title.text = Localization.tr_key("result_victory")
		result_title.modulate = Color(0.95, 0.9, 0.2)
		result_subtitle.text = Localization.tr_key("result_fragment_recovered")
		result_subtitle.modulate = Color(1, 1, 1, 1)
		AudioManager.play("victory", 0.0)
		var clear_lines: Array = Story.get_stage_lines(GameData.selected_stage, "clear")
		if is_instance_valid(story_banner) and not clear_lines.is_empty():
			story_banner.play_lines(clear_lines)
	else:
		result_title.text = Localization.tr_key("result_gameover")
		result_title.modulate = Color(1.0, 0.3, 0.3)
		result_subtitle.text = ""
		AudioManager.play("defeat", 0.0)
	_play_title_pop()
	var tm := int(_survival_time)
	_render_stats_with_gold(0, tm)
	if is_instance_valid(result_gold_icon):
		result_gold_icon.visible = result_gold_icon.texture != null
	_start_gold_count_up(player.session_gold, tm)
	result_next_goal.text = _result_next_goal_text()
	result_achievements.text = _format_result_extras()
	result_achievements.visible = result_achievements.text != ""
	btn_restart.text = Localization.tr_key("btn_play_again") if victory else Localization.tr_key("btn_retry")
	btn_menu.text = Localization.tr_key("btn_main_menu")
	ButtonStyles.apply(btn_restart, ButtonStyles.VICTORY if victory else ButtonStyles.DEFEAT)
	ButtonStyles.apply(btn_menu, ButtonStyles.NEUTRAL)
	ButtonStyles.apply(btn_revive, ButtonStyles.REWARD_AD)
	ButtonStyles.apply(btn_double_gold, ButtonStyles.REWARD_AD)

# Stone-tablet panel + banner/coin textures for the result screen. Falls back
# to the plain PanelContainer / text-only look when assets aren't imported.
func _apply_result_panel_art() -> void:
	if is_instance_valid(result_panel_box) and ResourceLoader.exists(RESULT_PANEL_TEX_PATH):
		var tex := load(RESULT_PANEL_TEX_PATH)
		if tex is Texture2D:
			var sb := StyleBoxTexture.new()
			sb.texture = tex
			# Same 8px corner spec as the LevelUpUI/UIKit stone tablets
			# (96×160 src — 거터 크롭 완료본).
			sb.texture_margin_left = 8
			sb.texture_margin_right = 8
			sb.texture_margin_top = 8
			sb.texture_margin_bottom = 8
			sb.content_margin_left = 20
			sb.content_margin_right = 20
			sb.content_margin_top = 16
			sb.content_margin_bottom = 16
			result_panel_box.add_theme_stylebox_override("panel", sb)
	if is_instance_valid(result_title_banner) and ResourceLoader.exists(RESULT_BANNER_PATH):
		var banner := load(RESULT_BANNER_PATH)
		if banner is Texture2D:
			result_title_banner.texture = banner
	if is_instance_valid(result_gold_icon) and ResourceLoader.exists(RESULT_GOLD_ICON_PATH):
		var coins := load(RESULT_GOLD_ICON_PATH)
		if coins is Texture2D:
			result_gold_icon.texture = coins

# Quick scale-pop on the result title so victory/defeat reads as an event, not
# a static label. Runs even while the tree is paused.
func _play_title_pop() -> void:
	if not is_instance_valid(result_title):
		return
	result_title.pivot_offset = result_title.size * 0.5
	result_title.scale = Vector2(0.7, 0.7)
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(result_title, "scale", Vector2(1.06, 1.06), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(result_title, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

# Count up "Gold earned" from 0 → session_gold over ~0.9s so the reward feels
# earned. The other two stat lines stay static while the third re-renders.
func _start_gold_count_up(target: int, time_seconds: int) -> void:
	if target <= 0:
		_render_stats_with_gold(0, time_seconds)
		return
	var duration: float = 0.9 if target < 300 else 1.2
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_method(
		func(val: float) -> void: _render_stats_with_gold(int(val), time_seconds),
		0.0, float(target), duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: _render_stats_with_gold(target, time_seconds))

func _render_stats_with_gold(g: int, time_seconds: int) -> void:
	var lines: Array = [
		Localization.tr_key("result_survived_fmt") % [time_seconds / 60, time_seconds % 60],
		Localization.tr_key("result_kills_fmt") % player.kill_count,
	]
	result_stats.text = "\n".join(lines)
	# Gold lives on its own emphasized row (coin icon + gold-tinted label) so
	# the run's reward is the most prominent stat — UI roadmap Phase UI-5.
	result_gold_label.text = Localization.tr_key("result_gold_fmt") % g

# How much more gold is needed for the cheapest unmaxed permanent upgrade,
# counting everything this run has earned (doubled once Double Gold is used).
func _result_next_goal_text() -> String:
	# The run is banked when the panel opens, so GameData.gold already holds
	# it; _unbanked_gold() is only non-zero in the brief gap before a commit.
	var expected_total: int = GameData.gold + _unbanked_gold()
	var cheapest: int = -1
	for key in GameData.permanent_upgrades.keys():
		var cost: int = GameData.get_upgrade_cost(key)
		if cost <= 0:
			continue
		if cheapest < 0 or cost < cheapest:
			cheapest = cost
	if cheapest < 0:
		return Localization.tr_key("menu_next_goal_maxed")
	if expected_total >= cheapest:
		return Localization.tr_key("result_next_goal_ready")
	return Localization.tr_key("result_next_goal_fmt") % (cheapest - expected_total)

func _result_next_goal_text_with_extra(_ignored: int) -> String:
	return _result_next_goal_text()

func _format_new_achievements() -> String:
	if _newly_unlocked_achievements.is_empty():
		return ""
	var parts: Array = [Localization.tr_key("result_new_ach")]
	for key in _newly_unlocked_achievements:
		var ach_name: String = Achievements.display_name(key)
		var ach_gold: int = int(Achievements.DATA[key]["gold"])
		parts.append(Localization.tr_key("result_ach_line") % [ach_name, ach_gold])
	return "  ·  ".join(parts)

# Combines first-clear / auto-unlock / campaign-finish / achievement lines
# into a single block for the result panel's extras label. Each line is its
# own row separated by newlines; the achievement row keeps the existing
# "  ·  " inline layout so existing screenshots still parse.
func _format_result_extras() -> String:
	var lines: Array = []
	if _newly_finished_campaign:
		lines.append(Localization.tr_key("result_campaign_finished"))
	if _newly_unlocked_stage != "":
		var nm: String = Stages.display_name(_newly_unlocked_stage)
		lines.append(Localization.tr_key("result_stage_unlocked_fmt") % nm)
	if _first_clear_bonus_gold > 0 and _newly_first_clear_diff != "":
		var diff_name: String = Difficulty.display_name(_newly_first_clear_diff)
		lines.append(Localization.tr_key("result_first_clear_bonus_fmt") % [diff_name, _first_clear_bonus_gold])
	var ach_line := _format_new_achievements()
	if ach_line != "":
		lines.append(ach_line)
	return "\n".join(lines)

func _on_restart_pressed() -> void:
	_commit_run_results()
	RunPersist.clear()
	get_tree().paused = false
	Transition.change_scene("res://scenes/main/GameRoot.tscn")

func _on_menu_pressed() -> void:
	_commit_run_results()
	RunPersist.clear()
	get_tree().paused = false
	Transition.change_scene("res://scenes/ui/MainMenu.tscn")

# Session gold owed to GameData: everything collected (doubled once the
# Double Gold reward was granted) minus what earlier commits already banked.
func _unbanked_gold() -> int:
	var target: int = player.session_gold
	if _double_gold_used:
		target *= 2
	return maxi(target - _banked_gold, 0)

# Banks the session into meta progress and submits to leaderboards. Safe to
# call any number of times: gold is added as a difference against
# `_banked_gold`, and the leaderboard is submitted once per result (a revive
# re-arms it because the run's stats keep growing).
func _commit_run_results() -> void:
	var owed: int = _unbanked_gold()
	if owed > 0:
		_banked_gold += owed
		GameData.add_gold(owed)
	if _leaderboard_submitted:
		return
	_leaderboard_submitted = true
	# Submit using the raw run stats (kills/gold/time/difficulty). Score
	# formula lives in LeaderboardManager and is the same per submission;
	# Play's "best score" mode means re-submission is safe if the user
	# revived earlier.
	LeaderboardManager.submit_run(
		GameData.selected_stage,
		player.kill_count,
		player.session_gold,
		int(_survival_time),
		GameData.difficulty,
	)

func _refresh_ad_buttons(victory: bool) -> void:
	# Revive only makes sense on defeat and only the first time per run.
	# Double Gold is offered on both outcomes (capped to one use).
	var revive_visible: bool = (not victory) and (not _revive_used) and AdManager.is_rewarded_ready()
	var double_visible: bool = (not _double_gold_used) and player.session_gold > 0 and AdManager.is_rewarded_ready()
	btn_revive.visible = revive_visible
	btn_double_gold.visible = double_visible
	btn_revive.text = Localization.tr_key("btn_revive_ad")
	btn_double_gold.text = Localization.tr_key("btn_double_gold_ad")

func _on_revive_pressed() -> void:
	if _revive_used:
		return
	btn_revive.disabled = true
	AdManager.show_rewarded(AdManager.REWARD_TAG_REVIVE)

func _on_double_gold_pressed() -> void:
	if _double_gold_used:
		return
	btn_double_gold.disabled = true
	AdManager.show_rewarded(AdManager.REWARD_TAG_DOUBLE_GOLD)

func _on_rewarded_granted(tag: String) -> void:
	if tag == AdManager.REWARD_TAG_REVIVE:
		_do_revive()
	elif tag == AdManager.REWARD_TAG_DOUBLE_GOLD:
		_double_gold_used = true
		btn_double_gold.visible = false
		# Bank the bonus half right away (same reason as in _show_result).
		_commit_run_results()
		# Re-render the gold count-up with the doubled amount.
		_start_gold_count_up(player.session_gold * 2, int(_survival_time))
		result_next_goal.text = _result_next_goal_text_with_extra(player.session_gold)

func _on_rewarded_failed(_tag: String, _reason: String) -> void:
	btn_revive.disabled = false
	btn_double_gold.disabled = false

func _on_rewarded_dismissed(_tag: String) -> void:
	btn_revive.disabled = false
	btn_double_gold.disabled = false

func _do_revive() -> void:
	_revive_used = true
	_is_game_over = false
	# The run goes on: its final stats get submitted again at the next result.
	_leaderboard_submitted = false
	result_panel.visible = false
	get_tree().paused = false
	player.revive(0.5, 3.0)
	# Clear nearby threats so revive doesn't immediately re-kill the player
	# from the same pack that just downed them.
	var clear_radius_sq: float = 280.0 * 280.0
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e):
			continue
		if e.global_position.distance_squared_to(player.global_position) <= clear_radius_sq:
			if e.has_method("queue_free"):
				e.queue_free()
	# Outward "revived" ring on the player.
	var burst := DeathBurst.new()
	burst.global_position = player.global_position
	burst.burst_color = Color(0.95, 0.95, 0.4, 1.0)
	burst.particle_count = 18
	burst.spread = 160.0
	burst.lifetime = 0.55
	add_child(burst)
	_last_seen_hp = player.current_hp

func _on_upgrade_chosen(upgrade_id: String) -> void:
	if upgrade_id.begins_with("new:"):
		_add_weapon(upgrade_id.substr(4))
	elif upgrade_id.begins_with("up:"):
		player.weapon_manager.upgrade_weapon(upgrade_id.substr(3))
	elif upgrade_id.begins_with("passive:"):
		player.weapon_manager.apply_passive(upgrade_id.substr(8))
	elif upgrade_id.begins_with("evolve:"):
		player.weapon_manager.evolve_weapon(upgrade_id.substr(7))
		_run_evolved = true
		_try_unlock("evolver")
		AudioManager.play("evolve", 0.0)

func _add_weapon(wname: String) -> void:
	# Guard: if the player somehow gets offered a "new:" card for a weapon
	# they already own (e.g. levelup pool generated while a starting weapon's
	# _ready hadn't yet set weapon_name), fall through to an upgrade instead of
	# inserting a duplicate WeaponBase into wm.weapons.
	if player.weapon_manager.has_weapon(wname):
		player.weapon_manager.upgrade_weapon(wname)
		return
	var w: WeaponBase = null
	match wname:
		"Spirit Orb":  w = SpiritOrb.new()
		"Fire Wisp":   w = FireWisp.new()
		"Thorn Ring":  w = ThornRing.new()
		"Star Needle": w = StarNeedle.new()
	if w:
		player.weapon_manager.add_weapon(w)

# --- Pause menu / Android Back / app pause (v0.29.0) ---

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST:
		# Android Back / desktop window close. If the run is already over
		# (result panel up), defer to its "Menu" button — the run is dead and
		# there's nothing to save. Otherwise open the pause menu.
		if _is_game_over or _is_victory:
			return
		_toggle_pause_menu()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		# App backgrounded mid-run (phone call, home button). Snapshot the
		# run silently so the player can resume after returning. Don't open
		# the pause menu — Android usually returns to the same activity.
		if not (_is_game_over or _is_victory):
			RunPersist.capture_from(self)
			RunPersist.commit()
		# Also flush any pending cloud-save meta. CloudSave debounces
		# writes; this guarantees one last sync before we lose focus —
		# including on the result panel, where the run was just banked.
		var cs := get_node_or_null("/root/CloudSave")
		if cs and cs.has_method("flush"):
			cs.flush()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		# 앱이 백그라운드에서 돌아온 직후 — 일시정지 메뉴를 강제로 열어 사용자가
		# 의도적으로 재개 버튼을 누르도록 한다. 백그라운드 진입 시 게임 tree가
		# 자동으로 paused 되지는 않으므로, 플레이어가 보지 못한 사이 적이 다가오는
		# 사고를 방지.
		# 레벨업 카드가 떠 있으면 이미 tree가 멈춰 있고 카드 선택이 곧 재개
		# 동작이다. 그 위에 일시정지 메뉴(레이어 50)를 덮으면 "계속하기"가
		# 카드를 띄운 채 게임을 다시 돌리게 되므로 열지 않는다.
		if _is_game_over or _is_victory or _pause_open:
			return
		if is_instance_valid(level_up_ui) and level_up_ui.visible:
			return
		_open_pause_menu()

func _build_pause_menu() -> void:
	if _pause_layer != null:
		return
	_pause_layer = CanvasLayer.new()
	_pause_layer.layer = 50
	_pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_pause_layer.visible = false
	add_child(_pause_layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_layer.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_layer.add_child(center)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.10, 0.16, 0.96)
	sb.border_color = Color(0.85, 0.85, 1.0, 0.6)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.custom_minimum_size = Vector2(420, 0)
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)
	var title := Label.new()
	title.text = Localization.tr_key("pause_title")
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var hint := Label.new()
	hint.text = Localization.tr_key("pause_save_hint")
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", Color(0.78, 0.86, 1, 0.85))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(hint)
	var btn_resume := Button.new()
	btn_resume.text = Localization.tr_key("btn_resume")
	btn_resume.custom_minimum_size = Vector2(0, 64)
	btn_resume.add_theme_font_size_override("font_size", 26)
	ButtonStyles.apply(btn_resume, ButtonStyles.VICTORY)
	btn_resume.pressed.connect(_close_pause_menu)
	vbox.add_child(btn_resume)
	var btn_menu_p := Button.new()
	btn_menu_p.text = Localization.tr_key("btn_quit_to_menu")
	btn_menu_p.custom_minimum_size = Vector2(0, 56)
	btn_menu_p.add_theme_font_size_override("font_size", 22)
	ButtonStyles.apply(btn_menu_p, ButtonStyles.NEUTRAL)
	btn_menu_p.pressed.connect(_on_pause_quit_pressed)
	vbox.add_child(btn_menu_p)

func _toggle_pause_menu() -> void:
	if level_up_ui and level_up_ui.visible:
		# Don't fight the level-up overlay. Back during level-up does nothing.
		return
	if _pause_open:
		_close_pause_menu()
	else:
		_open_pause_menu()

func _open_pause_menu() -> void:
	if _pause_layer == null:
		return
	# Snapshot now so a subsequent "Quit to Menu" or app kill still has the
	# state — we only commit() if the user actually leaves.
	RunPersist.capture_from(self)
	get_tree().paused = true
	_pause_layer.visible = true
	_pause_open = true
	# AudioManager는 PROCESS_MODE_ALWAYS라 tree.paused에도 계속 돌아간다 —
	# 일시정지 화면에서 BGM/효과음이 새지 않도록 명시적으로 일시정지.
	AudioManager.set_paused(true)

func _close_pause_menu() -> void:
	if _pause_layer == null:
		return
	_pause_layer.visible = false
	# Level-up cards own the pause while they are up; only they may lift it.
	var level_up_showing: bool = is_instance_valid(level_up_ui) and level_up_ui.visible
	get_tree().paused = level_up_showing
	_pause_open = false
	AudioManager.set_paused(false)

func _on_pause_quit_pressed() -> void:
	# Commit the snapshot we already captured in _open_pause_menu, then exit
	# to MainMenu without committing run results (no gold bank, no
	# leaderboard submit) — the run isn't over, just paused.
	RunPersist.commit()
	get_tree().paused = false
	_pause_open = false
	AudioManager.set_paused(false)
	Transition.change_scene("res://scenes/ui/MainMenu.tscn")

# --- Resume from RunPersist ---

func _save_matches_loadout(save: Dictionary) -> bool:
	# Refuse to resume when the player picked a different stage/character in
	# the main menu since saving. The "이어하기" CTA already restores both,
	# but a user starting a fresh run from the main "PLAY" button would land
	# here with a mismatched save — discard rather than silently restore the
	# wrong character into the wrong stage.
	return (
		String(save.get("stage", "")) == GameData.selected_stage
		and String(save.get("character", "")) == GameData.selected_character
	)

# A section of the run save, or {} when it is missing or not an object.
static func _section(save: Dictionary, key: String) -> Dictionary:
	var value = save.get(key)
	if value is Dictionary:
		return value
	return {}

func _apply_resume(save: Dictionary) -> void:
	var p: Dictionary = _section(save, "player")
	player.global_position = Vector2(float(p.get("pos_x", 0.0)), float(p.get("pos_y", 0.0)))
	player.max_hp = maxi(int(p.get("max_hp", player.max_hp)), 1)
	player.current_hp = clampi(int(p.get("current_hp", player.current_hp)), 1, player.max_hp)
	player.move_speed = float(p.get("move_speed", player.move_speed))
	player.xp_radius = float(p.get("xp_radius", player.xp_radius))
	player.current_xp = maxi(int(p.get("current_xp", 0)), 0)
	player.current_level = maxi(int(p.get("current_level", 1)), 1)
	player.kill_count = maxi(int(p.get("kill_count", 0)), 0)
	player.session_gold = maxi(int(p.get("session_gold", 0)), 0)
	# Restoring is not an event. Emitting leveled_up here opened the level-up
	# cards (a free upgrade on every resume) and replayed its achievements, and
	# kill_count_changed handed Blade Dance the whole kill total as one streak.
	# Only the passive listeners that track HP are told; everything else is set
	# directly, and the signature passive is re-synced below.
	player.hp_changed.emit(player.current_hp, player.max_hp)
	_restore_weapons(save)
	_restore_wave_state(save)
	var flags: Dictionary = _section(save, "run_flags")
	_run_damage_taken_at_lv5 = bool(flags.get("damage_taken_at_lv5", false))
	_run_lv5_locked = bool(flags.get("lv5_locked", false))
	_run_evolved = bool(flags.get("evolved", false))
	_run_boss_killed = bool(flags.get("boss_killed", false))
	_revive_used = bool(flags.get("revive_used", false))
	_double_gold_used = bool(flags.get("double_gold_used", false))
	_banked_gold = maxi(int(flags.get("banked_gold", 0)), 0)
	_newly_unlocked_achievements = []
	var nu = flags.get("newly_unlocked", [])
	if nu is Array:
		for ach_key in nu:
			# The result panel indexes Achievements.DATA with these.
			if ach_key is String and Achievements.DATA.has(ach_key):
				_newly_unlocked_achievements.append(ach_key)
	_survival_time = float(save.get("survival_time", 0.0))
	GameData.run_elapsed = _survival_time
	_last_seen_hp = player.current_hp
	# Signature passive last: it reads the restored player/weapon state and
	# re-stamps weapon_manager.passive_*_mult from its own saved stacks instead
	# of trusting a multiplier that belonged to stacks which no longer exist.
	var wm: WeaponManager = player.weapon_manager
	wm.passive_damage_mult = 1.0
	wm.passive_cooldown_mult = 1.0
	if is_instance_valid(player.character_passive):
		player.character_passive.apply_state(_section(save, "character_passive"))
	wm._refresh_weapon_multipliers()
	hud.set_hp(player.current_hp, player.max_hp)
	hud.set_level(player.current_level)
	hud.set_kills(player.kill_count)
	hud.set_gold(player.session_gold)
	hud.set_time(_total_time - _survival_time)
	hud.set_xp(player.current_xp, player.get_xp_needed())
	# Level-ups that were earned but not chosen when the run was saved (the
	# cards were open, or queued behind them). These are owed, not free.
	var owed_level_ups: int = clampi(int(save.get("pending_level_ups", 0)), 0, 20)
	for _i in range(owed_level_ups):
		level_up_ui.show_for_player(player)

func _restore_weapons(save: Dictionary) -> void:
	# Strategy: drop the auto-added starting weapon, then rebuild each saved
	# weapon by replaying its upgrades (WeaponBase.restore_progress). Copying
	# only base_damage/base_cooldown lost everything upgrade()/evolve() do on
	# the side — a Lv5 evolved Spirit Orb came back with a single orb.
	var wm: WeaponManager = player.weapon_manager
	for w in wm.weapons:
		if is_instance_valid(w):
			w.queue_free()
	wm.weapons.clear()
	var wm_data: Dictionary = _section(save, "weapon_manager")
	wm._init_damage_mult = float(wm_data.get("init_damage_mult", wm._init_damage_mult))
	wm._init_cooldown_mult = float(wm_data.get("init_cooldown_mult", wm._init_cooldown_mult))
	var saved_pass: Dictionary = _section(save, "passives")
	for key in wm.passives:
		wm.passives[key] = maxi(int(saved_pass.get(key, 0)), 0)
	var saved_weapons = save.get("weapons", [])
	if not (saved_weapons is Array):
		saved_weapons = []
	for w_data in saved_weapons:
		if not (w_data is Dictionary):
			continue
		var wname: String = String(w_data.get("name", ""))
		if wm.has_weapon(wname):
			continue
		var w := _create_weapon_by_name(wname)
		if w == null:
			continue
		wm.add_weapon(w)
		w.restore_progress(int(w_data.get("level", 1)), bool(w_data.get("evolved", false)))
	if wm.weapons.is_empty():
		# Unreadable weapon list — fall back to the character's starting
		# weapon rather than resuming unarmed.
		var ch: Dictionary = Characters.get_data(GameData.selected_character)
		var fallback := _create_weapon_by_name(String(ch.get("starting_weapon", "Moon Dagger")))
		if fallback != null:
			wm.add_weapon(fallback)

func _create_weapon_by_name(wname: String) -> WeaponBase:
	match wname:
		"Moon Dagger":  return MoonDagger.new()
		"Spirit Orb":   return SpiritOrb.new()
		"Fire Wisp":    return FireWisp.new()
		"Thorn Ring":   return ThornRing.new()
		"Star Needle":  return StarNeedle.new()
	return null

func _restore_wave_state(save: Dictionary) -> void:
	# Saves from before `boss_defeated` existed only have the boss_killed run
	# flag (set when an enemy worth >= 100 XP dies) — use it as the fallback.
	var flags: Dictionary = _section(save, "run_flags")
	var boss_done: bool = bool(save.get("boss_defeated", flags.get("boss_killed", false)))
	wave_manager.restore_state(float(save.get("wave_elapsed", 0.0)), boss_done)
