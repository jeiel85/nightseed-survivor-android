extends SceneTree

## Renders the main screens at phone size and saves them to screens/ next to the
## project. CI runs it under xvfb and uploads the folder, so a layout can be
## looked at without a device.
## Run: godot --path godot --resolution 540x960 -s tests/screenshot_gallery.gd
##
## Saves are redirected, like in sim_afk_run.gd.

const SCRATCH := "user://gallery"
const MENUS := ["MainMenu", "CharacterSelect", "StageSelect", "ShopUI", "SettingsUI", "StoryUI", "CreditsUI"]

var _dir: String

func _initialize() -> void:
	_dir = ProjectSettings.globalize_path("res://").path_join("../screens")
	DirAccess.make_dir_recursive_absolute(_dir)
	DirAccess.make_dir_recursive_absolute(SCRATCH)
	for entry in [["GameData", "save_data.json"], ["RunPersist", "run_save.json"]]:
		var n := root.get_node_or_null(String(entry[0]))
		if n != null:
			n.set("save_path", SCRATCH + "/" + String(entry[1]))
	_run()

func _shot(n: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_dir.path_join(n + ".png"))
	print("SCREENSHOT: " + n)

func _run() -> void:
	await create_timer(0.3).timeout
	root.get_node("/root/GameData").set("gold", 1234)
	root.get_node("/root/Localization").set_language("ko")
	for i in range(MENUS.size()):
		change_scene_to_file("res://scenes/ui/%s.tscn" % MENUS[i])
		await create_timer(1.2).timeout
		await _shot("%02d_%s" % [i, MENUS[i]])
		if MENUS[i] == "CharacterSelect":
			current_scene._show("spirit_sister")
			await create_timer(0.3).timeout
			await _shot("01b_CharacterSelect_locked")
	# The shop exists only on Android; here it is told what Play would tell it.
	var shop := root.get_node("/root/Shop")
	shop.file_path = SCRATCH + "/store.cfg"
	shop.supported = true
	shop.consent_can_change = true
	shop._on_offer_changed("open", "₩3,900")
	change_scene_to_file("res://scenes/ui/SettingsUI.tscn")
	await create_timer(1.0).timeout
	await _shot("07_Settings_store")
	shop._on_offer_changed("owned", "")
	await create_timer(0.3).timeout
	await _shot("08_Settings_owner")
	root.get_node("/root/Localization").set_language("en")
	change_scene_to_file("res://scenes/ui/MainMenu.tscn")
	await create_timer(1.0).timeout
	await _shot("09_MainMenu_en")
	root.get_node("/root/Localization").set_language("ko")
	var stages: Array = ["forest", "frozen_wastes", "twilight_sanctum", "inferno_chasm", "cursed_tomb"]
	for i in range(stages.size()):
		await _battle(stages[i], 10 + i, i == 0)
	# The title with a run to go back to, on a tablet and on a tall phone.
	var persist := root.get_node("/root/RunPersist")
	persist.capture_from(current_scene)
	persist.commit()
	root.get_node("/root/GameData").set("selected_character", "spirit_sister")
	for shape in [["26_MainMenu_tablet", Vector2i(1080, 1728)], ["27_MainMenu_tall", Vector2i(864, 1920)]]:
		root.size = shape[1]
		change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		await create_timer(1.4).timeout
		await _shot(shape[0])
	current_scene._on_play_pressed()
	await create_timer(0.4).timeout
	await _shot("28_MainMenu_confirm")
	await _feature_graphic()
	print("GALLERY: DONE")
	quit(0)

func _battle(stage: String, index: int, full: bool) -> void:
	root.get_node("/root/GameData").set("selected_stage", stage)
	change_scene_to_file("res://scenes/main/GameRoot.tscn")
	await create_timer(5.0).timeout
	var gr := current_scene
	var player: Node = gr.get_node("Player")
	player.grant_safety(999.0)
	for w in ["Fire Wisp", "Star Needle", "Spirit Orb"]:
		gr._on_upgrade_chosen("new:" + w)
	var spawner: Node = gr.wave_manager._spawner
	spawner.spawn_ring(26)
	await create_timer(2.2).timeout
	await _close_levelups(gr)
	await _shot("%d_battle_%s" % [index, stage])
	if not full:
		return
	gr.moon_burst.charge = 999
	await create_timer(0.1).timeout
	await _shot("19_moon_ready")
	gr.moon_burst.fire()
	await create_timer(0.12).timeout
	await _shot("20_ultimate")
	await create_timer(1.0).timeout
	await _close_levelups(gr)
	gr.hud.show_banner(root.get_node("/root/Localization").tr_key("swarm_warning"), Color(1.0, 0.5, 0.4))
	for k in ["heart", "magnet", "bomb", "chest"]:
		gr._drop(k, player.global_position + Vector2(-90 + 60 * ["heart", "magnet", "bomb", "chest"].find(k), 80))
	await create_timer(0.6).timeout
	await _shot("21_drops_banner")
	await _close_levelups(gr)
	gr._open_chest()
	await create_timer(2.4).timeout
	await _shot("22_chest")
	gr.chest_ui._close()
	player.add_xp(400)
	await create_timer(0.8).timeout
	await _shot("23_levelup")
	await _close_levelups(gr)
	gr._show_result(true)
	await create_timer(1.6).timeout
	await _shot("24_result_victory")
	gr._show_result(false)
	await create_timer(1.6).timeout
	await _shot("25_result_defeat")
	paused = false

func _close_levelups(gr: Node) -> void:
	for _i in range(40):
		if not gr.level_up_ui.visible:
			return
		gr.level_up_ui._on_card_selected(0, true)
		await create_timer(0.1).timeout

# The store's 1024x500 banner, from the title picture itself.
func _feature_graphic() -> void:
	current_scene.queue_free()
	await process_frame
	root.size = Vector2i(1024, 500)
	var board := Control.new()
	root.add_child(board)
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	await process_frame
	var view := board.get_viewport_rect().size
	var camp := TitleCamp.new()
	camp.size = Vector2(view.x * 1.48, view.y)
	board.add_child(camp)
	camp.dress("vagrant", "forest")
	camp.place(Vector2(camp.size.x * 0.5 + view.y * 0.1, view.y * 0.74), view.y / 580.0)
	var title := Label.new()
	title.text = "잔불의\n밤"
	title.add_theme_font_override("font", load("res://assets/fonts/title_font.tres"))
	title.add_theme_font_size_override("font_size", int(view.y * 0.29))
	title.add_theme_constant_override("line_spacing", int(view.y * -0.04))
	title.add_theme_color_override("font_color", Color(0.925, 0.886, 0.816))
	board.add_child(title)
	title.position = Vector2(view.x * 0.055, view.y * 0.15)
	await create_timer(1.2).timeout
	await _shot("29_feature_graphic")
	board.queue_free()
