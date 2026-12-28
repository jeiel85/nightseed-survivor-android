extends Control

## Title screen. The picture is TitleCamp; everything to press sits below it as
## plain type on the dark, with one solid button for the main action.

const TITLE_FONT := preload("res://assets/fonts/title_font.tres")

const INK := Color(0.925, 0.886, 0.816)
const INK_QUIET := Color(0.925, 0.886, 0.816, 0.58)
const EMBER := Color(0.86, 0.41, 0.16)
const CHAR := Color(0.09, 0.045, 0.025)
const NIGHT := Color(0.027, 0.027, 0.039)
const MARGIN := 44.0
const MAX_WIDTH := 712.0

@onready var camp: TitleCamp = $Camp
@onready var shade: TextureRect = $Shade
@onready var title: Label = $Title
@onready var gold_label: Label = $Gold
@onready var bottom: VBoxContainer = $Bottom
@onready var btn_character: Button = $Bottom/Loadout/BtnCharacter
@onready var btn_stage: Button = $Bottom/Loadout/BtnStage
@onready var btn_difficulty: Button = $Bottom/Loadout/BtnDifficulty
@onready var btn_play: Button = $Bottom/BtnPlay
@onready var btn_shop: Button = $Bottom/Nav/BtnShop
@onready var btn_story: Button = $Bottom/Nav/BtnStory
@onready var btn_leaderboard: Button = $Bottom/Nav/BtnLeaderboard
@onready var btn_settings: Button = $Bottom/Nav/BtnSettings
@onready var _resume_btn: Button = $Bottom/ResumeBox/BtnResume
@onready var _resume_label: Label = $Bottom/ResumeBox/BtnResume/Info

# The confirm dialog on screen, if any (quit app / discard saved run). Built
# fresh each time it opens, so its text always matches the current language.
var _dialog_layer: CanvasLayer = null
# An upgrade can be bought right now: a small ember next to "Shop".
var _can_upgrade := false

func _ready() -> void:
	AudioManager.play_bgm("menu")
	_apply_look()
	_refresh()
	resized.connect(_layout)
	bottom.minimum_size_changed.connect(_layout)
	btn_play.pressed.connect(_on_play_pressed)
	_resume_btn.pressed.connect(_on_resume_pressed)
	btn_character.pressed.connect(_on_character_pressed)
	btn_stage.pressed.connect(_on_stage_pressed)
	btn_difficulty.pressed.connect(_on_difficulty_pressed)
	btn_shop.pressed.connect(_on_shop_pressed)
	btn_story.pressed.connect(_on_story_pressed)
	btn_leaderboard.pressed.connect(_on_leaderboard_pressed)
	btn_settings.pressed.connect(_on_settings_pressed)
	btn_leaderboard.visible = LeaderboardManager.is_supported() or OS.get_name() == "Android"
	if Localization:
		Localization.language_changed.connect(_on_language_changed)
	# Cloud sync: CloudSave loads and merges the PGS snapshot itself (it waits
	# for sign-in). Asking again on each menu arrival is harmless — the merge
	# is idempotent — and _on_cloud_loaded only repaints the labels.
	# No-op on non-Android / not-signed-in.
	var cs := get_node_or_null("/root/CloudSave")
	if cs:
		cs.cloud_loaded.connect(_on_cloud_loaded)
		cs.request_load()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST:
		# 다이얼로그가 이미 떠 있으면 Back은 다이얼로그를 닫는 동작으로 매핑.
		# (기존 AcceptDialog 시절엔 visible 가드로 빠져나가 다이얼로그가 닫히지 않는
		#  버그가 있었음 — Back→Back 으로 메뉴에 갇히는 케이스 방지.)
		if is_instance_valid(_dialog_layer):
			_close_confirm()
		else:
			_show_quit_confirm()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		# App backgrounded from the main menu — flush any pending cloud
		# write so unlocks/gold from this session aren't lost on app kill.
		var cs := get_node_or_null("/root/CloudSave")
		if cs and cs.has_method("flush"):
			cs.flush()

# --- Look ---

func _apply_look() -> void:
	title.add_theme_color_override("font_color", INK)
	gold_label.add_theme_color_override("font_color", INK)
	_solid(_resume_btn)
	_resume_label.add_theme_color_override("font_color", Color(CHAR, 0.82))
	for slot: Button in [btn_character, btn_stage, btn_difficulty]:
		_plain(slot)
		slot.get_node("Caption").add_theme_color_override("font_color", INK_QUIET)
		slot.get_node("Value").add_theme_color_override("font_color", INK)
	for link: Button in [btn_shop, btn_story, btn_leaderboard, btn_settings]:
		_plain(link)
	btn_shop.draw.connect(_draw_upgrade_mark)
	var fade := Gradient.new()
	fade.set_color(0, Color(NIGHT, 0.0))
	fade.set_color(1, NIGHT)
	var tex := GradientTexture2D.new()
	tex.gradient = fade
	tex.width = 4
	tex.height = 128
	tex.fill_to = Vector2(0, 1)
	shade.texture = tex

static func _flat(color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	return sb

# The one filled button on the screen.
static func _solid(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _flat(EMBER))
	button.add_theme_stylebox_override("hover", _flat(EMBER.lightened(0.06)))
	button.add_theme_stylebox_override("pressed", _flat(EMBER.darkened(0.22)))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, CHAR)

# Type on the dark; the press shows as a faint plate.
static func _plain(button: Button) -> void:
	for state in ["normal", "hover", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.add_theme_stylebox_override("pressed", _flat(Color(INK, 0.10)))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, INK)

func _draw_upgrade_mark() -> void:
	if not _can_upgrade:
		return
	var font := btn_shop.get_theme_font("font")
	var width := font.get_string_size(btn_shop.text, HORIZONTAL_ALIGNMENT_LEFT, -1, btn_shop.get_theme_font_size("font_size")).x
	btn_shop.draw_circle(Vector2(btn_shop.size.x * 0.5 + width * 0.5 + 11.0, btn_shop.size.y * 0.5 - 13.0), 5.0, EMBER)

func _layout() -> void:
	var side := maxf(MARGIN, (size.x - MAX_WIDTH) * 0.5)
	var width := size.x - side * 2.0
	var bottom_height := bottom.get_combined_minimum_size().y
	bottom.offset_left = side
	bottom.offset_right = side + width
	bottom.offset_bottom = -20.0
	bottom.offset_top = -20.0 - bottom_height
	var floor_y := size.y - 20.0 - bottom_height
	var top := _top_inset()
	gold_label.position = Vector2(side, top + 26.0)
	gold_label.size = Vector2(width, 36.0)
	# As large as the longest line allows.
	var line_width := 0.0
	for line in title.text.split("\n"):
		line_width = maxf(line_width, TITLE_FONT.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x)
	var font_size := mini(164, int(100.0 * width / maxf(line_width, 1.0)))
	title.add_theme_font_size_override("font_size", font_size)
	title.position = Vector2(side - 4.0, top + 72.0)
	title.size = title.get_minimum_size()
	var title_end := title.position.y + title.size.y
	# The picture fills what is left between the title and the buttons.
	var unit := clampf((floor_y - title_end) / 560.0, 0.72, 1.16)
	camp.place(Vector2(size.x * 0.5 + 62.0 * unit, floor_y - 178.0 * unit), unit)
	shade.offset_top = floor_y - 110.0
	shade.offset_bottom = floor_y + 24.0
	var ground := shade.get_node_or_null("Ground") as ColorRect
	if ground == null:
		ground = ColorRect.new()
		ground.name = "Ground"
		ground.color = NIGHT
		ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.add_child(ground)
	ground.position = Vector2(0, 134.0)
	ground.size = Vector2(size.x, bottom_height + 20.0)

# Room for a notch or a punch-hole camera, in this screen's units.
func _top_inset() -> float:
	var win := DisplayServer.window_get_size()
	if win.y <= 0:
		return 0.0
	var inset := clampf(float(DisplayServer.get_display_safe_area().position.y), 0.0, win.y * 0.12)
	return inset * size.y / win.y if OS.has_feature("mobile") else 0.0

func _refresh() -> void:
	title.text = Localization.tr_key("app_title")
	gold_label.text = Localization.tr_key("menu_gold_fmt") % GameData.gold
	_set_slot(btn_character, "menu_slot_hero", Characters.display_name(GameData.selected_character))
	_set_slot(btn_stage, "menu_slot_stage", Stages.display_name(GameData.selected_stage))
	_set_slot(btn_difficulty, "menu_slot_difficulty", Difficulty.display_name(GameData.difficulty))
	btn_shop.text = Localization.tr_key("btn_shop")
	btn_story.text = Localization.tr_key("btn_story")
	btn_leaderboard.text = Localization.tr_key("btn_leaderboard_short")
	btn_settings.text = Localization.tr_key("btn_settings")
	_can_upgrade = _upgrade_affordable()
	btn_shop.queue_redraw()
	var tone = Stages.get_stage(GameData.selected_stage).get("bg", {})
	camp.dress(GameData.selected_character, String(tone.get("ground", "forest")))
	_refresh_resume_cta()
	_layout()

func _set_slot(slot: Button, caption_key: String, value: String) -> void:
	slot.get_node("Caption").text = Localization.tr_key(caption_key)
	slot.get_node("Value").text = value

func _upgrade_affordable() -> bool:
	for key in GameData.permanent_upgrades.keys():
		var cost: int = GameData.get_upgrade_cost(key)
		if cost > 0 and GameData.gold >= cost:
			return true
	return false

# With a run to go back to, that is the main button and "new game" steps back
# to plain type.
func _refresh_resume_cta() -> void:
	var summary := RunPersist.get_save_summary() if RunPersist.has_save() else {}
	var saved: bool = not summary.is_empty()
	_resume_btn.get_parent().visible = saved
	btn_play.custom_minimum_size.y = 76.0 if saved else 112.0
	btn_play.text = Localization.tr_key("btn_start_new_run" if saved else "btn_play")
	btn_play.add_theme_font_size_override("font_size", 30 if saved else 54)
	if saved:
		_plain(btn_play)
	else:
		_solid(btn_play)
		return
	_resume_btn.text = Localization.tr_key("btn_resume_run")
	var seconds := int(summary.get("elapsed", 0))
	_resume_label.text = Localization.tr_key("resume_run_info_fmt") % [
		Stages.display_name(String(summary.get("stage", ""))),
		int(summary.get("level", 1)), seconds / 60, seconds % 60]

func _on_language_changed(_lang: String) -> void:
	_close_confirm()
	_refresh()

func _on_play_pressed() -> void:
	# A fresh "PLAY" press starts a new run — any in-progress save would be
	# stale or for a different stage/character, so it has to go before
	# GameRoot loads. That is the player's call, not ours: ask first.
	if RunPersist.has_save() and not RunPersist.get_save_summary().is_empty():
		_show_discard_confirm()
		return
	_start_new_run()

func _start_new_run() -> void:
	# Banks whatever the abandoned run had collected, then removes it (also
	# sweeps an unreadable save file, where there is nothing to bank).
	_close_confirm()
	RunPersist.discard_and_bank_gold()
	Transition.change_scene("res://scenes/main/GameRoot.tscn")

func _on_resume_pressed() -> void:
	# Pin GameData to the saved loadout before scene-change so GameRoot's
	# normal _ready (which reads selected_character/stage) builds the right
	# Player/WaveManager. The saved snapshot is applied AFTER that.
	var save := RunPersist.load_save()
	if save.is_empty():
		_refresh_resume_cta()
		return
	GameData.selected_stage = String(save.get("stage", GameData.selected_stage))
	GameData.selected_character = String(save.get("character", GameData.selected_character))
	GameData.difficulty = String(save.get("difficulty", GameData.difficulty))
	Transition.change_scene("res://scenes/main/GameRoot.tscn")

func _on_character_pressed() -> void:
	Transition.change_scene("res://scenes/ui/CharacterSelect.tscn")

func _on_stage_pressed() -> void:
	Transition.change_scene("res://scenes/ui/StageSelect.tscn")

func _on_shop_pressed() -> void:
	Transition.change_scene("res://scenes/ui/ShopUI.tscn")

func _on_difficulty_pressed() -> void:
	GameData.cycle_difficulty()
	_refresh()

func _on_story_pressed() -> void:
	Transition.change_scene("res://scenes/ui/StoryUI.tscn")

func _on_leaderboard_pressed() -> void:
	if not LeaderboardManager.is_signed_in():
		LeaderboardManager.sign_in()
		return
	LeaderboardManager.show_all_leaderboards()

func _on_settings_pressed() -> void:
	Transition.change_scene("res://scenes/ui/SettingsUI.tscn")

# --- Confirm dialogs (quit app on Android Back / discard saved run) ---
#
# 게임 톤에 맞춰 PanelContainer 기반 커스텀 모달을 직접 그린다.
# AcceptDialog는 OS-window 위젯이라 다른 메뉴와 시각적으로 어긋났음.
# CanvasLayer로 분리해두면 메인 메뉴의 다른 입력을 자연스럽게 차단할 수 있다.

func _show_quit_confirm() -> void:
	_show_confirm(
		Localization.tr_key("quit_confirm_title"), "",
		Localization.tr_key("btn_quit_app"),
		func(): get_tree().quit())

func _show_discard_confirm() -> void:
	var summary := RunPersist.get_save_summary()
	var seconds := int(summary.get("elapsed", 0))
	var body: String = Localization.tr_key("resume_run_info_fmt") % [
		Stages.display_name(String(summary.get("stage", ""))),
		int(summary.get("level", 1)), seconds / 60, seconds % 60]
	body += "\n" + Localization.tr_key("resume_run_discard")
	var kept_gold := int(summary.get("unbanked_gold", 0))
	if kept_gold > 0:
		body += "\n" + Localization.tr_key("resume_run_discard_gold_fmt") % kept_gold
	_show_confirm(
		Localization.tr_key("resume_run_discard_title"), body,
		Localization.tr_key("btn_start_new_run"),
		_start_new_run)

func _close_confirm() -> void:
	if is_instance_valid(_dialog_layer):
		_dialog_layer.queue_free()
	_dialog_layer = null

func _show_confirm(title_text: String, body_text: String, confirm_text: String, on_confirm: Callable) -> void:
	_close_confirm()
	_dialog_layer = CanvasLayer.new()
	_dialog_layer.layer = 80
	add_child(_dialog_layer)
	# 어두운 dim 배경 — 클릭은 흡수해서 메뉴 버튼이 동시 입력되지 않게 한다.
	# 다만 dim 클릭만으로 닫히지는 않는다 (의도치 않은 dismiss 방지).
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dialog_layer.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dialog_layer.add_child(center)
	var panel := PanelContainer.new()
	var sb := _flat(Color(0.082, 0.075, 0.078))
	sb.set_content_margin_all(32)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.custom_minimum_size = Vector2(440, 0)
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)
	var heading := Label.new()
	heading.text = title_text
	heading.add_theme_font_override("font", TITLE_FONT)
	heading.add_theme_font_size_override("font_size", 34)
	heading.add_theme_color_override("font_color", INK)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(heading)
	if body_text != "":
		var body := Label.new()
		body.name = "Body"
		body.text = body_text
		body.add_theme_font_size_override("font_size", 20)
		body.add_theme_color_override("font_color", INK_QUIET)
		body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(body)
	# 버튼 묶음 — "취소" 좌측, 확정 액션 우측 (한국 모바일에서 종료/확정 액션이
	# 우측에 놓이는 관습을 따름).
	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 14)
	vbox.add_child(btn_row)
	var btn_cancel := Button.new()
	btn_cancel.name = "BtnCancel"
	btn_cancel.text = Localization.tr_key("btn_cancel")
	btn_cancel.custom_minimum_size = Vector2(0, 72)
	btn_cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_cancel.add_theme_font_size_override("font_size", 24)
	_plain(btn_cancel)
	btn_cancel.pressed.connect(_close_confirm)
	btn_row.add_child(btn_cancel)
	var btn_confirm := Button.new()
	btn_confirm.name = "BtnConfirm"
	btn_confirm.text = confirm_text
	btn_confirm.custom_minimum_size = Vector2(0, 72)
	btn_confirm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_confirm.add_theme_font_size_override("font_size", 24)
	_solid(btn_confirm)
	btn_confirm.pressed.connect(on_confirm)
	btn_row.add_child(btn_confirm)

# --- Cloud-save merge (Phase C) ---

func _on_cloud_loaded(payload: Dictionary) -> void:
	# CloudSave has already merged the snapshot into GameData
	# (GameData.apply_cloud_payload) — only the labels need repainting.
	if payload.is_empty():
		return
	_refresh()
