extends MenuPage

## One strip per stage, cut from the ground it is fought on, with two of the
## things that live there.

const GROUND := "res://assets/sprites/ground_%s.webp"
const FOES: Dictionary = {
	"forest": ["enemy_slime", "enemy_bat"],
	"frozen_wastes": ["enemy_bat", "enemy_hound"],
	"twilight_sanctum": ["enemy_knight", "enemy_caster"],
	"inferno_chasm": ["enemy_hound", "enemy_dasher"],
	"cursed_tomb": ["enemy_boss", "enemy_miniboss"],
}

func _title_key() -> String:
	return "choose_stage"

func _shows_gold() -> bool:
	return true

func _build() -> void:
	body.add_theme_constant_override("separation", 14)

func _apply_text() -> void:
	super()
	_clear_body()
	for stage in Stages.stages:
		body.add_child(_strip(stage))

func _strip(stage: Dictionary) -> Button:
	var id := String(stage["id"])
	var open: bool = GameData.is_stage_unlocked(id)
	var chosen: bool = GameData.selected_stage == id
	var strip := Button.new()
	strip.name = id
	strip.custom_minimum_size = Vector2(0, 188)
	strip.clip_contents = true
	strip.focus_mode = Control.FOCUS_NONE
	# A drag that starts on a strip still scrolls the list.
	strip.mouse_filter = Control.MOUSE_FILTER_PASS
	ButtonStyles.plain(strip)
	strip.disabled = not open
	strip.pressed.connect(func() -> void:
		if GameData.select_stage(id):
			_apply_text())
	var ground := UIKit.picture(GROUND % String(stage["bg"]["ground"]), Vector2.ZERO)
	ground.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	ground.modulate = Color(1.0, 0.88, 0.74) if chosen else (Color(0.66, 0.63, 0.64) if open else Color(0.42, 0.42, 0.48))
	strip.add_child(ground)
	var foes: Array = FOES.get(id, [])
	for i in range(foes.size()):
		var foe := UIKit.picture("res://assets/sprites/%s.png" % foes[i], Vector2.ZERO)
		foe.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
		foe.offset_left = -300 + i * 128
		foe.offset_right = -148 + i * 128
		foe.offset_top = 14 + i * 26
		foe.offset_bottom = -20 + i * 14
		foe.modulate = Color.WHITE if chosen else (Color(0.66, 0.64, 0.68) if open else Color(0.17, 0.17, 0.21))
		strip.add_child(foe)
	strip.add_child(_shade())
	var text := VBoxContainer.new()
	text.add_theme_constant_override("separation", 4)
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.set_anchors_preset(Control.PRESET_FULL_RECT)
	text.offset_left = 26
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(text)
	text.add_child(UIKit.label(Stages.display_name(id), 38, UIKit.INK if open else UIKit.INK_QUIET, true))
	text.add_child(UIKit.label(Stages.display_desc(id), 21, UIKit.INK_QUIET))
	if chosen:
		text.add_child(UIKit.label(Localization.tr_key("btn_selected"), 23, UIKit.EMBER_TEXT))
	var cleared: Array = []
	for d in Difficulty.ORDER:
		if (GameData.stages_cleared.get(id, []) as Array).has(d):
			cleared.append(Difficulty.display_name(d))
	if not cleared.is_empty():
		text.add_child(UIKit.label(Localization.tr_key("stage_cleared_fmt") % ", ".join(cleared), 21, UIKit.INK))
	if not open:
		var cost := int(stage.get("unlock_cost", 0))
		var buy := Button.new()
		buy.name = "Unlock"
		buy.text = Localization.tr_key("btn_unlock_fmt") % cost
		buy.disabled = GameData.gold < cost
		buy.custom_minimum_size = Vector2(230, 64)
		buy.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		buy.add_theme_font_size_override("font_size", 24)
		ButtonStyles.surface(buy)
		buy.pressed.connect(func() -> void:
			if GameData.try_unlock_stage(id, cost):
				GameData.select_stage(id)
				_apply_text())
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(0, 4)
		text.add_child(gap)
		text.add_child(buy)
	if chosen:
		var mark := ColorRect.new()
		mark.color = UIKit.EMBER
		mark.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		mark.offset_right = 6
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		strip.add_child(mark)
	return strip

# Dark where the words are, clear where the creatures are.
func _shade() -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(UIKit.NIGHT, 0.94))
	g.set_color(1, Color(UIKit.NIGHT, 0.0))
	g.add_point(0.42, Color(UIKit.NIGHT, 0.80))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 128
	tex.height = 4
	var shade := TextureRect.new()
	shade.texture = tex
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return shade
