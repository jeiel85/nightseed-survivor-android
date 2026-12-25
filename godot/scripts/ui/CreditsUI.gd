extends Control

## Credits / licenses. All text comes from Localization and the version from
## project settings (application/config/version, kept equal to the Android
## version/name in export_presets.cfg — tests/verify_save_resume.gd checks it),
## so this screen can no longer drift away from what is actually shipped.

const PRIVACY_URL := "https://jeiel85.github.io/nightseed-survivor-android/privacy.html"

@onready var btn_back: Button = $VBox/BtnBack
@onready var title_label: Label = $VBox/Title
@onready var version_label: Label = $VBox/VersionLabel
@onready var body: VBoxContainer = $VBox/Scroll/Body
@onready var btn_privacy: Button = $VBox/Scroll/Body/BtnPrivacy

# Section node prefix -> Localization key stem ("credits_<stem>_header/_body").
const SECTIONS := {
	"Art": "art",
	"Font": "font",
	"Engine": "engine",
	"Libs": "libs",
	"Audio": "audio",
	"Game": "game",
	"Privacy": "privacy",
}

func _ready() -> void:
	AudioManager.play_bgm("menu")
	btn_back.pressed.connect(_on_back_pressed)
	btn_privacy.pressed.connect(_on_privacy_pressed)
	ButtonStyles.apply(btn_privacy, ButtonStyles.NEUTRAL)
	Localization.language_changed.connect(_on_language_changed)
	_apply_text()

func _apply_text() -> void:
	title_label.text = Localization.tr_key("credits_title")
	version_label.text = "v" + app_version()
	for prefix in SECTIONS:
		var stem: String = SECTIONS[prefix]
		(body.get_node(prefix + "Header") as Label).text = Localization.tr_key("credits_%s_header" % stem)
		var text: String = Localization.tr_key("credits_%s_body" % stem)
		if stem == "engine":
			text = text % engine_version()
		(body.get_node(prefix + "Body") as Label).text = text
	btn_privacy.text = Localization.tr_key("credits_privacy_btn")
	btn_back.text = Localization.tr_key("btn_back")

static func app_version() -> String:
	return String(ProjectSettings.get_setting("application/config/version", "?"))

static func engine_version() -> String:
	var v: Dictionary = Engine.get_version_info()
	return "%d.%d.%d" % [int(v.get("major", 0)), int(v.get("minor", 0)), int(v.get("patch", 0))]

func _on_privacy_pressed() -> void:
	OS.shell_open(PRIVACY_URL)

func _on_language_changed(_lang: String) -> void:
	_apply_text()

func _on_back_pressed() -> void:
	Transition.change_scene("res://scenes/ui/MainMenu.tscn")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_on_back_pressed()
