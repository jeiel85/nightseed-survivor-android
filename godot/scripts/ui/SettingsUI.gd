extends Control

# 모바일 게임 기본 설정 화면 (v0.31.0~).
# BGM/SFX 음량은 슬라이더 변경 즉시 AudioManager에 반영하고, 진동 토글은
# GameData에 저장만 한다 (실제 호출은 추후 SFX 콜사이트에서 GameData 체크).

@onready var title_label: Label = $VBox/Title
@onready var bgm_label: Label = $VBox/BgmRow/BgmLabel
@onready var bgm_slider: HSlider = $VBox/BgmRow/BgmSlider
@onready var bgm_value: Label = $VBox/BgmRow/BgmValue
@onready var sfx_label: Label = $VBox/SfxRow/SfxLabel
@onready var sfx_slider: HSlider = $VBox/SfxRow/SfxSlider
@onready var sfx_value: Label = $VBox/SfxRow/SfxValue
@onready var vibration_label: Label = $VBox/VibrationRow/VibrationLabel
@onready var vibration_check: CheckButton = $VBox/VibrationRow/VibrationCheck
@onready var btn_back: Button = $VBox/BtnBack

# The ad removal and the privacy links. Only where there is a shop (Android).
var _store_text: Label
var _store_title: Label
var _store_button: Button
var _privacy_button: Button
var _consent_button: Button

var _language_button: Button
var _credits_button: Button

func _ready() -> void:
	AudioManager.play_bgm("menu")
	_build_about_row()
	if Shop.supported:
		_build_store_rows()
	_apply_localized_text()
	_populate_from_data()
	bgm_slider.value_changed.connect(_on_bgm_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	vibration_check.toggled.connect(_on_vibration_toggled)
	btn_back.pressed.connect(_on_back_pressed)
	if Localization:
		Localization.language_changed.connect(_on_language_changed)
	UIKit.apply_screen_chrome(self, title_label, btn_back)
	_style_slider(bgm_slider)
	_style_slider(sfx_slider)
	var knob := UIKit.knob_texture(40, 40, true)
	for slider in [bgm_slider, sfx_slider]:
		slider.add_theme_icon_override("grabber", knob)
		slider.add_theme_icon_override("grabber_highlight", knob)
	vibration_check.add_theme_icon_override("checked", UIKit.knob_texture(92, 50, true))
	vibration_check.add_theme_icon_override("unchecked", UIKit.knob_texture(92, 50, false))
	vibration_check.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for value_lbl in [bgm_value, sfx_value]:
		value_lbl.add_theme_color_override("font_color", UIKit.TITLE_GOLD)

# Moonlight slider: dark recessed groove + pale fill so the settings screen
# shares the HUD/menu palette instead of the default gray theme.
func _style_slider(slider: HSlider) -> void:
	var groove := StyleBoxFlat.new()
	groove.bg_color = Color(0.08, 0.10, 0.16, 0.95)
	groove.border_color = Color(0.30, 0.36, 0.48, 0.8)
	groove.set_border_width_all(1)
	groove.set_corner_radius_all(8)
	groove.content_margin_top = 8
	groove.content_margin_bottom = 8
	var fill := StyleBoxFlat.new()
	fill.bg_color = UIKit.TITLE_GOLD
	fill.set_corner_radius_all(8)
	fill.content_margin_top = 8
	fill.content_margin_bottom = 8
	slider.add_theme_stylebox_override("slider", groove)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)

func _apply_localized_text() -> void:
	title_label.text = Localization.tr_key("settings_title")
	bgm_label.text = Localization.tr_key("settings_bgm")
	sfx_label.text = Localization.tr_key("settings_sfx")
	vibration_label.text = Localization.tr_key("settings_vibration")
	btn_back.text = Localization.tr_key("btn_back")
	_language_button.text = Localization.tr_key("btn_language_fmt") % Localization.current_label()
	_credits_button.text = Localization.tr_key("btn_credits_short")
	_refresh_store()

func _build_about_row() -> void:
	var row := HBoxContainer.new()
	row.name = "AboutRow"
	row.add_theme_constant_override("separation", 20)
	_language_button = Button.new()
	_language_button.name = "BtnLanguage"
	_language_button.pressed.connect(func() -> void: Localization.cycle_language())
	_credits_button = Button.new()
	_credits_button.name = "BtnCredits"
	_credits_button.pressed.connect(func() -> void: Transition.change_scene("res://scenes/ui/CreditsUI.tscn"))
	for button in [_language_button, _credits_button]:
		button.custom_minimum_size = Vector2(0, 72)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 24)
		ButtonStyles.apply_stone_secondary(button)
		row.add_child(button)
	$VBox.add_child(row)
	$VBox.move_child(row, vibration_label.get_parent().get_index() + 1)

func _build_store_rows() -> void:
	var row := HBoxContainer.new()
	row.name = "StoreRow"
	row.add_theme_constant_override("separation", 20)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_store_title = Label.new()
	_store_title.add_theme_font_size_override("font_size", 28)
	texts.add_child(_store_title)
	_store_text = Label.new()
	_store_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_store_text.add_theme_font_size_override("font_size", 22)
	_store_text.add_theme_color_override("font_color", Color(0.74, 0.78, 0.86))
	texts.add_child(_store_text)
	row.add_child(texts)
	_store_button = Button.new()
	_store_button.name = "StoreButton"
	_store_button.custom_minimum_size = Vector2(200, 84)
	_store_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_store_button.add_theme_font_size_override("font_size", 26)
	_store_button.pressed.connect(_on_store_pressed)
	row.add_child(_store_button)
	var links := HBoxContainer.new()
	links.add_theme_constant_override("separation", 20)
	_privacy_button = Button.new()
	_privacy_button.pressed.connect(func() -> void: OS.shell_open(Shop.PRIVACY_URL))
	_consent_button = Button.new()
	_consent_button.pressed.connect(Shop.change_consent)
	for link in [_privacy_button, _consent_button]:
		link.custom_minimum_size = Vector2(0, 72)
		link.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		link.add_theme_font_size_override("font_size", 24)
		ButtonStyles.apply_stone_secondary(link)
		links.add_child(link)
	var box: VBoxContainer = $VBox
	box.add_child(row)
	box.add_child(links)
	var at := vibration_label.get_parent().get_index() + 1
	box.move_child(row, at)
	box.move_child(links, at + 1)
	Shop.changed.connect(_refresh_store)

func _refresh_store() -> void:
	if _store_text == null:
		return
	var texts := {
		Shop.Offer.ASKING: "store_asking", Shop.Offer.OPEN: "store_open", Shop.Offer.WAITING: "store_waiting",
		Shop.Offer.OWNED: "store_owned", Shop.Offer.NO_PLAY: "store_no_play",
		Shop.Offer.NOT_ON_SALE: "store_not_on_sale", Shop.Offer.NO_ANSWER: "store_no_answer",
	}
	_store_title.text = Localization.tr_key("store_title")
	var text: String = Localization.tr_key(texts[Shop.offer])
	_store_text.text = text % Shop.PER_DAY if text.contains("%d") else text
	var open: bool = Shop.offer == Shop.Offer.OPEN
	_store_button.visible = open or Shop.offer in [Shop.Offer.NO_PLAY, Shop.Offer.NOT_ON_SALE, Shop.Offer.NO_ANSWER]
	_store_button.text = Shop.price if open else Localization.tr_key("store_check_again")
	if open:
		ButtonStyles.apply_amber(_store_button)
	else:
		ButtonStyles.apply_stone_secondary(_store_button)
	_privacy_button.text = Localization.tr_key("store_privacy")
	_consent_button.text = Localization.tr_key("store_consent")
	_consent_button.visible = Shop.consent_can_change

func _on_store_pressed() -> void:
	if Shop.offer == Shop.Offer.OPEN:
		Shop.buy()
	else:
		Shop.ask()

func _populate_from_data() -> void:
	bgm_slider.value = GameData.bgm_volume
	sfx_slider.value = GameData.sfx_volume
	vibration_check.button_pressed = GameData.vibration_enabled
	_refresh_value_labels()

func _refresh_value_labels() -> void:
	bgm_value.text = "%d%%" % int(round(GameData.bgm_volume * 100.0))
	sfx_value.text = "%d%%" % int(round(GameData.sfx_volume * 100.0))

func _on_bgm_changed(v: float) -> void:
	GameData.bgm_volume = clampf(v, 0.0, 1.0)
	AudioManager.set_bgm_volume(GameData.bgm_volume)
	GameData.save_data()
	_refresh_value_labels()

func _on_sfx_changed(v: float) -> void:
	GameData.sfx_volume = clampf(v, 0.0, 1.0)
	AudioManager.set_sfx_volume(GameData.sfx_volume)
	GameData.save_data()
	_refresh_value_labels()
	# 슬라이더 조작 결과 체감용 효과음 — 매 프레임 호출 부담을 피해 마지막 한 번만 들리도록 짧은 클릭.
	AudioManager.play("ui_click")

func _on_vibration_toggled(on: bool) -> void:
	GameData.vibration_enabled = on
	GameData.save_data()
	# 체감용 한 번 진동 — 토글 ON일 때만 (Haptics가 설정값을 확인한다).
	Haptics.buzz(Haptics.PREVIEW_MS)

func _on_language_changed(_lang: String) -> void:
	_apply_localized_text()

func _on_back_pressed() -> void:
	Transition.change_scene("res://scenes/ui/MainMenu.tscn")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_on_back_pressed()
