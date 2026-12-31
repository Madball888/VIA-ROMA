class_name Fighter
extends CharacterBody2D

signal strike(attacker, attack_kind)
signal died(fighter)
signal damaged(fighter, source, amount, attack_kind)

const Data = preload("res://scripts/data.gd")
const PuppetVisual = preload("res://scripts/puppet_visual.gd")

var kind = "player"
var is_player = false
var display_name = "FELIX"
var max_hp = 100.0
var hp = 100.0
var damage = 10.0
var damage_multiplier = 1.0
var move_speed = Data.MOVE_SPEED
var attack_range = 70.0
var attack_windup = 0.6
var attack_recover = 0.8
var attack_cooldown = 0.0
var ai_cooldown_scale = 1.0
var attack_permission: Callable
var score_value = 100
var shield = false
var depth = 0.55
var facing = 1
var state = "idle"
var state_time = 0.0
var hurt_duration = 0.32
var stun_duration = 1.0
var attack_done = false
var execution_target: Fighter
var controls_enabled = false
var ai_enabled = false
var target: Fighter
var min_x = 20.0
var max_x = Data.STAGE_LENGTH - 20.0
var walk_phase = 0.0
var flash = 0.0
var invulnerable = 0.0
var parry_window = 0.0
var parry_bonus = 0.0
var dash_cooldown = 0.0
var dash_cooldown_base = 0.6
var fury_meter = 0.0
var fury_active = 0.0
var weapon_kind = ""
var weapon_duration = 0
var texture: Texture2D
var puppet: Node2D
var dead_emitted = false

func _ready() -> void:
	collision_layer = 2
	collision_mask = 15
	floor_snap_length = 8.0
	floor_max_angle = deg_to_rad(50.0)
	var shape = CapsuleShape2D.new()
	shape.radius = 18.0
	shape.height = 110.0
	var collision = CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(0, -55)
	add_child(collision)
	add_to_group("players" if is_player else "enemies")
	if kind == "auxilia" and ResourceLoader.exists("res://art/puppets/auxilia/rig.json"):
		puppet = PuppetVisual.new()
		puppet.fighter = self
		add_child(puppet)
	queue_redraw()

func setup_player(character: String, equipped: Dictionary) -> void:
	is_player = true
	kind = character
	display_name = Data.CHARS[character]["name"]
	max_hp = Data.max_hp(character, equipped)
	hp = max_hp
	damage_multiplier = float(Data.CHARS[character]["dmg"])
	move_speed = Data.MOVE_SPEED * float(Data.CHARS[character]["spd"])
	if equipped.get("greaves", false):
		move_speed *= 1.08
	if equipped.get("helmet", false):
		parry_bonus = 0.05
	if equipped.get("belt", false):
		dash_cooldown_base = 0.45
	if equipped.get("helmet2", false):
		fury_meter = 25.0
	shield = character == "player"
	score_value = 0
	var path = "res://art/%s/idle.png" % character
	if ResourceLoader.exists(path):
		texture = load(path)

func setup_enemy(enemy_kind: String, difficulty: String) -> void:
	is_player = false
	kind = enemy_kind
	var def: Dictionary = Data.ENEMY_DEF[enemy_kind]
	var diff: Dictionary = Data.DIFFICULTIES[difficulty]
	display_name = enemy_kind.to_upper()
	max_hp = float(def["hp"]) * float(diff["enemy_hp"])
	hp = max_hp
	damage = float(def["dmg"]) * float(diff["enemy_dmg"])
	move_speed = float(def["speed"]) * float(diff["enemy_spd"])
	attack_range = float(def["range"])
	attack_windup = float(def["windup"])
	attack_recover = float(def["recover"])
	ai_cooldown_scale = float(diff["atk_cd"])
	shield = bool(def.get("shield", false))
	score_value = int(Data.ENEMY_SCORE[enemy_kind])
	attack_cooldown = 0.25 + float(absi(hash(enemy_kind)) % 40) / 100.0
	hurt_duration = 0.45
	var path = "res://art/%s/idle.png" % enemy_kind
	if ResourceLoader.exists(path):
		texture = load(path)

func _physics_process(delta: float) -> void:
	flash = maxf(0.0, flash - delta)
	invulnerable = maxf(0.0, invulnerable - delta)
	parry_window = maxf(0.0, parry_window - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	fury_active = maxf(0.0, fury_active - delta)
	if state == "dead":
		state_time += delta
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		_physics_motion(delta)
		queue_redraw()
		return
	if _tick_action(delta):
		_physics_motion(delta)
		queue_redraw()
		return
	if is_player and controls_enabled:
		_player_controls(delta)
	elif not is_player and ai_enabled and is_instance_valid(target):
		_enemy_controls(delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, Data.MOVE_ACCEL * delta)
	_physics_motion(delta)
	queue_redraw()

func _physics_motion(delta: float) -> void:
	if not is_on_floor():
		velocity.y += Data.GRAVITY * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0
	move_and_slide()
	position.x = clampf(position.x, min_x, max_x)
	depth = clampf(depth, 0.03, 0.97)
	if state in ["idle", "walk"]:
		state = "walk" if absf(velocity.x) > 12.0 else "idle"

func _tick_action(delta: float) -> bool:
	if state in ["hurt", "stunned"]:
		state_time += delta
		velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
		var duration = hurt_duration if state == "hurt" else stun_duration
		if state_time >= duration:
			_set_state("idle")
		return true
	if state == "dash":
		state_time += delta
		velocity.x = facing * 470.0
		if state_time >= 0.22:
			velocity.x *= 0.25
			_set_state("idle")
		return true
	if state == "parry":
		state_time += delta
		velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
		if state_time >= 0.34:
			_set_state("idle")
		return true
	if state in ["light", "heavy", "kick", "special", "execute"]:
		state_time += delta
		velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
		var duration = _attack_duration(state)
		var hit_at = duration * (0.25 if state == "special" else 0.45)
		if not attack_done and state_time >= hit_at:
			attack_done = true
			strike.emit(self, state)
		if state_time >= duration:
			execution_target = null
			_set_state("idle")
		return true
	if not is_player and state in ["windup", "strike", "recover"]:
		state_time += delta
		velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
		if state == "windup" and state_time >= attack_windup:
			_set_state("strike")
		elif state == "strike":
			if not attack_done and state_time >= 0.08:
				attack_done = true
				strike.emit(self, "enemy")
			if state_time >= 0.18:
				_set_state("recover")
		elif state == "recover" and state_time >= attack_recover:
			attack_cooldown = 1.35 * ai_cooldown_scale
			_set_state("idle")
		return true
	return false

func _player_controls(delta: float) -> void:
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.45
	if Input.is_action_pressed("light") and Input.is_action_pressed("jump") and fury_meter >= 25.0:
		fury_meter -= 25.0
		invulnerable = maxf(invulnerable, 0.45)
		_begin_attack("special")
		return
	if Input.is_action_just_pressed("execute"):
		var candidate = _find_execution_target()
		if is_instance_valid(candidate):
			execution_target = candidate
			invulnerable = 0.9
			_begin_attack("execute")
			return
	if Input.is_action_just_pressed("fury") and fury_meter >= 100.0:
		fury_meter = 0.0
		fury_active = 6.0
		return
	if Input.is_action_just_pressed("dash") and dash_cooldown <= 0.0:
		dash_cooldown = dash_cooldown_base
		invulnerable = 0.3
		_set_state("dash")
		return
	if Input.is_action_just_pressed("parry"):
		parry_window = 0.2 + parry_bonus
		_set_state("parry")
		return
	if Input.is_action_just_pressed("kick"):
		_begin_attack("kick")
		return
	if Input.is_action_just_pressed("heavy"):
		_begin_attack("heavy")
		return
	if Input.is_action_just_pressed("light"):
		_begin_attack("light")
		return
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = Data.JUMP_FORCE
		_set_state("jump")
	var horizontal = Input.get_axis("move_left", "move_right")
	var vertical = Input.get_axis("depth_up", "depth_down")
	var direction = Vector2(horizontal, vertical)
	if direction.length() > 1.0:
		direction = direction.normalized()
	var speed = move_speed * (1.25 if fury_active > 0.0 else 1.0)
	var acceleration = Data.MOVE_ACCEL * (0.62 if not is_on_floor() else 1.0)
	velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
	if absf(direction.x) < 0.01 and is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
	depth += direction.y * Data.DEPTH_SPEED * delta / (Data.FLOOR_BOTTOM - Data.FLOOR_TOP)
	if absf(direction.x) > 0.1:
		facing = 1 if direction.x > 0.0 else -1
	if absf(velocity.x) > 12.0 or absf(direction.y) > 0.1:
		walk_phase += delta * (9.0 + minf(absf(velocity.x) / move_speed, 1.0) * 7.0)
	if is_on_floor() and state == "jump":
		_set_state("idle")

func _enemy_controls(delta: float) -> void:
	var dx = target.position.x - position.x
	var lane = (target.depth - depth) * (Data.FLOOR_BOTTOM - Data.FLOOR_TOP)
	if absf(dx) > 4.0:
		facing = 1 if dx > 0.0 else -1
	var permitted = true
	if attack_permission.is_valid():
		permitted = bool(attack_permission.call(self))
	if attack_cooldown <= 0.0 and absf(dx) <= attack_range and absf(lane) <= Data.LANE_REACH and permitted:
		velocity.x = 0.0
		_begin_attack("windup")
		return
	if absf(dx) > attack_range * 0.82 or absf(lane) > 18.0:
		var direction = Vector2(dx, lane).normalized()
		var speed = move_speed * (2.1 if kind == "boss" and absf(dx) > 300.0 else 1.0)
		velocity.x = move_toward(velocity.x, direction.x * speed, 900.0 * delta)
		depth += direction.y * speed * 0.72 * delta / (Data.FLOOR_BOTTOM - Data.FLOOR_TOP)
		walk_phase += delta * 9.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)

func _begin_attack(new_state: String) -> void:
	_set_state(new_state)
	attack_done = false

func _set_state(new_state: String) -> void:
	state = new_state
	state_time = 0.0
	if new_state == "idle":
		attack_done = false

func _attack_duration(attack_kind: String) -> float:
	match attack_kind:
		"light": return 0.34
		"heavy": return 0.62
		"kick": return 0.38
		"special": return 0.7
		"execute": return 0.85
		_: return 0.3

func _find_execution_target() -> Fighter:
	var best: Fighter
	var best_distance = INF
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy = node as Fighter
		if enemy == null or enemy.state != "stunned" or enemy.state == "dead":
			continue
		var forward = (enemy.position.x - position.x) * facing
		var lane = absf(Data.depth_y(enemy.depth) - Data.depth_y(depth))
		if forward > -20.0 and forward < 130.0 and lane < Data.LANE_REACH + 14.0 and forward < best_distance:
			best = enemy
			best_distance = forward
	return best

func take_damage(amount: float, source: Fighter, attack_kind: String) -> bool:
	if state == "dead" or invulnerable > 0.0:
		return false
	var dealt = amount
	if shield and attack_kind == "light" and state != "stunned":
		dealt *= 0.3
	hp -= dealt
	flash = 0.18
	damaged.emit(self, source, dealt, attack_kind)
	if hp <= 0.0:
		die()
		return true
	if attack_kind == "kick" and kind != "boss" and not is_player:
		stun(1.2)
	else:
		state = "hurt"
		state_time = 0.0
		attack_done = false
		var direction = 1 if source == null or position.x >= source.position.x else -1
		velocity.x = direction * (420.0 if attack_kind in ["heavy", "special"] else 260.0)
	return true

func stun(duration: float) -> void:
	if state == "dead":
		return
	state = "stunned"
	state_time = 0.0
	stun_duration = duration
	velocity.x *= 0.25

func die() -> void:
	if state == "dead":
		return
	hp = 0.0
	state = "dead"
	state_time = 0.0
	velocity = Vector2.ZERO
	collision_layer = 0
	collision_mask = 1
	if not dead_emitted:
		dead_emitted = true
		died.emit(self)

func respawn() -> void:
	hp = max_hp
	state = "idle"
	state_time = 0.0
	velocity = Vector2.ZERO
	position.y = Data.GROUND
	collision_layer = 2
	collision_mask = 15
	invulnerable = 2.5
	dead_emitted = false
	attack_done = false

func add_fury(amount: float) -> void:
	fury_meter = clampf(fury_meter + amount, 0.0, 100.0)

func is_parrying() -> bool:
	return is_player and parry_window > 0.0 and state == "parry"

func _draw() -> void:
	var visual_y = Data.depth_y(depth) - Data.GROUND
	var depth_scale = 0.84 + depth * 0.16
	draw_set_transform(Vector2(0, visual_y + 3), 0.0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, 30.0 * depth_scale, Color(0.02, 0.015, 0.01, 0.42))
	draw_set_transform(Vector2.ZERO)
	if fury_active > 0.0:
		draw_circle(Vector2(0, visual_y - 90), 70.0, Color(1.0, 0.2, 0.05, 0.12))
	if not is_instance_valid(puppet):
		if texture != null and state == "idle":
			var scale_factor = Data.sprite_height(kind) / texture.get_height()
			var bob = sin(walk_phase * 0.35 + Time.get_ticks_msec() / 650.0) * 1.5
			draw_set_transform(Vector2(0, visual_y + bob), 0.0, Vector2(facing * scale_factor * depth_scale, scale_factor * depth_scale))
			var size = texture.get_size()
			var tint = Color(1.45, 1.45, 1.45) if flash > 0.0 else Color.WHITE
			draw_texture_rect(texture, Rect2(-size.x * 0.5, -size.y, size.x, size.y), false, tint)
			draw_set_transform(Vector2.ZERO)
		else:
			_draw_procedural(visual_y, depth_scale)
	if not is_player and state != "dead" and hp < max_hp:
		var width = 54.0 if kind != "boss" else 80.0
		var y = visual_y - Data.sprite_height(kind) * depth_scale - 14.0
		draw_rect(Rect2(-width * 0.5, y, width, 6), Color(0.08, 0.05, 0.04, 0.9))
		draw_rect(Rect2(-width * 0.5 + 1, y + 1, (width - 2) * maxf(hp / max_hp, 0.0), 4), Color("#b4232d"))

func _draw_procedural(visual_y: float, depth_scale: float) -> void:
	var size_scale = Data.sprite_height(kind) / 185.0
	var rotation_angle = minf(state_time * 2.2, 1.0) * 1.42 if state == "dead" else 0.0
	draw_set_transform(Vector2(0, visual_y), rotation_angle, Vector2(facing * depth_scale * size_scale, depth_scale * size_scale))
	var skin = Color("#c89a72")
	var hair = Color("#241a10")
	var cloth = Color("#7a2a22")
	var armor = Color("#98a0b0")
	var boots = Color("#42301a")
	var trim = Color("#d7a93c")
	if Data.ENEMY_DEF.has(kind):
		cloth = Color(Data.ENEMY_DEF[kind]["color"])
		armor = cloth.darkened(0.25)
	if kind == "gladiator":
		cloth = Color("#463826")
		armor = Color("#6a6a72")
		trim = Color("#8a5a24")
	elif kind == "auxilia":
		skin = Color("#d4a884")
		cloth = Color("#3a4a32")
		armor = Color("#7a7a62")
		hair = Color("#3a2414")
	if flash > 0.0:
		skin = skin.lightened(0.55)
		cloth = cloth.lightened(0.55)
		armor = armor.lightened(0.55)
	var phase = sin(walk_phase)
	var stride = phase * 20.0 if state in ["walk", "idle"] and absf(velocity.x) > 12.0 else 0.0
	var airborne = clampf((Data.GROUND - position.y) / 130.0, 0.0, 1.0)
	var left_foot = Vector2(-12 - stride, 0)
	var right_foot = Vector2(12 + stride, 0)
	if airborne > 0.05:
		left_foot = Vector2(-20, -28 * airborne)
		right_foot = Vector2(24, -18 * airborne)
	var kick_progress = clampf(state_time / 0.38, 0.0, 1.0) if state == "kick" else 0.0
	if state == "kick":
		right_foot = Vector2(32 + sin(kick_progress * PI) * 62, -55 * sin(kick_progress * PI))
	var hip = Vector2(0, -70)
	draw_line(hip + Vector2(-9, 0), left_foot + Vector2(0, -18), cloth.darkened(0.25), 14.0, true)
	draw_line(left_foot + Vector2(0, -18), left_foot, boots, 12.0, true)
	draw_line(hip + Vector2(9, 0), right_foot + Vector2(0, -18), cloth, 14.0, true)
	draw_line(right_foot + Vector2(0, -18), right_foot, boots.lightened(0.08), 12.0, true)
	if kind in ["player", "boss", "germanic", "sarmatian"]:
		draw_colored_polygon(PackedVector2Array([Vector2(-20, -137), Vector2(-38, -55), Vector2(12, -66), Vector2(20, -132)]), cloth.darkened(0.45))
	var torso = PackedVector2Array([Vector2(-25, -137), Vector2(23, -137), Vector2(18, -72), Vector2(-17, -72)])
	draw_colored_polygon(torso, armor)
	draw_line(Vector2(-20, -105), Vector2(20, -105), trim, 4.0, true)
	draw_line(Vector2(-17, -78), Vector2(18, -78), boots, 7.0, true)
	var hand = Vector2(30, -86)
	var back_hand = Vector2(-26, -88)
	if absf(stride) > 0.1:
		hand += Vector2(-phase * 12, phase * 5)
		back_hand += Vector2(phase * 12, -phase * 5)
	if state in ["light", "heavy", "special", "execute"]:
		var duration = _attack_duration(state)
		var progress = clampf(state_time / duration, 0.0, 1.0)
		var swing = sin(progress * PI)
		hand = Vector2(-24 + swing * 96, -146 + swing * 42)
		if state == "heavy":
			hand.y -= 22.0 * (1.0 - progress)
		if state == "special":
			hand = Vector2(cos(state_time * 18.0) * 72.0, -105 + sin(state_time * 18.0) * 35.0)
	elif state == "parry":
		hand = Vector2(54, -120)
		back_hand = Vector2(42, -92)
	elif state in ["windup", "strike", "recover"]:
		var wind = clampf(state_time / maxf(attack_windup, 0.01), 0.0, 1.0)
		hand = Vector2(-30 + wind * 100, -150 + wind * 55)
	elif state in ["hurt", "stunned", "dead"]:
		hand = Vector2(42, -55)
		back_hand = Vector2(-42, -58)
	var shoulder = Vector2(0, -130)
	draw_line(shoulder + Vector2(-12, 0), back_hand, armor.darkened(0.18), 12.0, true)
	draw_circle(back_hand, 7.0, skin.darkened(0.08))
	draw_line(shoulder + Vector2(12, 0), hand, armor, 13.0, true)
	draw_circle(hand, 7.5, skin)
	var head = Vector2(0, -158)
	draw_circle(head, 18.0, skin)
	draw_arc(head + Vector2(0, -3), 18.0, PI, TAU, 20, hair, 8.0, true)
	if kind in ["player", "guard", "centurion", "sarmatian"]:
		draw_arc(head, 20.0, PI, TAU, 20, trim.darkened(0.15), 5.0, true)
		draw_line(head + Vector2(0, -20), head + Vector2(-8, -38), Color("#8a1f24"), 7.0, true)
	elif kind == "boss":
		draw_line(head + Vector2(-12, -14), head + Vector2(-28, -34), Color("#d8c9a8"), 6.0, true)
		draw_line(head + Vector2(12, -14), head + Vector2(28, -34), Color("#d8c9a8"), 6.0, true)
	var weapon_length = 58.0
	if kind in ["spearman", "pict", "sarmatian", "numidian"]:
		weapon_length = 104.0
	elif kind == "boss" or kind == "brute":
		weapon_length = 76.0
	var weapon_tip = hand + Vector2(weapon_length, -weapon_length * 0.55)
	if state == "parry":
		weapon_tip = hand + Vector2(18, -72)
	draw_line(hand, weapon_tip, Color("#17110d"), 7.0, true)
	draw_line(hand, weapon_tip, Color("#c8ccd8"), 3.0, true)
	if kind in ["boss", "brute", "gladiator"]:
		draw_colored_polygon(PackedVector2Array([weapon_tip + Vector2(-12, -8), weapon_tip + Vector2(14, -4), weapon_tip + Vector2(8, 14), weapon_tip + Vector2(-10, 10)]), Color("#b8bcc8"))
	if shield:
		var shield_center = back_hand + Vector2(-4, -4)
		draw_circle(shield_center, 24.0, Color("#5b2525"))
		draw_arc(shield_center, 24.0, 0.0, TAU, 32, trim, 4.0, true)
		draw_circle(shield_center, 6.0, trim)
	if attack_done and state in ["light", "heavy", "kick", "special"]:
		draw_arc(Vector2(12, -100), 76.0, -1.4, 0.65, 28, Color(1.0, 0.92, 0.7, 0.75), 5.0, true)
	draw_set_transform(Vector2.ZERO)
