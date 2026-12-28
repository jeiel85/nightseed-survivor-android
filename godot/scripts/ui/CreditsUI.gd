extends MenuPage

## Credits / licenses. All text comes from Localization and the version from
## project settings (application/config/version, kept equal to the Android
## version/name in export_presets.cfg — tests/verify_save_resume.gd checks it),
## so this screen can no longer drift away from what is actually shipped.

const PRIVACY_URL := "https://jeiel85.github.io/nightseed-survivor-android/privacy.html"
const SECTIONS := ["art", "font", "engine", "libs", "audio", "game", "privacy"]

var version_label: Label
var btn_privacy: Button

func _title_key() -> String:
	return "btn_credits_short"

func _apply_text() -> void:
	super()
	_clear_body()
	version_label = UIKit.label("v" + app_version(), 24, UIKit.INK_QUIET)
	body.add_child(version_label)
	for stem: String in SECTIONS:
		_gap(30)
		body.add_child(UIKit.label(Localization.tr_key("credits_%s_header" % stem), 30, UIKit.INK, true))
		_gap(6)
		var text: String = Localization.tr_key("credits_%s_body" % stem)
		body.add_child(UIKit.paragraph(text % engine_version() if stem == "engine" else text, 22, UIKit.INK_QUIET))
	_gap(20)
	btn_privacy = Button.new()
	btn_privacy.text = Localization.tr_key("credits_privacy_btn")
	btn_privacy.custom_minimum_size = Vector2(0, 80)
	btn_privacy.add_theme_font_size_override("font_size", 26)
	ButtonStyles.surface(btn_privacy)
	btn_privacy.pressed.connect(func() -> void: OS.shell_open(PRIVACY_URL))
	body.add_child(btn_privacy)
	_gap(24)

static func app_version() -> String:
	return String(ProjectSettings.get_setting("application/config/version", "?"))

static func engine_version() -> String:
	var v: Dictionary = Engine.get_version_info()
	return "%d.%d.%d" % [int(v.get("major", 0)), int(v.get("minor", 0)), int(v.get("patch", 0))]

func _on_back_pressed() -> void:
	Transition.change_scene("res://scenes/ui/SettingsUI.tscn")
