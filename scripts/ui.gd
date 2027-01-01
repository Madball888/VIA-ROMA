class_name GameUI
extends Control

signal action_selected(action, value)

const Data = preload("res://scripts/data.gd")
const Portrait = preload("res://scripts/portrait.gd")
const MapView = preload("res://scripts/map_view.gd")

var game: Node
var font: Font
var screen = ""
var buttons: Array[Button] = []
var screen_serial = 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	font = load("res://assets/fonts/Cinzel.ttf")
	var ui_theme = Theme.new()
	ui_theme.default_font = font
	ui_theme.default_font_size = 16
	theme = ui_theme

func show_screen(id: String) -> void:
	screen = id
	screen_serial += 1
	visible = true
	for child in get_children():
		remove_child(child)
		child.queue_free()
	buttons.clear()
	match screen:
		"title": _build_title()
		"difficulty": _build_difficulty()
		"select": _build_select()
		"stage_select": _build_stage_select()
		"intro", "camp_intro": _build_intro()
		"story": _build_story()
		"map": _build_map()
		"options": _build_options()
		"controls": _build_controls()
		"inventory": _build_inventory()
		"pause": _build_pause()
		"stage_clear": _build_stage_clear()
		"continue": _build_continue()
		"over", "win": _build_end()
	call_deferred("_focus_first", screen_serial)

func _focus_first(serial: int) -> void:
	if serial != screen_serial or not visible:
		return
	for button in buttons:
		if is_instance_valid(button) and button.is_visible_in_tree() and not button.disabled:
			button.grab_focus()
			return

func _background(path: String, darkness: float = 0.5) -> void:
	var image = TextureRect.new()
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_SCALE
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(path):
		image.texture = load(path)
	add_child(image)
	var shade = ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.09, 0.063, 0.047, darkness)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var top = ColorRect.new()
	top.position = Vector2.ZERO
	top.size = Vector2(Data.WIDTH, 2)
	top.color = Color(0.64, 0.086, 0.13, 0.8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)

func _content(margin: float = 38.0, separation: int = 10) -> VBoxContainer:
	var box = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = margin
	box.offset_top = margin * 0.55
	box.offset_right = -margin
	box.offset_bottom = -margin * 0.55
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", separation)
	add_child(box)
	return box

func _label(parent: Node, text: String, font_size: int = 16, color: Color = Color("#f2e7c9"), alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = false) -> Label:
	var label = Label.new()
	label.text = text
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = alignment
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _button(parent: Node, text: String, action: String, value: Variant = null, width: float = 320.0, font_size: int = 15) -> Button:
	var button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(width, 42)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_override("font", font)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color("#f2e7c9"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_focus_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color("#6e5a44"))
	button.add_theme_stylebox_override("normal", _style(Color("#8f1620"), Color("#c1121f")))
	button.add_theme_stylebox_override("hover", _style(Color("#c1121f"), Color("#d7a93c")))
	button.add_theme_stylebox_override("pressed", _style(Color("#6f0e16"), Color("#d7a93c")))
	button.add_theme_stylebox_override("focus", _style(Color(0, 0, 0, 0), Color("#f2e7c9"), 2))
	button.add_theme_stylebox_override("disabled", _style(Color("#211713"), Color("#4b322b")))
	button.pressed.connect(_emit_action.bind(action, value))
	parent.add_child(button)
	buttons.append(button)
	return button

func _style(background: Color, border: Color, width: int = 1) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(width)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _emit_action(action: String, value: Variant) -> void:
	action_selected.emit(action, value)

func _build_title() -> void:
	_background("res://assets/story/frontier.jpg", 0.58)
	var box = _content(34, 6)
	_label(box, "STEEL · BLOOD · NO PARDONS", 11, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "VIA ROMA", 54, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "STEEL OF THE LEGIONS", 16, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "A disgraced soldier. Nine brutal fights. No pardons.", 13, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER)
	_button(box, "Start game", "start_game", null, 340)
	_button(box, "Stage select", "stage_select", null, 340)
	_button(box, "Score attack", "score_attack", null, 340)
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	_button(row, "Options", "options", null, 150, 12)
	_button(row, "Controls", "controls", null, 150, 12)
	_button(row, "Inventory", "inventory", null, 150, 12)
	_button(box, "Sound off — click to unmute" if game.audio.muted else "Sound on — click to mute", "toggle_mute", null, 340, 11)
	_label(box, "A/D move · W/S depth · J light · K heavy · L kick · Space jump · Shift parry · E dash · I fury · U execute", 10, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "Native Godot 4 · CharacterBody2D movement · Keyboard + Xbox controller · Developed with generative AI tools", 11, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER)

func _build_difficulty() -> void:
	_background("res://assets/backgrounds/arena.jpg", 0.62)
	var box = _content()
	_label(box, "CHOOSE YOUR BURDEN", 11, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "SELECT DIFFICULTY", 34, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "The road north is the same. What waits on it is not.", 13, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(row)
	for key in ["story", "warrior", "barbarian"]:
		var diff: Dictionary = Data.DIFFICULTIES[key]
		var card = VBoxContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_constant_override("separation", 10)
		row.add_child(card)
		_label(card, diff["label"], 24, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
		var desc = _label(card, diff["desc"], 13, Color("#e9dcc0"), HORIZONTAL_ALIGNMENT_CENTER, true)
		desc.custom_minimum_size = Vector2(0, 74)
		_label(card, "FOE HP ×%.2f\nFOE DMG ×%.2f\nLIVES %d" % [diff["enemy_hp"], diff["enemy_dmg"], diff["lives"]], 12, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER)
		var button = _button(card, "Choose " + diff["label"], "difficulty", key, 230, 13)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(box, "Back", "back", null, 180, 12)

func _build_select() -> void:
	_background("res://assets/backgrounds/arena.jpg", 0.64)
	var box = _content(30, 8)
	_label(box, "CHAPTER 0 · THE ROAD NORTH", 11, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "SELECT YOUR FIGHTER", 32, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_CENTER)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(row)
	for key in ["player", "gladiator", "auxilia"]:
		var character: Dictionary = Data.CHARS[key]
		var card = VBoxContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_constant_override("separation", 5)
		row.add_child(card)
		if key == "gladiator":
			var portrait = Portrait.new()
			portrait.kind = key
			portrait.custom_minimum_size = Vector2(0, 128)
			card.add_child(portrait)
		else:
			var image = TextureRect.new()
			image.texture = load("res://art/%s/idle.png" % key)
			image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			image.custom_minimum_size = Vector2(0, 128)
			card.add_child(image)
		_label(card, character["name"], 23, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
		_label(card, character["latin"], 11, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER)
		var desc = _label(card, character["desc"], 11, Color("#e9dcc0"), HORIZONTAL_ALIGNMENT_LEFT, true)
		desc.custom_minimum_size = Vector2(0, 82)
		_label(card, "VITA %d   SPEED ×%.2f   POWER ×%.2f" % [character["hp"], character["spd"], character["dmg"]], 10, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER)
		var button = _button(card, "Choose " + character["name"], "fighter", key, 220, 13)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(box, "Back", "back", null, 160, 11)

func _build_stage_select() -> void:
	_background("res://assets/backgrounds/forest.jpg", 0.67)
	var box = _content(28, 6)
	_label(box, "SCORE ATTACK" if game.mode == "score" else "ARCADE STAGE SELECT", 11, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "CHOOSE YOUR BATTLEFIELD", 28, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_CENTER)
	var fighter_row = HBoxContainer.new()
	fighter_row.alignment = BoxContainer.ALIGNMENT_CENTER
	fighter_row.add_theme_constant_override("separation", 8)
	box.add_child(fighter_row)
	for key in ["player", "gladiator", "auxilia"]:
		var label = Data.CHARS[key]["name"]
		if game.character == key:
			label = "✓ " + label
		_button(fighter_row, label, "set_character", key, 190, 11)
	for camp in range(3):
		_label(box, Data.CAMPAIGNS[camp], 11, Color("#d7a93c"))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		box.add_child(row)
		for i in range(Data.STAGES.size()):
			var stage: Dictionary = Data.STAGES[i]
			if stage["camp"] != camp:
				continue
			var button = _button(row, stage["name"], "choose_stage", i, 260, 11)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.tooltip_text = stage["sub"]
	_button(box, "Back to title", "back", null, 190, 11)

func _build_intro() -> void:
	var slides: Array = Data.INTRO_SLIDES if screen == "intro" else Data.CAMP_INTROS[Data.STAGES[game.stage_index]["camp"]]
	var index = clampi(game.intro_slide, 0, slides.size() - 1)
	var slide: Dictionary = slides[index]
	_background(slide["img"], 0.42)
	var box = _content(54, 14)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	_label(box, "%s · %d OF %d" % ["PROLOGUE" if screen == "intro" else "CAMPAIGN", index + 1, slides.size()], 12, Color("#d7a93c"))
	var title = _label(box, slide["title"], 32, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_LEFT, true)
	title.custom_minimum_size = Vector2(650, 0)
	var text = _label(box, slide["text"], 16, Color("#e9dcc0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	text.custom_minimum_size = Vector2(650, 130)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	var last = index >= slides.size() - 1
	_button(row, "To battle" if last and screen == "camp_intro" else "March to the arena" if last else "Continue", "intro_next", null, 280)
	_button(row, "Skip intro", "intro_skip", null, 180, 12)

func _build_story() -> void:
	var stage: Dictionary = Data.STAGES[game.stage_index]
	_background("res://assets/backgrounds/%s.jpg" % stage["deco"], 0.62)
	var box = _content(54, 12)
	_label(box, "%s · %d CLEARED · %s" % [Data.CAMPAIGNS[stage["camp"]], game.cleared.size(), Data.DIFFICULTIES[game.difficulty]["label"]], 11, Color("#d7a93c"))
	var title = _label(box, stage["name"], 36, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_LEFT, true)
	title.custom_minimum_size = Vector2(700, 0)
	_label(box, stage["sub"].to_upper(), 13, Color("#a08a68"))
	var story = _label(box, stage["story"], 17, Color("#e9dcc0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	story.custom_minimum_size = Vector2(680, 120)
	_button(box, "Fight", "fight", null, 260)
	_button(box, "Back", "back", null, 180, 12)

func _build_map() -> void:
	_background("res://assets/backgrounds/forest.jpg", 0.7)
	var box = _content(24, 5)
	_label(box, "%d OF %d STAGES CLEARED · %s" % [game.cleared.size(), Data.STAGES.size(), Data.DIFFICULTIES[game.difficulty]["label"]], 11, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "THE ROAD NORTH", 28, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_CENTER)
	var area = Control.new()
	area.custom_minimum_size = Vector2(880, 320)
	area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(area)
	var map = MapView.new()
	map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map.cleared = game.cleared
	area.add_child(map)
	for i in range(Data.STAGES.size()):
		var stage: Dictionary = Data.STAGES[i]
		var id = stage["id"]
		var done = game.cleared.has(id)
		var open = Data.is_unlocked(id, game.cleared)
		var text = stage["name"].replace(" · ", "\n")
		if done:
			text = "✓ CLEARED"
		elif not open:
			text = "LOCKED"
		var button = _button(area, text, "choose_stage", i, 116, 10)
		button.disabled = done or not open
		var point: Vector2 = Data.NODE_POS[id]
		button.anchor_left = point.x / 1000.0
		button.anchor_right = point.x / 1000.0
		button.anchor_top = point.y / 500.0
		button.anchor_bottom = point.y / 500.0
		button.offset_left = -58
		button.offset_right = 58
		button.offset_top = -24
		button.offset_bottom = 24
		button.tooltip_text = stage["sub"]
	_label(box, "Choose an open node · Cleared roads remain open", 10, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER)

func _build_options() -> void:
	_background("res://assets/backgrounds/fort.jpg", 0.68)
	var box = _content(70, 8)
	_label(box, "DISPLAY & AUDIO", 11, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "OPTIONS", 32, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_CENTER)
	var rows = [
		["pixel", "Pixel filter", "Retro 384×200 rendering and quantized colors."],
		["sharp", "Sharp pixels", "Nearest-neighbor textures instead of smooth filtering."],
		["scanlines", "Scanlines", "Arcade monitor overlay."],
		["muted", "Sound", "Procedural effects and generative music."],
	]
	for row in rows:
		var key = row[0]
		var value = bool(game.options.get(key, false))
		_label(box, row[1] + " — " + row[2], 12, Color("#a08a68"), HORIZONTAL_ALIGNMENT_LEFT, true)
		_button(box, "%s: %s" % [row[1], "ON" if value else "OFF"], "toggle_option", key, 420, 13)
	_button(box, "Back", "back", null, 180, 12)

func _build_controls() -> void:
	_background("res://assets/backgrounds/arena.jpg", 0.7)
	var box = _content(54, 8)
	_label(box, "KEYBOARD + XBOX CONTROLLER", 11, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "CONTROLS", 30, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_CENTER)
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 7)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(grid)
	var rows = [
		["A / D  ·  Left stick", "Move", "J / X", "Light attack"],
		["W / S  ·  Left stick", "Depth", "K / Y", "Heavy attack"],
		["Space / A", "Jump", "L / B", "Kick + stagger"],
		["Shift / LB", "Parry", "E / RB", "Dash"],
		["I / LT", "Berserker Fury", "U / RT", "Execute"],
		["J + Space", "Fury special", "Esc / Start", "Pause + back"],
		["M", "Mute", "Enter / A", "Confirm"],
	]
	for row in rows:
		for i in range(4):
			var label = _label(grid, row[i], 12, Color("#d7a93c") if i % 2 == 0 else Color("#e9dcc0"))
			label.custom_minimum_size = Vector2(190 if i % 2 == 0 else 150, 0)
	_label(box, "Menus support arrow keys, D-pad, left stick, Enter/A, and Escape/B.", 11, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER)
	_button(box, "Back", "back", null, 180, 12)

func _build_inventory() -> void:
	_background("res://assets/backgrounds/fort.jpg", 0.7)
	var box = _content(28, 6)
	_label(box, "EQUIPMENT", 11, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "INVENTORY", 28, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_CENTER)
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var grid = GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)
	for item in Data.INVENTORY_ITEMS:
		var id = item["id"]
		var equipped = bool(game.equipped.get(id, false))
		var card = VBoxContainer.new()
		card.custom_minimum_size = Vector2(280, 224)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(card)
		var image = TextureRect.new()
		image.texture = load("res://items/%s.png" % id)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = Vector2(0, 74)
		card.add_child(image)
		_label(card, item["name"], 14, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
		var desc = _label(card, item["desc"], 11, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER, true)
		desc.custom_minimum_size = Vector2(0, 38)
		_label(card, item["effect"], 11, Color("#e9dcc0"), HORIZONTAL_ALIGNMENT_CENTER, true)
		var button = _button(card, "Equipped" if equipped else "Equip", "toggle_item", id, 220, 11)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(box, "Back", "back", null, 180, 11)

func _build_pause() -> void:
	_background("res://assets/backgrounds/fort.jpg", 0.76)
	var box = _content(70, 7)
	_label(box, "THE ROAD WAITS", 11, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "PAUSED", 36, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_CENTER)
	_button(box, "Resume", "resume", null, 340)
	_button(box, "Inventory", "inventory", null, 340)
	_button(box, "Options", "options", null, 340)
	_button(box, "Controls", "controls", null, 340)
	_button(box, "Restart stage", "restart_stage", null, 340)
	_button(box, "End run", "end_run", null, 340)

func _build_stage_clear() -> void:
	_background("res://assets/backgrounds/fort.jpg", 0.66)
	var box = _content(60, 12)
	_label(box, "SCORE ATTACK COMPLETE" if game.mode == "score" else "CHAPTER %d SURVIVED" % (game.stage_index + 1), 12, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "STAGE CLEARED", 44, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "SCORE  %07d     LIVES  %d" % [game.score, game.lives], 20, Color("#f2e7c9"), HORIZONTAL_ALIGNMENT_CENTER)
	if game.mode == "score":
		_button(box, "Retry stage", "retry", null, 340)
		_button(box, "Stage select", "stage_select", null, 340)
		_button(box, "Title", "title", null, 340)
	else:
		_button(box, "Open the map", "open_map", null, 340)

func _build_continue() -> void:
	_background("res://assets/backgrounds/arena.jpg", 0.7)
	var box = _content(60, 10)
	_label(box, "CONTINUE?", 14, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, str(ceili(game.continue_count)), 64, Color("#c1121f"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "Press J, Space, or A to continue", 15, Color("#e9dcc0"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "%d continues left · Stage %d" % [game.continues, game.stage_index + 1], 12, Color("#a08a68"), HORIZONTAL_ALIGNMENT_CENTER)
	_button(box, "Continue", "continue", null, 340)
	_button(box, "End run", "end_run", null, 340)

func _build_end() -> void:
	var won = screen == "win"
	_background("res://assets/backgrounds/%s.jpg" % ("snow" if won else "arena"), 0.64)
	var box = _content(60, 12)
	_label(box, "THE EAGLE RESTORED" if won else "THE ROAD WINS", 12, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	_label(box, "ROMA VICTRIX" if won else "YOU HAVE FALLEN", 44, Color("#d7a93c") if won else Color("#c1121f"), HORIZONTAL_ALIGNMENT_CENTER)
	var text = "Vulturix falls before the gate, and the crows divide what he was wearing. The eagles are retaken. Rome will never know your name — the north will not forget it." if won else "You fall, and the road north keeps what it kills. Somewhere behind you, a magistrate sleeps a little safer. The crows are patient."
	var label = _label(box, text, 16, Color("#e9dcc0"), HORIZONTAL_ALIGNMENT_CENTER, true)
	label.custom_minimum_size = Vector2(700, 80)
	_label(box, "FINAL SCORE  %07d     HI-SCORE  %07d" % [game.score, game.hi_score], 18, Color("#d7a93c"), HORIZONTAL_ALIGNMENT_CENTER)
	if game.mode == "score":
		_button(box, "Retry stage", "retry", null, 340)
	_button(box, "Fight again" if won else "Try again", "title", null, 340)
	if game.mode == "score":
		_button(box, "Stage select", "stage_select", null, 340)
