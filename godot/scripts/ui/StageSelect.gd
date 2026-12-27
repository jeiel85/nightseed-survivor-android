extends Control

@onready var gold_label: Label = $VBox/GoldLabel
@onready var items_container: VBoxContainer = $VBox/Scroll/Items
@onready var btn_back: Button = $VBox/BtnBack

@onready var title_label: Label = $VBox/Title

func _ready() -> void:
	AudioManager.play_bgm("menu")
	btn_back.pressed.connect(_on_back_pressed)
	if title_label:
		title_label.text = Localization.tr_key("choose_stage")
	btn_back.text = Localization.tr_key("btn_back")
	UIKit.apply_screen_chrome(self, title_label, btn_back)
	if gold_label:
		gold_label.add_theme_color_override("font_color", UIKit.TITLE_GOLD)
	_build_cards()
	_refresh_gold()

func _build_cards() -> void:
	for child in items_container.get_children():
		child.queue_free()
	for stage in Stages.stages:
		if stage is Dictionary:
			items_container.add_child(_make_card(stage))

const STAGE_PREVIEW: Dictionary = {
	"forest":           ["res://assets/sprites/enemy_slime.png", "res://assets/sprites/enemy_bat.png"],
	"frozen_wastes":    ["res://assets/sprites/enemy_bat.png",   "res://assets/sprites/enemy_hound.png"],
	"twilight_sanctum": ["res://assets/sprites/enemy_knight.png", "res://assets/sprites/enemy_caster.png"],
	"inferno_chasm":    ["res://assets/sprites/enemy_hound.png", "res://assets/sprites/enemy_dasher.png"],
	"cursed_tomb":      ["res://assets/sprites/enemy_boss.png",  "res://assets/sprites/enemy_miniboss.png"],
}

func _make_card(stage: Dictionary) -> PanelContainer:
	var stage_id := String(stage.get("id", ""))
	var unlocked: bool = GameData.is_stage_unlocked(stage_id)
	var selected: bool = GameData.selected_stage == stage_id
	var stage_color := Color.html(String(stage.get("color", "#888888")))
	var card := PanelContainer.new()
	card.name = "Card_" + stage_id
	card.custom_minimum_size = Vector2(0, 220)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UIKit.card_style(stage_color))
	UIKit.set_card_glow(card, selected)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	card.add_child(hbox)

	# Portrait (tinted bg + 2 enemy icons + lock/selected state)
	var portrait := _make_stage_portrait(stage_id, stage_color, unlocked, selected)
	hbox.add_child(portrait)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 4)
	hbox.add_child(info)

	var name_lbl := Label.new()
	name_lbl.text = Stages.display_name(stage_id)
	name_lbl.add_theme_font_size_override("font_size", 28)
	name_lbl.add_theme_color_override("font_color", UIKit.TITLE_GOLD if selected else UIKit.TEXT_PRIMARY)
	info.add_child(name_lbl)

	var desc_lbl := Label.new()
	desc_lbl.text = Stages.display_desc(stage_id)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_font_size_override("font_size", 18)
	desc_lbl.add_theme_color_override("font_color", UIKit.TEXT_MUTED)
	info.add_child(desc_lbl)

	var time_lbl := Label.new()
	var tt: int = int(stage.get("total_time", 600))
	time_lbl.text = Localization.tr_key("stage_duration_fmt") % [tt / 60, tt % 60, int((stage.get("waves", []) as Array).size())]
	time_lbl.add_theme_font_size_override("font_size", 18)
	info.add_child(time_lbl)

	var cleared_diffs: Array = GameData.stages_cleared.get(stage_id, [])
	if cleared_diffs.size() > 0:
		var parts: Array = []
		for d in Difficulty.ORDER:
			if cleared_diffs.has(d):
				parts.append("★ " + Difficulty.display_name(d))
		var clear_lbl := Label.new()
		clear_lbl.text = Localization.tr_key("stage_cleared_fmt") % "  ".join(parts)
		clear_lbl.add_theme_font_size_override("font_size", 16)
		clear_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
		info.add_child(clear_lbl)

	var btn := Button.new()
	btn.name = "ActionBtn"
	# 모바일 터치 영역 최소 48dp 권장 — 720x1280 viewport 기준 88px ≈ 59dp.
	btn.custom_minimum_size = Vector2(0, 88)
	btn.add_theme_font_size_override("font_size", 22)
	_setup_button(btn, stage_id, stage)
	info.add_child(btn)

	return card

func _make_stage_portrait(stage_id: String, stage_color: Color, unlocked: bool, selected: bool) -> Control:
	var portrait := Control.new()
	portrait.name = "Portrait"
	portrait.custom_minimum_size = Vector2(168, 0)

	portrait.add_child(UIKit.plate(stage_color, selected))

	# Two enemy sprites diagonally arranged
	var sprites: Array = STAGE_PREVIEW.get(stage_id, [])
	if sprites.size() >= 1:
		var s1 := TextureRect.new()
		var p1: String = String(sprites[0])
		if ResourceLoader.exists(p1):
			s1.texture = load(p1)
		s1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s1.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		s1.custom_minimum_size = Vector2(72, 72)
		s1.set_anchors_preset(Control.PRESET_CENTER_LEFT)
		s1.offset_left = 8
		s1.offset_top = -84
		s1.offset_right = 112
		s1.offset_bottom = 20
		if not unlocked:
			s1.modulate = Color(0.2, 0.22, 0.34, 1.0)
		portrait.add_child(s1)

	if sprites.size() >= 2:
		var s2 := TextureRect.new()
		var p2: String = String(sprites[1])
		if ResourceLoader.exists(p2):
			s2.texture = load(p2)
		s2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		s2.custom_minimum_size = Vector2(60, 60)
		s2.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
		s2.offset_left = -94
		s2.offset_top = -4
		s2.offset_right = -6
		s2.offset_bottom = 84
		if not unlocked:
			s2.modulate = Color(0.2, 0.22, 0.34, 1.0)
		portrait.add_child(s2)

	if not unlocked:
		portrait.add_child(UIKit.lock_icon())

	return portrait

func _setup_button(btn: Button, stage_id: String, stage: Dictionary) -> void:
	for c in btn.pressed.get_connections():
		btn.pressed.disconnect(c["callable"])
	if not GameData.is_stage_unlocked(stage_id):
		var cost: int = int(stage.get("unlock_cost", 0))
		btn.text = Localization.tr_key("btn_unlock_fmt") % cost
		btn.disabled = GameData.gold < cost
		ButtonStyles.apply_stone(btn, ButtonStyles.LEADERBOARD)
		btn.pressed.connect(func(): _on_unlock_pressed(stage_id, cost))
	elif GameData.selected_stage == stage_id:
		btn.text = Localization.tr_key("btn_selected")
		btn.disabled = true
		ButtonStyles.apply_stone(btn, ButtonStyles.LEADERBOARD)
	else:
		btn.text = Localization.tr_key("btn_select")
		btn.disabled = false
		ButtonStyles.apply_stone(btn, ButtonStyles.STAGE)
		btn.pressed.connect(func(): _on_select_pressed(stage_id))

func _on_unlock_pressed(stage_id: String, cost: int) -> void:
	if GameData.try_unlock_stage(stage_id, cost):
		GameData.select_stage(stage_id)
		_refresh_all()

func _on_select_pressed(stage_id: String) -> void:
	if GameData.select_stage(stage_id):
		_refresh_all()

func _refresh_all() -> void:
	_refresh_gold()
	_build_cards()

func _refresh_gold() -> void:
	gold_label.text = Localization.tr_key("label_gold") % GameData.gold

func _on_back_pressed() -> void:
	Transition.change_scene("res://scenes/ui/MainMenu.tscn")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_on_back_pressed()
