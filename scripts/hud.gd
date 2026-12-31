class_name GameHUD
extends Control

const Data = preload("res://scripts/data.gd")

var game: Node
var font: Font

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	font = load("res://assets/fonts/Cinzel.ttf")

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if game == null or not is_instance_valid(game.player) or game.current_stage == null:
		return
	var player = game.player
	var stage: Dictionary = game.current_stage.stage_data
	draw_rect(Rect2(0, 0, Data.WIDTH, 66), Color(0.09, 0.063, 0.047, 0.92))
	draw_rect(Rect2(0, 64, Data.WIDTH, 2), Color(0.64, 0.086, 0.13, 0.8))
	draw_circle(Vector2(36, 33), 26.0, Color("#1c110e"))
	draw_arc(Vector2(36, 33), 26.0, 0.0, TAU, 40, Color("#d7a93c"), 2.5, true)
	draw_string(font, Vector2(20, 43), player.display_name.left(1), HORIZONTAL_ALIGNMENT_CENTER, 32, 24, Color("#f2e7c9"))
	draw_string(font, Vector2(70, 18), player.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#f2e7c9"))
	var status = "LIVES %d  ·  CONTINUES %d" % [game.lives, game.continues] if game.mode == "campaign" else "LIVES %d  ·  SCORE ATTACK" % game.lives
	draw_string(font, Vector2(190, 18), status, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#a08a68"))
	_bar(Rect2(70, 29, 200, 10), player.hp / player.max_hp, Color("#c1121f"))
	for i in range(10):
		var fill = clampf(player.fury_meter / 10.0 - i, 0.0, 1.0)
		var color = Color("#e0a92e") if player.fury_active > 0.0 else Color("#8a5a24")
		draw_rect(Rect2(70 + i * 20, 46, 18 * fill, 6), color)
		draw_rect(Rect2(70 + i * 20, 46, 18, 6), Color("#2a1a15"), false, 1.0)
	var fury_text = "FURY %.1fs" % player.fury_active if player.fury_active > 0.0 else "FURY [I] %d%%" % int(player.fury_meter)
	draw_string(font, Vector2(282, 53), fury_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#d7a93c"))
	var dash_text = "DASH READY" if player.dash_cooldown <= 0.0 else "DASH %.1f" % player.dash_cooldown
	draw_string(font, Vector2(70, 62), dash_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#a08a68"))
	if not player.weapon_kind.is_empty():
		draw_string(font, Vector2(160, 62), "%s %d" % [player.weapon_kind.to_upper(), player.weapon_duration], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#d7a93c"))
	draw_string(font, Vector2(380, 17), "S C O R E", HORIZONTAL_ALIGNMENT_CENTER, 200, 9, Color("#a08a68"))
	draw_string(font, Vector2(380, 39), "%07d" % game.score, HORIZONTAL_ALIGNMENT_CENTER, 200, 18, Color("#d7a93c"))
	draw_string(font, Vector2(380, 54), "HI %07d" % game.hi_score, HORIZONTAL_ALIGNMENT_CENTER, 200, 8, Color("#6e5a44"))
	if game.combo >= 3 and game.combo_timer > 0.0:
		draw_string(font, Vector2(590, 38), "× %d COMBO" % game.combo, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#ff9040"))
		draw_string(font, Vector2(590, 53), "CHAIN THE HITS", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#a08a68"))
	draw_string(font, Vector2(600, 22), stage["name"], HORIZONTAL_ALIGNMENT_RIGHT, 346, 13, Color("#d7a93c"))
	var area = clampi(game.current_wave + 1, 1, stage["waves"].size())
	draw_string(font, Vector2(600, 40), "%s  ·  AREA %d/%d" % [stage["sub"].to_upper(), area, stage["waves"].size()], HORIZONTAL_ALIGNMENT_RIGHT, 346, 9, Color("#a08a68"))
	draw_string(font, Vector2(600, 55), "%s  ·  %s" % [Data.CAMPAIGNS[stage["camp"]], Data.DIFFICULTIES[game.difficulty]["label"]], HORIZONTAL_ALIGNMENT_RIGHT, 346, 9, Color("#a08a68"))
	var boss = game.get_boss()
	if is_instance_valid(boss):
		draw_rect(Rect2(250, 458, 460, 30), Color(0.04, 0.03, 0.02, 0.82))
		draw_string(font, Vector2(262, 477), "VULTURIX, THE CARRION KING", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#d7a93c"))
		_bar(Rect2(520, 467, 176, 10), boss.hp / boss.max_hp, Color("#c02020"))
	if game.banner_time > 0.0:
		var alpha = minf(game.banner_time * 2.0, 1.0)
		draw_string(font, Vector2(0, 132), game.banner_text, HORIZONTAL_ALIGNMENT_CENTER, Data.WIDTH, 34, Color(0.84, 0.66, 0.24, alpha))
	if game.screen == "play" and not game.wave_active and game.current_wave + 1 < stage["waves"].size():
		draw_string(font, Vector2(790, 220), "GO  →", HORIZONTAL_ALIGNMENT_CENTER, 140, 28, Color("#ffd040"))
	if game.screen == "play" and game.has_execution_target():
		draw_string(font, Vector2(0, 420), "U  EXECUTE", HORIZONTAL_ALIGNMENT_CENTER, Data.WIDTH, 18, Color("#f2e7c9"))

func _bar(rect: Rect2, fraction: float, color: Color) -> void:
	draw_rect(rect.grow(2), Color("#d7a93c"))
	draw_rect(rect, Color("#2a1a15"))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(fraction, 0.0, 1.0), rect.size.y)), color)
