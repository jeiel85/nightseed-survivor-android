extends MenuPage

## Volume and vibration apply at once. The ad removal and the privacy links
## appear only where there is a shop (Android).

var _store_button: Button

func _title_key() -> String:
	return "settings_title"

func _build() -> void:
	Shop.changed.connect(_apply_text)

func _apply_text() -> void:
	super()
	_clear_body()
	_store_button = null
	_volume("settings_bgm", GameData.bgm_volume, func(v: float) -> void:
		GameData.bgm_volume = v
		AudioManager.set_bgm_volume(v))
	_volume("settings_sfx", GameData.sfx_volume, func(v: float) -> void:
		GameData.sfx_volume = v
		AudioManager.set_sfx_volume(v)
		AudioManager.play("ui_click"))
	_vibration()
	_link(Localization.tr_key("settings_language"), Localization.current_label(), Localization.cycle_language)
	if Shop.supported:
		_store()
		_link(Localization.tr_key("store_privacy"), "", func() -> void: OS.shell_open(Shop.PRIVACY_URL))
		if Shop.consent_can_change:
			_link(Localization.tr_key("store_consent"), "", Shop.change_consent)
	_link(Localization.tr_key("btn_credits_short"), "", func() -> void: Transition.change_scene("res://scenes/ui/CreditsUI.tscn"))

func _row(caption: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 104)
	row.add_theme_constant_override("separation", 20)
	var name_label := UIKit.label(caption, 29)
	name_label.custom_minimum_size = Vector2(150, 0)
	name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(name_label)
	body.add_child(row)
	body.add_child(UIKit.line())
	return row

func _volume(key: String, value: float, apply: Callable) -> void:
	var row := _row(Localization.tr_key(key))
	var slider := HSlider.new()
	slider.name = key
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(0, 64)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var knob := UIKit.knob_texture(36, 36, true)
	for state in ["grabber", "grabber_highlight"]:
		slider.add_theme_icon_override(state, knob)
	slider.add_theme_stylebox_override("slider", _groove(UIKit.SURFACE_UP))
	for state in ["grabber_area", "grabber_area_highlight"]:
		slider.add_theme_stylebox_override(state, _groove(UIKit.EMBER))
	row.add_child(slider)
	var number := UIKit.label("%d" % roundi(value * 100.0), 27, UIKit.INK_QUIET)
	number.custom_minimum_size = Vector2(60, 0)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	number.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(number)
	slider.value_changed.connect(func(v: float) -> void:
		apply.call(clampf(v, 0.0, 1.0))
		GameData.save_data()
		number.text = "%d" % roundi(v * 100.0))

static func _groove(color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(4)
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb

func _vibration() -> void:
	var row := _row(Localization.tr_key("settings_vibration"))
	(row.get_child(0) as Label).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var check := CheckButton.new()
	check.name = "Vibration"
	check.button_pressed = GameData.vibration_enabled
	check.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	check.add_theme_icon_override("checked", UIKit.knob_texture(88, 48, true))
	check.add_theme_icon_override("unchecked", UIKit.knob_texture(88, 48, false))
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		check.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	check.add_theme_stylebox_override("focus", UIKit.focus_style())
	check.toggled.connect(func(on: bool) -> void:
		GameData.vibration_enabled = on
		GameData.save_data()
		# One buzz to feel it; Haptics itself looks at the setting.
		Haptics.buzz(Haptics.PREVIEW_MS))
	row.add_child(check)

# A whole row that can be pressed, with the current value at its end.
func _link(caption: String, value: String, action: Callable) -> void:
	var b := Button.new()
	b.text = caption
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 96)
	b.add_theme_font_size_override("font_size", 29)
	ButtonStyles.plain(b)
	b.pressed.connect(action)
	if value != "":
		var l := UIKit.label(value, 27, UIKit.INK_QUIET)
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(l)
	body.add_child(b)
	body.add_child(UIKit.line())

func _store() -> void:
	var texts := {
		Shop.Offer.ASKING: "store_asking", Shop.Offer.OPEN: "store_open", Shop.Offer.WAITING: "store_waiting",
		Shop.Offer.OWNED: "store_owned", Shop.Offer.NO_PLAY: "store_no_play",
		Shop.Offer.NOT_ON_SALE: "store_not_on_sale", Shop.Offer.NO_ANSWER: "store_no_answer",
	}
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 150)
	row.add_theme_constant_override("separation", 20)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 6)
	col.add_child(UIKit.label(Localization.tr_key("store_title"), 29))
	var text: String = Localization.tr_key(texts[Shop.offer])
	col.add_child(UIKit.paragraph(text % Shop.PER_DAY if text.contains("%d") else text, 22, UIKit.INK_QUIET))
	row.add_child(col)
	var open: bool = Shop.offer == Shop.Offer.OPEN
	if open or Shop.offer in [Shop.Offer.NO_PLAY, Shop.Offer.NOT_ON_SALE, Shop.Offer.NO_ANSWER]:
		_store_button = Button.new()
		_store_button.name = "StoreButton"
		_store_button.text = Shop.price if open else Localization.tr_key("store_check_again")
		_store_button.custom_minimum_size = Vector2(180, 80)
		_store_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_store_button.add_theme_font_size_override("font_size", 27)
		if open:
			ButtonStyles.solid(_store_button)
		else:
			ButtonStyles.surface(_store_button)
		_store_button.pressed.connect(Shop.buy if open else Shop.ask)
		row.add_child(_store_button)
	body.add_child(row)
	body.add_child(UIKit.line())
