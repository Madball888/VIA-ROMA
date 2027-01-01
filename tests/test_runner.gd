extends SceneTree

const GameScene = preload("res://scenes/main.tscn")
const Data = preload("res://scripts/data.gd")
const FighterScript = preload("res://scripts/fighter.gd")

var game: ViaRomaGame
var checks = 0
var failures = 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://viaroma_test.save"))
	game = GameScene.instantiate()
	game.save_path = "user://viaroma_test.save"
	root.add_child(game)
	game.audio.set_muted(true)
	await _frames(3)
	_check(game.screen == "title", "title is initial screen")
	_check(Data.STAGES.size() == 9, "nine stages")
	_check(Data.CHARS.size() == 3, "three fighters")
	_check(Data.ENEMY_DEF.size() == 13, "thirteen enemy types")
	_check_input_maps()
	game.handle_action("start_game")
	_check(game.screen == "difficulty", "start opens difficulty")
	game.handle_action("difficulty", "warrior")
	_check(game.screen == "select" and game.lives == 2, "difficulty opens fighter select")
	game.handle_action("fighter", "player")
	_check(game.screen == "intro" and game.intro_slide == 0, "fighter opens prologue")
	game.handle_action("intro_next")
	game.handle_action("intro_next")
	_check(game.screen == "intro" and game.intro_slide == 2, "prologue advances through three slides")
	game.handle_action("intro_next")
	_check(game.screen == "story", "prologue reaches stage story")
	game.handle_action("fight")
	await _frames(5)
	_check(game.screen == "play" and game.player is CharacterBody2D, "stage starts native CharacterBody2D player")
	_check(game.player.is_on_floor(), "player settles on physics floor")
	await _test_movement()
	await _test_puppet()
	await _test_all_puppets()
	await _test_picture_motion()
	await _test_jump_and_dash()
	await _test_player_combat()
	await _test_enemy_attack_and_parry()
	await _test_barrier_and_props()
	await _test_equipment_and_save()
	await _test_pause_and_continue()
	await _test_campaign_route()
	await _test_score_attack()
	_check(Data.is_unlocked("subura", ["arena"]), "arena unlocks Suburra")
	_check(Data.is_unlocked("forest", ["arena"]), "arena unlocks forest branch")
	_check(not Data.is_unlocked("villa", ["arena"]), "villa remains locked before Suburra")
	_check(Data.is_unlocked("boss", ["village"]) and Data.is_unlocked("boss", ["snowfield"]), "both northern routes unlock boss")
	game.audio.set_muted(true)
	for player in game.audio.players:
		player.stop()
	await _frames(10)
	game.queue_free()
	await _frames(2)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://viaroma_test.save"))
	print("VIA ROMA TESTS: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _frames(count: int) -> void:
	for i in range(count):
		await physics_frame

func _release_all() -> void:
	for action in ["move_left", "move_right", "depth_up", "depth_down", "light", "heavy", "kick", "jump", "parry", "dash", "fury", "execute"]:
		Input.action_release(action)

func _reset_stage() -> void:
	_release_all()
	game.mode = "campaign"
	game.quick_start = true
	game.difficulty = "warrior"
	game.character = "player"
	game.stage_index = 0
	game.lives = 2
	game.continues = 3
	game.start_stage()
	await _frames(4)
	_remove_enemies()
	game.player.position = Vector2(140, Data.GROUND)
	game.player.depth = 0.55
	game.player.facing = 1
	game.player.controls_enabled = true

func _remove_enemies() -> void:
	for enemy in game.enemies:
		if is_instance_valid(enemy):
			if enemy.get_parent() == game.current_stage:
				game.current_stage.remove_child(enemy)
			enemy.queue_free()
	game.enemies.clear()
	game.spawn_queue.clear()

func _spawn_enemy(kind: String, x: float, enemy_depth: float = 0.55, ai: bool = false) -> Fighter:
	var enemy = FighterScript.new()
	enemy.setup_enemy(kind, game.difficulty)
	enemy.position = Vector2(x, Data.GROUND)
	enemy.depth = enemy_depth
	enemy.target = game.player
	enemy.ai_enabled = ai
	enemy.attack_permission = Callable(game, "_can_enemy_attack")
	enemy.strike.connect(game._on_strike)
	enemy.died.connect(game._on_fighter_died)
	game.current_stage.add_child(enemy)
	game.enemies.append(enemy)
	return enemy

func _check_input_maps() -> void:
	for action in ["move_left", "move_right", "depth_up", "depth_down", "light", "heavy", "kick", "jump", "parry", "dash", "fury", "execute", "pause", "mute", "ui_accept", "ui_cancel"]:
		_check(InputMap.has_action(action), "input action " + action)
	for action in ["light", "heavy", "kick", "jump", "parry", "dash", "pause", "ui_accept", "ui_cancel"]:
		var found = false
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadButton:
				found = true
		_check(found, "gamepad button mapping " + action)
	for action in ["move_left", "move_right", "depth_up", "depth_down", "fury", "execute"]:
		var found = false
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion:
				found = true
		_check(found, "gamepad axis mapping " + action)

func _test_movement() -> void:
	await _reset_stage()
	var start_x = game.player.position.x
	Input.action_press("move_right")
	await _frames(20)
	Input.action_release("move_right")
	_check(game.player.position.x > start_x + 20.0, "right input moves physics body")
	_check(game.player.velocity.x <= game.player.move_speed + 1.0, "horizontal speed capped")
	var start_depth = game.player.depth
	Input.action_press("move_right")
	Input.action_press("depth_down")
	await _frames(12)
	_release_all()
	_check(game.player.depth > start_depth, "depth input changes lane")
	_check(absf(game.player.velocity.x) <= game.player.move_speed + 1.0, "diagonal input remains normalized")
	_check(game.player.position.x >= 20.0 and game.player.position.x <= Data.STAGE_LENGTH - 20.0, "arena horizontal bounds")

func _test_puppet() -> void:
	await _reset_stage()
	game.character = "auxilia"
	game.start_stage()
	await _frames(4)
	_remove_enemies()
	_check(game.player.puppet is PaintedPuppet, "Valeria uses painted puppet renderer")
	var puppet = game.player.puppet
	_check(puppet.parts.size() == 13, "puppet loads body foot leg and action parts")
	_check(puppet.parts["body"].visible and not puppet.parts["torso"].visible, "idle uses assembled painted body")
	var thigh = puppet.parts["near_thigh"]
	var foot = puppet.parts["near_foot"]
	var old_position = thigh.position
	var old_rotation = thigh.rotation
	var old_foot_rotation = foot.rotation
	Input.action_press("move_right")
	await _frames(20)
	_check(thigh.position.distance_to(old_position) > 0.01 or absf(thigh.rotation - old_rotation) > 0.01, "walk articulates painted leg joints")
	_check(absf(foot.rotation - old_foot_rotation) > 0.01, "walk rolls the painted foot")
	Input.action_release("move_right")
	var arm = puppet.parts["arm_upper"]
	var old_arm_rotation = arm.rotation
	Input.action_press("light")
	await _frames(2)
	Input.action_release("light")
	await _frames(6)
	_check(not puppet.parts["body"].visible and puppet.parts["torso"].visible, "attack switches to articulated upper body")
	_check(absf(arm.rotation - old_arm_rotation) > 0.05, "attack articulates painted arm")
	await _frames(30)
	_check(puppet.parts["body"].visible and not puppet.parts["torso"].visible, "attack recovery restores assembled body")

func _test_all_puppets() -> void:
	await _reset_stage()
	for kind in Data.CHARS:
		var fighter = await _spawn_check_fighter(kind, true)
		if is_instance_valid(fighter):
			fighter.queue_free()
	for kind in Data.ENEMY_DEF:
		var fighter = await _spawn_check_fighter(kind, false)
		if is_instance_valid(fighter):
			fighter.queue_free()
	await _frames(2)

func _spawn_check_fighter(kind: String, playable: bool) -> Fighter:
	var fighter = FighterScript.new()
	if playable:
		fighter.setup_player(kind, {})
	else:
		fighter.setup_enemy(kind, "warrior")
	fighter.position = Vector2(140 + (fighter.get_instance_id() % 300), Data.GROUND)
	fighter.depth = 0.5
	game.current_stage.add_child(fighter)
	await _frames(2)
	_check(fighter.puppet is PaintedPuppet, "painted puppet for " + kind)
	if fighter.puppet is PaintedPuppet:
		var puppet: PaintedPuppet = fighter.puppet
		if kind == "auxilia":
			_check(puppet.parts.has("near_thigh") and puppet.parts.has("far_foot"), "hand-built leg rig for " + kind)
		else:
			_check(not puppet.parts.has("near_thigh") and puppet.parts.has("torso") and puppet.rig.has("drop"), "whole painted picture for " + kind)
	return fighter

func _test_picture_motion() -> void:
	await _reset_stage()
	_check(game.player.puppet is PaintedPuppet, "Felix uses painted puppet renderer")
	var puppet: PaintedPuppet = game.player.puppet
	_check(puppet.picture_mode, "Felix puppet uses painted picture mode")
	_check(puppet.parts["torso"].visible, "whole painted picture renders for Felix")
	var torso = puppet.parts["torso"]
	var old_rotation = torso.rotation
	var old_position = torso.position
	Input.action_press("move_right")
	await _frames(20)
	Input.action_release("move_right")
	_check(absf(torso.rotation - old_rotation) > 0.01 or torso.position.distance_to(old_position) > 0.5, "walk bounces and rocks the painted picture")
	old_rotation = torso.rotation
	Input.action_press("light")
	await _frames(2)
	Input.action_release("light")
	await _frames(8)
	_check(absf(torso.rotation - old_rotation) > 0.03, "attack swings and lunges the painted picture")
	await _frames(30)
	var saw_landing_crouch = false
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	for i in range(45):
		await _frames(1)
		if game.player.puppet.land_time > 0.0:
			saw_landing_crouch = true
	_check(saw_landing_crouch, "landing crouch plays after a jump")
	await _frames(30)

func _test_jump_and_dash() -> void:
	await _reset_stage()
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	await _frames(10)
	_check(game.player.position.y < Data.GROUND - 20.0, "jump leaves floor")
	_check(not game.player.is_on_floor(), "jump reports airborne floor state")
	await _frames(70)
	_check(game.player.is_on_floor() and absf(game.player.position.y - Data.GROUND) < 2.0, "jump lands on floor")
	var start_x = game.player.position.x
	Input.action_press("dash")
	await _frames(2)
	Input.action_release("dash")
	await _frames(12)
	_check(game.player.position.x > start_x + 55.0, "dash displaces player")
	_check(game.player.dash_cooldown > 0.0, "dash starts cooldown")

func _test_player_combat() -> void:
	await _reset_stage()
	var enemy = _spawn_enemy("bandit", 210)
	var old_hp = enemy.hp
	Input.action_press("light")
	await _frames(2)
	Input.action_release("light")
	await _frames(28)
	_check(enemy.hp < old_hp, "light attack damages enemy")
	_check(game.player.fury_meter > 0.0, "hits build fury")
	await _reset_stage()
	enemy = _spawn_enemy("bandit", 210)
	enemy.hp = 1.0
	var old_score = game.score
	Input.action_press("heavy")
	await _frames(2)
	Input.action_release("heavy")
	await _frames(42)
	_check(enemy.state == "dead", "heavy attack kills zero-HP enemy")
	_check(game.score >= old_score + enemy.score_value, "kill awards score")
	await _reset_stage()
	enemy = _spawn_enemy("bandit", 205)
	enemy.max_hp = 100.0
	enemy.hp = 100.0
	Input.action_press("kick")
	await _frames(2)
	Input.action_release("kick")
	await _frames(25)
	_check(enemy.state == "stunned", "kick staggers non-boss enemy")
	old_score = game.score
	Input.action_press("execute")
	await _frames(2)
	Input.action_release("execute")
	await _frames(52)
	_check(enemy.state == "dead", "execution finishes staggered enemy")
	_check(game.score >= old_score + 300, "execution awards bonus")
	await _reset_stage()
	game.player.fury_meter = 100.0
	Input.action_press("fury")
	await _frames(2)
	Input.action_release("fury")
	_check(game.player.fury_active > 5.0 and game.player.fury_meter == 0.0, "fury activates and consumes meter")

func _test_enemy_attack_and_parry() -> void:
	await _reset_stage()
	game.player.controls_enabled = false
	var enemy = _spawn_enemy("guard", 200, 0.55, true)
	enemy.attack_cooldown = 0.0
	var old_hp = game.player.hp
	await _frames(150)
	_check(game.player.hp < old_hp, "enemy AI closes range and attacks")
	await _reset_stage()
	game.player.controls_enabled = false
	enemy = _spawn_enemy("guard", 200)
	game.player.state = "parry"
	game.player.parry_window = 0.2
	var old_score = game.score
	game._enemy_strike(enemy)
	_check(enemy.state == "stunned", "parry stuns attacker")
	_check(game.score == old_score + 50 and game.player.hp == game.player.max_hp, "parry scores without damage")

func _test_barrier_and_props() -> void:
	await _reset_stage()
	game.start_wave(0)
	game.player.position.x = 650.0
	Input.action_press("move_right")
	await _frames(55)
	Input.action_release("move_right")
	_check(game.player.position.x <= 685.0, "wave barrier blocks arena exit")
	game.spawn_queue.clear()
	for enemy in game.enemies:
		if is_instance_valid(enemy) and enemy.state != "dead":
			enemy.die()
	await _frames(4)
	_check(not game.wave_active and game.barrier == null, "cleared wave removes barrier")
	await _reset_stage()
	var prop = game.current_stage.props[0]
	var old_score = game.score
	prop.take_damage(100.0)
	_check(prop.is_broken, "destructible prop breaks")
	_check(game.score == old_score + 25, "prop awards score")

func _test_equipment_and_save() -> void:
	await _reset_stage()
	game.equipped = {"vest": true, "greaves": true, "belt": true, "helmet": true, "helmet2": true, "armor": true}
	game.start_stage()
	await _frames(3)
	_check(game.player.max_hp == 115.0, "vest adds max health")
	_check(game.player.move_speed > Data.MOVE_SPEED, "greaves add speed")
	_check(game.player.dash_cooldown_base == 0.45, "belt reduces dash cooldown")
	_check(game.player.parry_bonus == 0.05, "helmet extends parry")
	_check(game.player.fury_meter == 25.0, "officer helmet starts fury")
	game.player.controls_enabled = false
	var enemy = _spawn_enemy("bandit", 200)
	enemy.damage = 10.0
	var old_hp = game.player.hp
	game._enemy_strike(enemy)
	_check(is_equal_approx(game.player.hp, old_hp - 8.5), "armor reduces damage by fifteen percent")
	game.hi_score = 12345
	game.save_persistent()
	game.equipped.clear()
	game.hi_score = 0
	game.load_persistent()
	_check(game.equipped.get("armor", false) and game.hi_score == 12345, "equipment and hi-score persist")

func _test_pause_and_continue() -> void:
	await _reset_stage()
	var event = InputEventAction.new()
	event.action = "pause"
	event.pressed = true
	game._unhandled_input(event)
	_check(game.screen == "pause" and not game.gameplay_active, "Escape pauses gameplay")
	game.handle_action("options")
	_check(game.screen == "options" and game.return_screen == "pause", "pause opens options")
	game._unhandled_input(event)
	_check(game.screen == "pause", "Escape closes options back to pause")
	game.handle_action("resume")
	_check(game.screen == "play" and game.gameplay_active, "resume restores gameplay")
	game.handle_action("inventory")
	game.handle_action("controls")
	await _frames(2)
	_check(game.ui.screen == "controls", "rapid screen changes keep latest UI")
	var focus = root.gui_get_focus_owner()
	_check(focus != null and game.ui.is_ancestor_of(focus), "latest screen owns keyboard focus")
	game.show_title()
	await _reset_stage()
	game.lives = 0
	game.continues = 1
	game.player.die()
	await _frames(3)
	_check(game.screen == "continue", "campaign death offers continue")
	game.do_continue()
	_check(game.screen == "play" and game.continues == 0 and game.lives == 2, "continue restores lives and consumes credit")
	game.lives = 0
	game.continues = 0
	game.player.die()
	await _frames(3)
	_check(game.screen == "over", "no credits produces game over")

func _test_campaign_route() -> void:
	game.handle_action("start_game")
	game.handle_action("difficulty", "warrior")
	game.handle_action("fighter", "player")
	game.show_story()
	var route = [0, 1, 2, 4, 5, 6, 8]
	for route_index in range(route.size()):
		var index = route[route_index]
		if route_index > 0:
			game.show_map()
			game.choose_stage(index)
			if game.screen == "camp_intro":
				game.show_story()
			_check(game.screen == "story", "map opens route stage %d" % index)
		game.start_stage()
		await _clear_stage()
		if index == 8:
			_check(game.screen == "win", "final boss reaches ROMA VICTRIX")
		else:
			_check(game.screen == "stage_clear", "stage %d clears" % index)
			_check(game.cleared.has(Data.STAGES[index]["id"]), "stage %d records clear" % index)
	_check(game.cleared.size() == route.size(), "campaign route records every clear")

func _clear_stage() -> void:
	var guard = 0
	while game.screen == "play" and guard < 500:
		guard += 1
		if not game.wave_active:
			game.start_wave(game.current_wave + 1)
		if not game.spawn_queue.is_empty() and game._alive_enemy_count() < 4:
			game.spawn_due_enemy()
		for enemy in game.enemies:
			if is_instance_valid(enemy) and enemy.state != "dead":
				enemy.die()
		await _frames(2)
	_check(guard < 500, "stage clear loop terminates")

func _test_score_attack() -> void:
	game.handle_action("score_attack")
	_check(game.mode == "score" and game.continues == 0 and game.screen == "stage_select", "score attack has no continues")
	game.choose_stage(0)
	game.start_stage()
	game.lives = 0
	game.player.die()
	await _frames(3)
	_check(game.screen == "over", "score attack death ends run")
