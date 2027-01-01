class_name ViaRomaGame
extends Node2D

const Data = preload("res://scripts/data.gd")
const FighterScript = preload("res://scripts/fighter.gd")
const StageScript = preload("res://scripts/stage.gd")
const PickupScript = preload("res://scripts/pickup.gd")
const AudioScript = preload("res://scripts/audio.gd")
const HUDScript = preload("res://scripts/hud.gd")
const UIScript = preload("res://scripts/ui.gd")

var screen = "title"
var mode = "campaign"
var quick_start = false
var difficulty = "warrior"
var character = "player"
var stage_index = 0
var score = 0
var hi_score = 0
var lives = 2
var continues = 3
var cleared: Array = []
var seen_camps: Array = []
var equipped: Dictionary = {}
var options = {"pixel": false, "sharp": true, "scanlines": false, "muted": false}
var intro_slide = 0
var return_screen = "title"
var continue_count = 9.0
var last_continue_second = 9
var combo = 0
var combo_timer = 0.0
var banner_text = ""
var banner_time = 0.0
var current_wave = -1
var wave_active = false
var gameplay_active = false
var spawn_queue: Array = []
var spawn_timer = 0.0
var spawn_serial = 0
var enemies: Array = []
var pickups: Array = []
var world: Node2D
var current_stage: GameStage
var player: Fighter
var camera: Camera2D
var barrier: StaticBody2D
var audio: GameAudio
var hud: GameHUD
var ui: GameUI
var hud_layer: CanvasLayer
var ui_layer: CanvasLayer
var overlay_layer: CanvasLayer
var overlay: ColorRect
var save_path = "user://viaroma_godot.save"
var rng = RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	_setup_input()
	load_persistent()
	world = Node2D.new()
	world.name = "World"
	add_child(world)
	camera = Camera2D.new()
	camera.position = Vector2(480, 250)
	camera.limit_left = 0
	camera.limit_right = int(Data.STAGE_LENGTH)
	camera.limit_top = 0
	camera.limit_bottom = Data.HEIGHT
	camera.position_smoothing_enabled = false
	world.add_child(camera)
	camera.make_current()
	audio = AudioScript.new()
	add_child(audio)
	audio.set_muted(bool(options["muted"]))
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 10
	add_child(hud_layer)
	hud = HUDScript.new()
	hud.game = self
	hud_layer.add_child(hud)
	hud.visible = false
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 20
	add_child(ui_layer)
	ui = UIScript.new()
	ui.game = self
	ui.action_selected.connect(handle_action)
	ui_layer.add_child(ui)
	overlay_layer = CanvasLayer.new()
	overlay_layer.layer = 100
	add_child(overlay_layer)
	overlay = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material = ShaderMaterial.new()
	material.shader = load("res://scripts/screen_overlay.gdshader")
	overlay.material = material
	overlay_layer.add_child(overlay)
	apply_options()
	show_title()

func _process(delta: float) -> void:
	if screen == "continue":
		continue_count = maxf(0.0, continue_count - delta)
		var second = ceili(continue_count)
		if second != last_continue_second:
			last_continue_second = second
			ui.show_screen("continue")
		if continue_count <= 0.0:
			_game_over()
		return
	if screen != "play" or not gameplay_active or not is_instance_valid(player):
		return
	combo_timer = maxf(0.0, combo_timer - delta)
	if combo_timer <= 0.0:
		combo = 0
	banner_time = maxf(0.0, banner_time - delta)
	camera.offset = camera.offset.move_toward(Vector2.ZERO, 40.0 * delta)
	_update_camera()
	_update_spawning(delta)
	_check_pickups()
	_check_wave_progress()
	if score > hi_score:
		hi_score = score

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mute"):
		handle_action("toggle_mute")
		get_viewport().set_input_as_handled()
		return
	if screen == "continue" and (event.is_action_pressed("light") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept")):
		handle_action("continue")
		get_viewport().set_input_as_handled()
		return
	var back_pressed = event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")
	if not back_pressed:
		return
	match screen:
		"play":
			pause_game()
		"pause":
			resume_game()
		"options", "controls", "inventory":
			_show_return()
		"difficulty", "select", "stage_select", "map":
			show_title()
		"story":
			handle_action("back")
		"intro", "camp_intro":
			show_story()
		_:
			return
	get_viewport().set_input_as_handled()

func handle_action(action: String, value: Variant = null) -> void:
	match action:
		"start_game":
			_prepare_run("campaign", false)
			_set_screen("difficulty")
		"stage_select":
			if screen in ["title", "over", "win"]:
				_prepare_run("campaign" if mode != "score" else "score", true)
			quick_start = true
			_set_screen("stage_select")
		"score_attack":
			_prepare_run("score", true)
			_set_screen("stage_select")
		"difficulty":
			difficulty = String(value)
			lives = int(Data.DIFFICULTIES[difficulty]["lives"])
			_set_screen("select")
		"fighter":
			character = String(value)
			intro_slide = 0
			_set_screen("story" if quick_start else "intro")
		"set_character":
			character = String(value)
			ui.show_screen("stage_select")
		"choose_stage":
			choose_stage(int(value))
		"intro_next":
			_advance_intro()
		"intro_skip":
			show_story()
		"fight":
			start_stage()
		"open_map":
			show_map()
		"options", "controls", "inventory":
			if screen not in ["options", "controls", "inventory"]:
				return_screen = screen
			_set_screen(action)
		"back":
			handle_back()
		"toggle_option":
			var key = String(value)
			options[key] = not bool(options.get(key, false))
			if key == "muted":
				audio.set_muted(bool(options[key]))
			apply_options()
			save_persistent()
			ui.show_screen("options")
		"toggle_item":
			var id = String(value)
			equipped[id] = not bool(equipped.get(id, false))
			save_persistent()
			audio.play_sfx("select")
			ui.show_screen("inventory")
		"toggle_mute":
			options["muted"] = not bool(options["muted"])
			audio.set_muted(bool(options["muted"]))
			save_persistent()
			if screen in ["title", "options"]:
				ui.show_screen(screen)
		"resume":
			resume_game()
		"restart_stage", "retry":
			lives = int(Data.DIFFICULTIES[difficulty]["lives"])
			start_stage()
		"end_run":
			_game_over()
		"continue":
			do_continue()
		"title":
			show_title()

func _prepare_run(run_mode: String, quick: bool) -> void:
	mode = run_mode
	quick_start = quick
	score = 0
	cleared.clear()
	seen_camps.clear()
	continues = 3 if mode == "campaign" else 0
	lives = int(Data.DIFFICULTIES[difficulty]["lives"])
	stage_index = 0
	combo = 0

func _set_screen(id: String) -> void:
	screen = id
	gameplay_active = false
	if is_instance_valid(current_stage):
		current_stage.process_mode = Node.PROCESS_MODE_DISABLED
	hud.visible = false
	ui.show_screen(id)

func show_title() -> void:
	_clear_stage()
	screen = "title"
	gameplay_active = false
	hud.visible = false
	ui.show_screen("title")

func show_story() -> void:
	_set_screen("story")

func show_map() -> void:
	_set_screen("map")

func handle_back() -> void:
	match screen:
		"options", "controls", "inventory":
			_show_return()
		"story":
			if quick_start:
				_set_screen("stage_select")
			elif not cleared.is_empty():
				show_map()
			else:
				show_title()
		"intro", "camp_intro":
			show_story()
		"pause":
			resume_game()
		_:
			show_title()

func _show_return() -> void:
	var destination = return_screen
	if destination in ["options", "controls", "inventory"] or destination.is_empty():
		destination = "title"
	if destination == "pause":
		_set_screen("pause")
		hud.visible = true
	elif destination == "play":
		resume_game()
	else:
		_set_screen(destination)

func choose_stage(index: int) -> void:
	index = clampi(index, 0, Data.STAGES.size() - 1)
	var id = Data.STAGES[index]["id"]
	if screen == "map" and (cleared.has(id) or not Data.is_unlocked(id, cleared)):
		return
	stage_index = index
	var camp = int(Data.STAGES[index]["camp"])
	if mode == "campaign" and not quick_start and not seen_camps.has(camp):
		seen_camps.append(camp)
		intro_slide = 0
		_set_screen("camp_intro")
	else:
		show_story()
		audio.play_sfx("select")

func _advance_intro() -> void:
	var slides: Array = Data.INTRO_SLIDES if screen == "intro" else Data.CAMP_INTROS[Data.STAGES[stage_index]["camp"]]
	if intro_slide + 1 < slides.size():
		intro_slide += 1
		ui.show_screen(screen)
	else:
		show_story()

func start_stage() -> void:
	_clear_stage()
	current_stage = StageScript.new()
	current_stage.setup(Data.STAGES[stage_index])
	current_stage.prop_broken.connect(_on_prop_broken)
	world.add_child(current_stage)
	player = FighterScript.new()
	player.setup_player(character, equipped)
	player.position = Vector2(140, Data.GROUND)
	player.depth = 0.55
	player.strike.connect(_on_strike)
	player.died.connect(_on_fighter_died)
	current_stage.add_child(player)
	player.controls_enabled = true
	enemies.clear()
	pickups.clear()
	spawn_queue.clear()
	spawn_serial = 0
	current_wave = -1
	wave_active = false
	barrier = null
	combo = 0
	combo_timer = 0.0
	camera.position = Vector2(480, 250)
	camera.offset = Vector2.ZERO
	screen = "play"
	gameplay_active = true
	current_stage.process_mode = Node.PROCESS_MODE_INHERIT
	ui.visible = false
	hud.visible = true
	banner_text = Data.STAGES[stage_index]["name"]
	banner_time = 1.6
	audio.start_music()
	apply_options()

func _clear_stage() -> void:
	if is_instance_valid(current_stage):
		if current_stage.get_parent() == world:
			world.remove_child(current_stage)
		current_stage.queue_free()
	current_stage = null
	player = null
	enemies.clear()
	pickups.clear()
	spawn_queue.clear()
	barrier = null
	wave_active = false
	current_wave = -1

func pause_game() -> void:
	if screen != "play":
		return
	screen = "pause"
	_set_gameplay_active(false)
	hud.visible = true
	ui.show_screen("pause")

func resume_game() -> void:
	if not is_instance_valid(player):
		show_title()
		return
	screen = "play"
	ui.visible = false
	hud.visible = true
	_set_gameplay_active(true)

func _set_gameplay_active(value: bool) -> void:
	gameplay_active = value
	if is_instance_valid(current_stage):
		current_stage.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
	if is_instance_valid(player):
		player.controls_enabled = value
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.ai_enabled = value

func _update_camera() -> void:
	camera.position.x = clampf(player.position.x, Data.WIDTH * 0.5, Data.STAGE_LENGTH - Data.WIDTH * 0.5)
	camera.position.y = Data.HEIGHT * 0.5
	player.min_x = camera.position.x - Data.WIDTH * 0.5 + 20.0
	player.max_x = Data.STAGE_LENGTH - 20.0

func _check_wave_progress() -> void:
	var waves: Array = Data.STAGES[stage_index]["waves"]
	if not wave_active:
		var next_wave = current_wave + 1
		if next_wave < waves.size() and player.position.x > Data.barrier_x(next_wave) - 420.0:
			start_wave(next_wave)
		return
	if not spawn_queue.is_empty() or _alive_enemy_count() > 0:
		return
	wave_active = false
	_remove_barrier()
	if current_wave + 1 >= waves.size():
		complete_stage()
	else:
		banner_text = "GO →"
		banner_time = 1.1
		audio.play_sfx("select")

func start_wave(index: int) -> void:
	if wave_active or index < 0 or index >= Data.STAGES[stage_index]["waves"].size():
		return
	current_wave = index
	wave_active = true
	spawn_queue.clear()
	for group in Data.STAGES[stage_index]["waves"][index]:
		for i in range(int(group["count"])):
			spawn_queue.append(group["kind"])
	_create_barrier(Data.barrier_x(index))
	banner_text = "WAVE %d / %d" % [index + 1, Data.STAGES[stage_index]["waves"].size()]
	banner_time = 1.2
	spawn_timer = 0.0
	audio.play_sfx("select")

func _create_barrier(x: float) -> void:
	_remove_barrier()
	barrier = StaticBody2D.new()
	barrier.collision_layer = 4
	barrier.collision_mask = 0
	barrier.position = Vector2(x, 250)
	var shape = RectangleShape2D.new()
	shape.size = Vector2(20, 340)
	var collision = CollisionShape2D.new()
	collision.shape = shape
	barrier.add_child(collision)
	current_stage.add_child(barrier)

func _remove_barrier() -> void:
	if is_instance_valid(barrier):
		if barrier.get_parent() == current_stage:
			current_stage.remove_child(barrier)
		barrier.queue_free()
	barrier = null

func _update_spawning(delta: float) -> void:
	if not wave_active or spawn_queue.is_empty():
		return
	spawn_timer -= delta
	if spawn_timer > 0.0 or _alive_enemy_count() >= 4:
		return
	spawn_due_enemy()
	spawn_timer = 0.18

func spawn_due_enemy() -> Fighter:
	if spawn_queue.is_empty() or not is_instance_valid(current_stage):
		return null
	var enemy_kind = spawn_queue.pop_front()
	var enemy = FighterScript.new()
	enemy.setup_enemy(enemy_kind, difficulty)
	var wall_x = Data.barrier_x(current_wave)
	var base_x = minf(wall_x - 70.0, player.position.x + 320.0)
	var spawn_x = clampf(base_x - (spawn_serial % 4) * 55.0, player.position.x + 170.0, wall_x - 45.0)
	enemy.position = Vector2(spawn_x, Data.GROUND)
	enemy.depth = 0.18 + fmod(spawn_serial * 0.37, 0.64)
	enemy.target = player
	enemy.ai_enabled = gameplay_active
	enemy.attack_permission = Callable(self, "_can_enemy_attack")
	enemy.strike.connect(_on_strike)
	enemy.died.connect(_on_fighter_died)
	current_stage.add_child(enemy)
	enemies.append(enemy)
	spawn_serial += 1
	return enemy

func _can_enemy_attack(enemy: Fighter) -> bool:
	if not gameplay_active:
		return false
	var attackers = 0
	for other in enemies:
		if is_instance_valid(other) and other != enemy and other.state in ["windup", "strike"]:
			attackers += 1
	return attackers < int(Data.DIFFICULTIES[difficulty]["max_attackers"])

func _alive_enemy_count() -> int:
	var count = 0
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.state != "dead":
			count += 1
	return count

func _on_strike(attacker: Fighter, attack_kind: String) -> void:
	if screen != "play" or not gameplay_active:
		return
	if attacker == player:
		_player_strike(attack_kind)
	else:
		_enemy_strike(attacker)

func _player_strike(attack_kind: String) -> void:
	if attack_kind == "execute":
		var target = player.execution_target
		if is_instance_valid(target) and target.state != "dead":
			target.die()
			score += 300
			player.add_fury(25.0)
			banner_text = "EXECUTION!"
			banner_time = 0.9
			camera.offset = Vector2(12, -4)
			audio.play_sfx("execute")
		return
	var reach = 95.0
	var base_damage = 6.0
	match attack_kind:
		"heavy":
			reach = 120.0
			base_damage = 15.0
		"kick":
			reach = 100.0
			base_damage = 9.0
		"special":
			reach = 150.0
			base_damage = 14.0
	var dealt = base_damage * player.damage_multiplier * (2.0 if player.fury_active > 0.0 else 1.0)
	if not player.weapon_kind.is_empty():
		if player.weapon_kind == "club":
			dealt = (20.0 if attack_kind == "heavy" else 13.0) * player.damage_multiplier
		else:
			dealt = (16.0 if attack_kind == "heavy" else 10.0) * player.damage_multiplier
	var hit_any = false
	var hit_enemy = false
	for enemy in enemies.duplicate():
		if not is_instance_valid(enemy) or enemy.state == "dead":
			continue
		var dx = enemy.position.x - player.position.x
		var forward = dx * player.facing
		var lane = absf(Data.depth_y(enemy.depth) - Data.depth_y(player.depth))
		var in_range = absf(dx) < reach and lane < 52.0 if attack_kind == "special" else forward > -10.0 and forward < reach + (26.0 if enemy.kind == "boss" else 0.0) and lane < Data.LANE_REACH
		if in_range and _register_hit(player, enemy, dealt, attack_kind):
			hit_any = true
			hit_enemy = true
	for prop in current_stage.props:
		if not is_instance_valid(prop) or prop.is_broken:
			continue
		var forward = (prop.position.x - player.position.x) * player.facing
		var lane = absf(Data.depth_y(prop.depth) - Data.depth_y(player.depth))
		if forward > -20.0 and forward < reach + 20.0 and lane < Data.LANE_REACH + 12.0:
			prop.take_damage(dealt)
			hit_any = true
	if hit_any:
		combo += 1
		combo_timer = 1.6
		score += 5 * combo
		audio.play_sfx("hit")
		if attack_kind in ["heavy", "special"]:
			camera.offset = Vector2(7, -3)
	if hit_enemy and not player.weapon_kind.is_empty():
		player.weapon_duration -= 1
		if player.weapon_duration <= 0:
			player.weapon_kind = ""
			banner_text = "WEAPON BROKE"
			banner_time = 1.0

func _enemy_strike(attacker: Fighter) -> void:
	if not is_instance_valid(player) or player.state == "dead":
		return
	var dx = absf(player.position.x - attacker.position.x)
	var lane = absf(Data.depth_y(player.depth) - Data.depth_y(attacker.depth))
	if dx > attacker.attack_range + 16.0 or lane > Data.LANE_REACH or player.position.y < Data.GROUND - 30.0:
		return
	if player.is_parrying():
		attacker.stun(1.1)
		player.add_fury(20.0)
		score += 50
		banner_text = "PARRY!"
		banner_time = 0.6
		audio.play_sfx("parry")
		return
	var dealt = attacker.damage * (0.85 if equipped.get("armor", false) else 1.0)
	if player.take_damage(dealt, attacker, "enemy"):
		combo = 0
		combo_timer = 0.0
		camera.offset = Vector2(6, 4)
		audio.play_sfx("hurt" if audio.streams.has("hurt") else "hit")

func _register_hit(attacker: Fighter, target: Fighter, amount: float, attack_kind: String) -> bool:
	var hit = target.take_damage(amount, attacker, attack_kind)
	if hit and attacker == player:
		player.add_fury(8.0)
		if attack_kind == "kick" and target.state == "stunned":
			banner_text = "STAGGERED — PRESS U TO EXECUTE"
			banner_time = 0.8
	return hit

func _on_fighter_died(fighter: Fighter) -> void:
	if fighter == player:
		call_deferred("_handle_player_death")
		return
	score += fighter.score_value
	if score > hi_score:
		hi_score = score

func _handle_player_death() -> void:
	if screen != "play" or not is_instance_valid(player):
		return
	if lives > 0:
		lives -= 1
		player.respawn()
		player.position.x = maxf(camera.position.x - Data.WIDTH * 0.5 + 80.0, player.position.x - 60.0)
		banner_text = "FIGHT ON!"
		banner_time = 1.2
		audio.play_sfx("select")
	elif continues > 0 and mode == "campaign":
		screen = "continue"
		continue_count = 9.0
		last_continue_second = 9
		_set_gameplay_active(false)
		hud.visible = false
		ui.show_screen("continue")
	else:
		_game_over()

func do_continue() -> void:
	if screen != "continue" or continues <= 0:
		return
	continues -= 1
	lives = int(Data.DIFFICULTIES[difficulty]["lives"])
	audio.play_sfx("select")
	start_stage()

func _game_over() -> void:
	audio.play_sfx("over")
	save_persistent()
	_set_screen("over")

func complete_stage() -> void:
	if screen != "play":
		return
	var id = Data.STAGES[stage_index]["id"]
	if not cleared.has(id):
		cleared.append(id)
	if score > hi_score:
		hi_score = score
	save_persistent()
	audio.play_sfx("clear")
	if mode == "score":
		_set_screen("stage_clear")
	elif id == "boss":
		_set_screen("win")
	else:
		_set_screen("stage_clear")

func _on_prop_broken(prop: DestructibleProp) -> void:
	score += 25
	audio.play_sfx("break")
	camera.offset = Vector2(3, 2)
	var roll = rng.randf()
	if roll < 0.22:
		_spawn_pickup("health", prop.position.x, prop.depth)
	elif roll < 0.5 and pickups.size() < 3:
		_spawn_pickup("knife" if rng.randf() < 0.5 else "club", prop.position.x, prop.depth)

func _spawn_pickup(kind: String, x: float, depth: float) -> void:
	var pickup = PickupScript.new()
	pickup.setup(kind, depth)
	pickup.position = Vector2(x, Data.GROUND)
	current_stage.add_child(pickup)
	pickups.append(pickup)

func _check_pickups() -> void:
	for pickup in pickups.duplicate():
		if not is_instance_valid(pickup):
			pickups.erase(pickup)
			continue
		if absf(pickup.position.x - player.position.x) >= 34.0 or absf(Data.depth_y(pickup.depth) - Data.depth_y(player.depth)) >= Data.LANE_REACH:
			continue
		if pickup.kind == "health":
			player.hp = minf(player.max_hp, player.hp + 10.0)
			banner_text = "+10 VITA"
		elif player.weapon_kind.is_empty():
			player.weapon_kind = pickup.kind
			player.weapon_duration = 12 if pickup.kind == "club" else 18
			banner_text = pickup.kind.to_upper() + " PICKED UP"
		else:
			continue
		banner_time = 1.0
		audio.play_sfx("pickup")
		pickups.erase(pickup)
		current_stage.remove_child(pickup)
		pickup.queue_free()

func get_boss() -> Fighter:
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.kind == "boss" and enemy.state != "dead":
			return enemy
	return null

func has_execution_target() -> bool:
	return is_instance_valid(player) and is_instance_valid(player._find_execution_target())

func apply_options() -> void:
	var filter = CanvasItem.TEXTURE_FILTER_NEAREST if bool(options.get("sharp", true)) else CanvasItem.TEXTURE_FILTER_LINEAR
	texture_filter = filter
	if is_instance_valid(world):
		world.texture_filter = filter
	if is_instance_valid(ui):
		ui.texture_filter = filter
	if is_instance_valid(hud):
		hud.texture_filter = filter
	if is_instance_valid(overlay):
		var material = overlay.material as ShaderMaterial
		material.set_shader_parameter("pixelated", bool(options.get("pixel", false)))
		material.set_shader_parameter("scanlines", bool(options.get("scanlines", false)))
		overlay.visible = bool(options.get("pixel", false)) or bool(options.get("scanlines", false))

func load_persistent() -> void:
	equipped.clear()
	cleared.clear()
	options = {"pixel": false, "sharp": true, "scanlines": false, "muted": false}
	hi_score = 0
	if not FileAccess.file_exists(save_path):
		return
	var file = FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	if typeof(parsed.get("equipped")) == TYPE_DICTIONARY:
		equipped = parsed["equipped"]
	if typeof(parsed.get("options")) == TYPE_DICTIONARY:
		for key in options:
			options[key] = bool(parsed["options"].get(key, options[key]))
	hi_score = int(parsed.get("hi_score", 0))
	var saved_cleared = parsed.get("cleared", [])
	if typeof(saved_cleared) == TYPE_ARRAY:
		cleared = saved_cleared

func save_persistent() -> void:
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({"equipped": equipped, "options": options, "hi_score": hi_score, "cleared": cleared}))

func _exit_tree() -> void:
	save_persistent()

func _setup_input() -> void:
	_action_keys("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], JOY_AXIS_LEFT_X, -1.0)
	_action_keys("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], JOY_AXIS_LEFT_X, 1.0)
	_action_keys("depth_up", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP], JOY_AXIS_LEFT_Y, -1.0)
	_action_keys("depth_down", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], JOY_AXIS_LEFT_Y, 1.0)
	_action_keys("light", [KEY_J], [JOY_BUTTON_X])
	_action_keys("heavy", [KEY_K], [JOY_BUTTON_Y])
	_action_keys("kick", [KEY_L], [JOY_BUTTON_B])
	_action_keys("jump", [KEY_SPACE], [JOY_BUTTON_A])
	_action_keys("parry", [KEY_SHIFT], [JOY_BUTTON_LEFT_SHOULDER])
	_action_keys("dash", [KEY_E], [JOY_BUTTON_RIGHT_SHOULDER])
	_action_keys("fury", [KEY_I], [], JOY_AXIS_TRIGGER_LEFT, 1.0)
	_action_keys("execute", [KEY_U], [], JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_action_keys("pause", [KEY_ESCAPE], [JOY_BUTTON_START])
	_action_keys("mute", [KEY_M], [])
	_action_keys("ui_accept", [KEY_ENTER, KEY_SPACE], [JOY_BUTTON_A])
	_action_keys("ui_cancel", [KEY_ESCAPE], [JOY_BUTTON_B])
	_action_keys("ui_left", [KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], JOY_AXIS_LEFT_X, -1.0)
	_action_keys("ui_right", [KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], JOY_AXIS_LEFT_X, 1.0)
	_action_keys("ui_up", [KEY_UP], [JOY_BUTTON_DPAD_UP], JOY_AXIS_LEFT_Y, -1.0)
	_action_keys("ui_down", [KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], JOY_AXIS_LEFT_Y, 1.0)

func _action_keys(action: StringName, keys: Array, buttons: Array, axis: int = -1, axis_value: float = 0.0) -> void:
	if InputMap.has_action(action):
		InputMap.erase_action(action)
	InputMap.add_action(action, 0.25)
	for key in keys:
		var event = InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
	for button in buttons:
		var event = InputEventJoypadButton.new()
		event.button_index = button
		InputMap.action_add_event(action, event)
	if axis >= 0:
		var event = InputEventJoypadMotion.new()
		event.axis = axis
		event.axis_value = axis_value
		InputMap.action_add_event(action, event)
