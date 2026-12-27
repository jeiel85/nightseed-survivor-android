extends SceneTree

## The ad removal and the daily number of extras, without Google Play: the shop
## is told what the Android side would tell it.
## Run: godot --headless --path godot -s tests/verify_shop.gd

const FILE := "user://verify_store.cfg"

var _failures: Array = []
var _checks := 0

func _initialize() -> void:
	_run()

func _check(ok: bool, what: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(what)

func _run() -> void:
	await process_frame
	DirAccess.remove_absolute(FILE)
	var shop: Node = root.get_node("/root/Shop")
	var ads: Node = root.get_node("/root/AdManager")
	shop.file_path = FILE
	var granted: Array = []
	var failed: Array = []
	ads.rewarded_granted.connect(func(tag: String) -> void: granted.append(tag))
	ads.rewarded_failed.connect(func(tag: String, _why: String) -> void: failed.append(tag))

	_check(not shop.supported, "there is no shop off Android")
	_check(not ads.is_rewarded_ready(), "no ad and not bought: nothing is offered")
	ads.show_rewarded("revive")
	_check(granted.is_empty() and failed == ["revive"], "no reward without an ad")
	_check(shop.extras_left() == shop.PER_DAY, "a failed ad costs nothing")

	shop._on_offer_changed("open", "₩3,900")
	_check(shop.offer == shop.Offer.OPEN and shop.price == "₩3,900", "price from Play")
	shop._on_offer_changed("waiting", "")
	_check(not shop.owned() and not ads.is_rewarded_ready(), "an unpaid purchase gives nothing yet")

	shop._on_offer_changed("owned", "")
	_check(ads.is_rewarded_ready(), "an owner needs no ad")
	for i in range(shop.PER_DAY):
		ads.show_rewarded("double_gold")
	_check(granted.size() == shop.PER_DAY, "every extra of the day was given")
	_check(shop.extras_left() == 0 and not ads.is_rewarded_ready(), "the day's number is used up")
	ads.show_rewarded("double_gold")
	_check(granted.size() == shop.PER_DAY, "not one more than the day's number")

	shop._on_offer_changed("no_answer", "")
	_check(shop.owned(), "an owner stays one while Play cannot be reached")

	shop.offer = shop.Offer.ASKING
	shop._used = 0
	shop.load_kept()
	_check(shop.owned() and shop.extras_left() == 0, "both are kept on the device")
	shop._day = "2000-01-01"
	_check(shop.extras_left() == shop.PER_DAY, "another day starts over")

	shop._on_offer_changed("open", "₩3,900")
	_check(not shop.owned(), "a refund takes it back")
	shop.offer = shop.Offer.ASKING
	shop.load_kept()
	_check(not shop.owned(), "and is remembered")

	DirAccess.remove_absolute(FILE)
	if _failures.is_empty():
		print("VERIFY_SHOP: ALL OK (%d checks)" % _checks)
	else:
		for f in _failures:
			print("VERIFY_SHOP FAIL: ", f)
	quit(0 if _failures.is_empty() else 1)
