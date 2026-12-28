extends MenuPage

## The chronicle, one chapter at a time, and the words it uses. Battle lines
## stay in story_dialogues.json; a chapter lists them after its text.

const TERMS := "terms"

var _tabs: HBoxContainer
var _open := ""

func _title_key() -> String:
	return "story_title"

func _build() -> void:
	_open = GameData.selected_stage
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 0)
	_column.add_child(_tabs)
	_column.move_child(_tabs, 1)
	var under := UIKit.line()
	_column.add_child(under)
	_column.move_child(under, 2)
	for stage in Stages.stages:
		_tabs.add_child(_tab(String(stage["id"])))
	_tabs.add_child(_tab(TERMS))

func _tab(id: String) -> Button:
	var b := Button.new()
	b.name = id
	b.custom_minimum_size = Vector2(0, 80)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", UIKit.TITLE_FONT)
	b.add_theme_font_size_override("font_size", 30)
	ButtonStyles.plain(b)
	b.pressed.connect(func() -> void:
		_open = id
		_apply_text()
		_scroll.scroll_vertical = 0)
	b.draw.connect(func() -> void:
		if _open == id:
			b.draw_rect(Rect2(0, b.size.y - 4, b.size.x, 4), UIKit.EMBER))
	return b

func _apply_text() -> void:
	super()
	for i in range(_tabs.get_child_count()):
		var b := _tabs.get_child(i) as Button
		var readable: bool = b.name == TERMS or GameData.is_stage_unlocked(b.name)
		b.text = Localization.tr_key("story_terms") if b.name == TERMS else str(i + 1)
		b.modulate.a = 1.0 if readable else 0.45
		b.queue_redraw()
	_clear_body()
	_gap(30)
	if _open == TERMS:
		_show_terms()
	else:
		_show_chapter(_open)
	_gap(40)

func _show_terms() -> void:
	for term in Story.get_terms():
		body.add_child(UIKit.label(_in_language(term, "name"), 34, UIKit.INK, true))
		for kind in ["short", "long"]:
			var text := _in_language(term, kind)
			if text != "":
				_gap(8)
				body.add_child(UIKit.paragraph(text, 25, UIKit.INK if kind == "long" else UIKit.INK_QUIET))
		_gap(34)

func _in_language(term: Dictionary, kind: String) -> String:
	return String(term.get("%s_%s" % [kind, Localization.current_lang], term.get(kind + "_en", "")))

func _show_chapter(id: String) -> void:
	var open: bool = GameData.is_stage_unlocked(id)
	body.add_child(UIKit.label(Stages.display_name(id), 42, UIKit.INK if open else UIKit.INK_QUIET, true))
	_gap(10)
	if not open:
		body.add_child(UIKit.paragraph(_how_to_open(id), 25, UIKit.INK_QUIET))
		return
	var summary := String(Story.get_stage_chapter(id).get("summary", ""))
	if summary != "":
		body.add_child(UIKit.paragraph(summary, 25, UIKit.INK_QUIET))
	for section in Story.get_chapter_sections(id):
		_gap(34)
		if not bool(section.get("unlocked", false)):
			body.add_child(UIKit.paragraph(_how_to_reveal(String(section.get("unlock", ""))), 24, UIKit.INK_FAINT))
			continue
		body.add_child(UIKit.label(String(section.get("heading", "")), 31, UIKit.INK, true))
		_gap(10)
		body.add_child(UIKit.paragraph(String(section.get("text", "")), 26))
	var spoken: Array = []
	for slot in ["intro", "boss_intro", "clear"]:
		spoken.append_array(Story.get_stage_lines(id, slot))
	if spoken.is_empty():
		return
	_gap(40)
	body.add_child(UIKit.line())
	_gap(26)
	body.add_child(UIKit.label(Localization.tr_key("story_section_battle_quotes"), 31, UIKit.INK, true))
	for entry in spoken:
		_gap(16)
		var speaker := String(entry.get("speaker", ""))
		if speaker != "":
			body.add_child(UIKit.label(speaker, 21, UIKit.EMBER_TEXT))
		body.add_child(UIKit.paragraph(String(entry.get("text", "")), 24, UIKit.INK_QUIET))

func _how_to_open(id: String) -> String:
	var before := ""
	for stage in Stages.stages:
		if String(stage["id"]) == id:
			break
		before = String(stage["id"])
	if before == "":
		return Localization.tr_key("story_locked_long")
	return Localization.tr_key("story_locked_prev_stage_fmt") % Stages.display_name(before)

func _how_to_reveal(unlock: String) -> String:
	match unlock:
		"stage_cleared":
			return Localization.tr_key("story_locked_clear_required")
		"campaign_cleared":
			return Localization.tr_key("story_locked_campaign_required")
	return Localization.tr_key("story_locked_long")
