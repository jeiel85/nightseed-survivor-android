extends SceneTree

## Headless smoke test for the UI asset wiring pass: every reworked scene must
## instantiate, and every node path the scripts bind via @onready must exist.
## Run: godot --headless --path godot -s tests/verify_ui_wiring.gd

const CHECKS := {
	"res://scenes/main/HUD.tscn": [
		"TopBar/TimeRow/TimeLabel",
		"TopBar/TimeRow/TimeIcon",
		"TopBar/StatsRow/KillCell/KillIcon",
		"TopBar/Loadout",
		"Banner",
	],
	"res://scenes/main/GameRoot.tscn": [
		"ResultPanel/Panel/VBox/TitleWrap/Title",
		"ResultPanel/Panel/VBox/Stats",
		"ResultPanel/Panel/VBox/GoldRow/GoldIcon",
		"ResultPanel/Panel/VBox/GoldRow/GoldLabel",
	],
	"res://scenes/ui/MainMenu.tscn": [
		"Camp",
		"Title",
		"Bottom/Loadout/BtnCharacter/Value",
		"Bottom/Loadout/BtnStage/Value",
		"Bottom/Loadout/BtnDifficulty/Value",
		"Bottom/ResumeBox/BtnResume/Info",
		"Bottom/BtnPlay",
		"Bottom/Nav/BtnShop",
		"Bottom/Nav/BtnStory",
		"Bottom/Nav/BtnLeaderboard",
		"Bottom/Nav/BtnSettings",
	],
	"res://scenes/ui/VirtualJoystick.tscn": [
		"Area",
	],
}

const TEXTURES := [
	"res://assets/sprites/ui/icon_reward/icon_reward_coins.png",
	"res://assets/sprites/ui/icon_hud/icon_hud_timer.png",
	"res://assets/sprites/ui/icon_hud/icon_hud_kills.png",
	"res://assets/sprites/ui/icon_hud/icon_hud_ultimate.png",
	"res://assets/sprites/ui/icon_hud/icon_hud_reroll.png",
	"res://assets/sprites/pickup_chest.png",
	"res://assets/sprites/title/campfire.png",
	"res://assets/sprites/title/hero_vagrant.png",
	"res://assets/sprites/title/hero_spirit_sister.png",
	"res://assets/sprites/title/hero_hunter.png",
	"res://assets/sprites/title/hero_berserker.png",
	"res://assets/sprites/title/hero_pyromancer.png",
]

func _initialize() -> void:
	_run()

func _press(key: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = down
		root.push_input(event)
	await process_frame
	await process_frame

# On a PC the stage has to be reachable with Tab and Enter alone.
func _keyboard(failures: Array) -> void:
	await process_frame
	var data: Node = root.get_node("/root/GameData")
	data.save_path = "user://verify_ui_wiring.json"
	data.unlocked_stages = ["forest", "frozen_wastes"]
	data.selected_stage = "forest"
	var page: Control = load("res://scenes/ui/StageSelect.tscn").instantiate()
	root.add_child(page)
	await process_frame
	await _press(KEY_TAB)
	await _press(KEY_TAB)
	await _press(KEY_ENTER)
	if data.selected_stage != "frozen_wastes":
		failures.append("KEYBOARD: Tab, Tab, Enter chose %s" % data.selected_stage)
	var held := root.gui_get_focus_owner()
	if held == null or String(held.name) != "frozen_wastes":
		failures.append("KEYBOARD: the focus was lost after choosing (%s)" % held)
	page.free()
	DirAccess.remove_absolute(data.save_path)

func _run() -> void:
	var failures: Array = []
	for scene_path in CHECKS:
		var packed = load(scene_path)
		if packed == null or not (packed is PackedScene):
			failures.append("LOAD FAIL: %s" % scene_path)
			continue
		var inst: Node = (packed as PackedScene).instantiate()
		for node_path in CHECKS[scene_path]:
			if inst.get_node_or_null(NodePath(node_path)) == null:
				failures.append("MISSING NODE: %s :: %s" % [scene_path, node_path])
		inst.free()
	for tex_path in TEXTURES:
		var tex = load(tex_path)
		if tex == null or not (tex is Texture2D):
			failures.append("TEXTURE FAIL: %s" % tex_path)
	await _keyboard(failures)
	if failures.is_empty():
		print("VERIFY_UI_WIRING: ALL OK")
	else:
		for f in failures:
			printerr(f)
		print("VERIFY_UI_WIRING: %d FAILURE(S)" % failures.size())
	quit(0 if failures.is_empty() else 1)
