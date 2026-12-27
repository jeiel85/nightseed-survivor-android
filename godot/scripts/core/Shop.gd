extends Node

## The one thing the game sells (taking the ads away), and how many extras are
## left today. Talks to com.godot.game.StorePlugin on Android; on every other
## platform there is nothing to sell and `supported` stays false.
##
## An owner gets the same extras without an ad. The daily number is the same for
## everyone, so buying is not worse than watching.

signal changed
signal consent_done(can_ask_ads: bool)

enum Offer { ASKING, OPEN, WAITING, OWNED, NO_PLAY, NOT_ON_SALE, NO_ANSWER }

const PER_DAY := 10
const PRIVACY_URL := "https://jeiel85.github.io/nightseed-survivor-android/privacy.html"
const _STATES := {
	"open": Offer.OPEN, "waiting": Offer.WAITING, "owned": Offer.OWNED,
	"no_play": Offer.NO_PLAY, "not_on_sale": Offer.NOT_ON_SALE, "no_answer": Offer.NO_ANSWER,
}

var supported := false
var offer: Offer = Offer.ASKING
var price := ""
var consent_can_change := false
var file_path := "user://store.cfg"

var _native: Object = null
var _day := ""
var _used := 0

func _ready() -> void:
	load_kept()
	if OS.get_name() == "Android" and Engine.has_singleton("NightseedStore"):
		_native = Engine.get_singleton("NightseedStore")
		_native.connect("offer_changed", _on_offer_changed)
		_native.connect("consent_done", _on_consent_done)
		supported = true
		_native.ask()

func _notification(what: int) -> void:
	# A payment that was waited for, or a purchase made on another device.
	if what == NOTIFICATION_APPLICATION_RESUMED and _native:
		_native.ask()

func owned() -> bool:
	return offer == Offer.OWNED

func buy() -> void:
	if _native and offer == Offer.OPEN:
		_native.buy()

func ask() -> void:
	if _native:
		_native.ask()

func ask_consent() -> void:
	if _native:
		_native.askConsent()
	else:
		consent_done.emit(true)

func change_consent() -> void:
	if _native:
		_native.changeConsent()

func _on_offer_changed(state: String, cost: String) -> void:
	var to: Offer = _STATES.get(state, Offer.NO_ANSWER)
	# Play could not say: an owner stays one.
	if owned() and to in [Offer.NO_PLAY, Offer.NO_ANSWER]:
		return
	offer = to
	price = cost
	save_kept()
	changed.emit()

func _on_consent_done(can_ask_ads: bool, can_change: bool) -> void:
	consent_can_change = can_change
	consent_done.emit(can_ask_ads)
	changed.emit()

# --- extras a day -------------------------------------------------------------

func extras_left() -> int:
	return PER_DAY if _day != _today() else maxi(PER_DAY - _used, 0)

func take_extra() -> void:
	if _day != _today():
		_day = _today()
		_used = 0
	_used += 1
	save_kept()

func _today() -> String:
	return Time.get_date_string_from_system()

# --- kept on the device -------------------------------------------------------

func load_kept() -> void:
	var file := ConfigFile.new()
	if file.load(file_path) != OK:
		return
	if file.get_value("store", "owned", false):
		offer = Offer.OWNED
	_day = file.get_value("extras", "day", "")
	_used = file.get_value("extras", "used", 0)

func save_kept() -> void:
	var file := ConfigFile.new()
	file.set_value("store", "owned", owned())
	file.set_value("extras", "day", _day)
	file.set_value("extras", "used", _used)
	var error := file.save(file_path)
	if error != OK:
		push_warning("[Shop] could not save %s: %s" % [file_path, error_string(error)])
