class_name PaintedPuppet
extends Node2D

const Data = preload("res://scripts/data.gd")

var fighter: Node
var rig: Dictionary = {}
var parts: Dictionary = {}
var near: Dictionary = {}
var far: Dictionary = {}
var action_joints: Dictionary = {}
var picture_mode = false
var origin = Vector2(365, 800)
var source_height = 1418.0
var cycle = 0.0
var time = 0.0
var plant_shift = {"near": 0.0, "far": 0.0}
var swing_shift = {"near": 0.0, "far": 0.0}
var previous_phase = {"near": 0.0, "far": 0.0}
var current_factor = 1.0
var current_depth_scale = 1.0
var previous_velocity_x = 0.0
var previous_depth = 0.55
var was_grounded = true
var land_time = 0.0
var strafe_blend = 0.0
var lean = 0.0

func _ready() -> void:
	var path = "res://art/puppets/%s/rig.json" % fighter.kind
	rig = JSON.parse_string(FileAccess.get_file_as_string(path))
	picture_mode = str(rig.get("mode", "full")) == "picture"
	origin = _vec(rig["origin"])
	source_height = float(rig["source_height"])
	if rig.has("near"):
		near = _leg_data(rig["near"])
	if rig.has("far"):
		far = _leg_data(rig["far"])
	for key in rig["action_joints"]:
		action_joints[key] = _vec(rig["action_joints"][key])
	if picture_mode:
		if rig.has("near"):
			_add_part("far_shin", 0)
			_add_part("far_foot", 1)
			_add_part("far_thigh", 2)
			_add_part("near_shin", 3)
			_add_part("near_foot", 4)
			_add_part("near_thigh", 5)
		_add_part("torso", 6)
	else:
		_add_part("far_shin", 0)
		_add_part("far_foot", 1)
		_add_part("far_thigh", 2)
		_add_part("near_shin", 3)
		_add_part("near_foot", 4)
		_add_part("near_thigh", 5)
		_add_part("body", 6)
		_add_part("sword_far", 5)
		_add_part("torso", 6)
		_add_part("head", 7)
		_add_part("arm_upper", 8)
		_add_part("arm_lower", 9)
		_add_part("sword_near", 10)
	previous_velocity_x = fighter.velocity.x
	previous_depth = fighter.depth
	was_grounded = fighter.is_on_floor()
	_update_pose(0.0)

func _process(delta: float) -> void:
	if not is_instance_valid(fighter):
		return
	time += delta
	_update_pose(delta)

func _add_part(part_name: String, order: int) -> void:
	var info: Dictionary = rig["parts"][part_name]
	var sprite = Sprite2D.new()
	sprite.texture = load("res://art/puppets/%s/%s" % [fighter.kind, info["file"]])
	sprite.centered = false
	sprite.offset = _vec(info["crop"]) - _vec(info["pivot"])
	sprite.z_index = order
	add_child(sprite)
	parts[part_name] = sprite

func _update_pose(delta: float) -> void:
	var state: String = fighter.state
	var has_legs = parts.has("near_thigh")
	var speed_ratio = clampf(absf(fighter.velocity.x) / maxf(fighter.move_speed, 1.0), 0.0, 1.0)
	var forward_ratio = clampf(fighter.velocity.x * fighter.facing / maxf(fighter.move_speed, 1.0), -1.0, 1.0)
	var blend = speed_ratio
	var bob = 0.0
	var roll = 0.0
	rotation = 0.0
	var grounded = fighter.is_on_floor()
	if grounded and not was_grounded and land_time <= 0.0 and state != "jump":
		land_time = 0.18
	was_grounded = grounded
	land_time = maxf(0.0, land_time - delta)
	var land_dip = 0.0
	if land_time > 0.0:
		land_dip = sin((1.0 - land_time / 0.18) * PI)
	var depth_velocity = 0.0
	if delta > 0.0:
		depth_velocity = (fighter.depth - previous_depth) / delta * (Data.FLOOR_BOTTOM - Data.FLOOR_TOP)
	previous_depth = fighter.depth
	if state == "idle":
		if absf(depth_velocity) > 12.0:
			cycle += delta * 2.6
			strafe_blend = move_toward(strafe_blend, 0.42, delta * 5.0)
		else:
			strafe_blend = move_toward(strafe_blend, 0.0, delta * 5.0)
		blend = strafe_blend
		bob = sin(time * 2.0) * 2.0
	elif state == "walk":
		cycle += delta * 3.2 * clampf(absf(fighter.velocity.x) / 130.0, 0.35, 1.8)
		strafe_blend = 0.0
		blend = maxf(blend, 0.75)
	else:
		strafe_blend = 0.0
		blend = 0.15
	if state == "walk" and has_legs:
		var local_speed = fighter.velocity.x / maxf(0.001, current_factor * current_depth_scale * fighter.facing)
		_update_plant("near", cycle, local_speed, delta)
		_update_plant("far", cycle + PI, local_speed, delta)
	elif has_legs:
		plant_shift["near"] = move_toward(plant_shift["near"], 0.0, delta * 240.0)
		plant_shift["far"] = move_toward(plant_shift["far"], 0.0, delta * 240.0)
	if state == "jump":
		blend = 0.65
	elif state == "dash":
		blend = 1.0
		roll -= 0.28
	elif state == "parry":
		roll += 0.08
	elif state == "light":
		roll += _attack_roll(fighter.state_time / 0.34, 0.28, 0.52, 0.12, -0.28)
	elif state == "heavy":
		roll += _attack_roll(fighter.state_time / 0.62, 0.38, 0.60, 0.18, -0.38)
		bob += 8.0 * sin(clampf(fighter.state_time / 0.62, 0.0, 1.0) * PI)
	elif state == "kick":
		roll -= 0.18 * sin(clampf(fighter.state_time / 0.38, 0.0, 1.0) * PI)
	elif state == "execute":
		roll += _attack_roll(fighter.state_time / 0.85, 0.32, 0.55, 0.15, -0.35)
	elif state == "windup":
		roll += 0.16 * _smooth(clampf(fighter.state_time / maxf(fighter.attack_windup, 0.01), 0.0, 1.0))
	elif state == "strike":
		roll += lerpf(0.16, -0.24, _smooth(clampf(fighter.state_time / 0.18, 0.0, 1.0)))
	elif state == "recover":
		roll += lerpf(-0.24, 0.0, _smooth(clampf(fighter.state_time / maxf(fighter.attack_recover, 0.01), 0.0, 1.0)))
	elif state == "hurt":
		roll += 0.25 * sin(fighter.state_time * 22.0) * maxf(0.0, 1.0 - fighter.state_time / 0.32)
	elif state == "stunned":
		roll += 0.12 * sin(time * 8.0)
	elif state == "special":
		rotation = fighter.state_time * 12.0
	elif state == "dead":
		rotation = -minf(fighter.state_time * 2.2, 1.0) * 1.45
	if has_legs:
		bob += 16.0 * land_dip
	roll -= 0.05 * clampf(forward_ratio, 0.0, 1.0)
	var acceleration = (fighter.velocity.x - previous_velocity_x) / maxf(delta, 0.0001)
	previous_velocity_x = fighter.velocity.x
	lean = move_toward(lean, clampf(acceleration * fighter.facing / 1800.0, -1.0, 1.0), delta * 7.0)
	roll -= 0.05 * lean
	var hy = 0.0
	var lunge = 0.0
	if state in ["light", "heavy", "kick", "execute"]:
		lunge = 10.0 * sin(clampf(fighter.state_time / fighter._attack_duration(state), 0.0, 1.0) * PI)
	elif state == "strike":
		lunge = 10.0 * sin(clampf(fighter.state_time / 0.18, 0.0, 1.0) * PI)
	if has_legs:
		var a = _pose(near, cycle, blend)
		var b = _pose(far, cycle + PI, blend)
		if state == "jump":
			a = _pose_from_angles(near, 0.55, -0.85)
			b = _pose_from_angles(far, -0.35, -0.65)
			a["foot_roll"] = -0.35
			b["foot_roll"] = 0.25
		elif state == "kick":
			var progress = clampf(fighter.state_time / 0.38, 0.0, 1.0)
			var kick_angle = 1.15 * sin(progress * PI)
			a = _pose_from_angles(near, lerpf(a["t"], kick_angle, 0.85), lerpf(a["s"], kick_angle - 0.75 * sin(progress * PI), 0.85))
			a["foot_roll"] = -0.45 * sin(progress * PI)
		if land_dip > 0.0:
			a["s"] -= 0.38 * land_dip
			b["s"] -= 0.38 * land_dip
			a["t"] -= 0.12 * land_dip
			b["t"] -= 0.12 * land_dip
		hy = -maxf(a["drop"], b["drop"])
		var near_hip = Vector2(lerpf(near["hip"].x - origin.x, -20.0, blend) + plant_shift["near"] * blend + lunge, hy + lerpf(near["hip"].y - origin.y, 0.0, blend))
		var far_hip = Vector2(lerpf(far["hip"].x - origin.x, 20.0, blend) + plant_shift["far"] * blend + lunge * 0.8, hy + lerpf(far["hip"].y - origin.y, 0.0, blend))
		_set_leg("far", far, b, far_hip)
		_set_leg("near", near, a, near_hip)
	else:
		hy = -float(rig["drop"])
	var body_position = Vector2(0, hy + 5.0 + bob)
	var body_rotation = -0.02 * sin(2.0 * cycle) * blend + roll
	if picture_mode:
		var swing = _picture_swing(state)
		if state == "walk":
			bob -= 4.0 * absf(sin(cycle))
			body_rotation += 0.045 * sin(cycle)
		elif state == "jump":
			bob -= 6.0
			body_rotation -= 0.10
		body_position = Vector2(lunge * 0.6 - swing * 12.0, hy + 5.0 + bob)
		body_rotation += 0.06 * land_dip
		parts["torso"].position = body_position
		parts["torso"].rotation = body_rotation + swing
	else:
		parts["body"].position = body_position
		parts["body"].rotation = body_rotation
		_update_action_parts(state, body_position, body_rotation)
	var visual_y = Data.depth_y(fighter.depth) - Data.GROUND
	position = Vector2(0, visual_y)
	current_depth_scale = 0.84 + fighter.depth * 0.16
	current_factor = Data.sprite_height(fighter.kind) / source_height
	scale = Vector2(fighter.facing * current_factor * current_depth_scale, current_factor * current_depth_scale)
	var tint = Color(1.45, 1.45, 1.45) if fighter.flash > 0.0 else Color.WHITE
	for part in parts.values():
		part.modulate = tint
	for part_name in ["far_shin", "far_foot", "far_thigh"]:
		if parts.has(part_name):
			parts[part_name].modulate = tint * Color(0.72, 0.72, 0.72, 1.0)

func _picture_swing(state: String) -> float:
	if not state in ["light", "heavy", "kick", "parry", "execute", "windup", "strike", "recover"]:
		return 0.0
	var factor = 0.22
	match state:
		"heavy": factor = 0.26
		"execute": factor = 0.26
		"parry": factor = 0.18
		"kick": factor = 0.12
		"windup": factor = 0.18
		"strike": factor = 0.24
		"recover": factor = 0.2
	return _attack_angles(state)[0] * factor

func _update_plant(prefix: String, phase: float, speed: float, delta: float) -> void:
	var phase01 = fposmod(phase / TAU, 1.0)
	var previous = previous_phase[prefix]
	if phase01 < 0.62:
		if previous >= 0.62:
			plant_shift[prefix] = 0.0
		else:
			plant_shift[prefix] -= speed * delta
	else:
		if previous < 0.62:
			swing_shift[prefix] = plant_shift[prefix]
		var progress = (phase01 - 0.62) / 0.38
		plant_shift[prefix] = lerpf(swing_shift[prefix], 0.0, _smooth(progress))
	previous_phase[prefix] = phase01

func _pose(leg: Dictionary, phase: float, blend: float) -> Dictionary:
	var gait = _gait(phase)
	var rest_t = _ang(leg["hip"], leg["knee"])
	var rest_s = _ang(leg["knee"], leg["ankle"])
	var pose = _pose_from_angles(leg, lerpf(rest_t, gait["t"], blend), lerpf(rest_s, gait["s"], blend))
	pose["foot_roll"] = gait["foot_roll"] * blend
	return pose

func _gait(phase: float) -> Dictionary:
	var phase01 = fposmod(phase / TAU, 1.0)
	if phase01 < 0.62:
		var progress = phase01 / 0.62
		var t = lerpf(0.38, -0.32, progress)
		return {
			"t": t,
			"s": t - lerpf(0.08, 0.18, progress),
			"foot_roll": lerpf(0.22, -0.32, progress),
		}
	var progress = (phase01 - 0.62) / 0.38
	var eased = _smooth(progress)
	var t = lerpf(-0.32, 0.38, eased)
	return {
		"t": t,
		"s": t - sin(progress * PI) * 0.85,
		"foot_roll": lerpf(-0.32, 0.22, eased) + sin(progress * PI) * 0.18,
	}

func _pose_from_angles(leg: Dictionary, t: float, s: float) -> Dictionary:
	var l1 = leg["hip"].distance_to(leg["knee"])
	var l2 = leg["knee"].distance_to(leg["ankle"])
	return {
		"t": t,
		"s": s,
		"knee": Vector2(sin(t) * l1, cos(t) * l1),
		"drop": cos(t) * l1 + cos(s) * l2 + leg["sole"],
		"foot_roll": 0.0,
	}

func _set_leg(prefix: String, leg: Dictionary, pose: Dictionary, hip: Vector2) -> void:
	var knee = hip + pose["knee"]
	var shin_rotation = -(pose["s"] - _ang(leg["knee"], leg["ankle"]))
	var ankle = knee + (leg["ankle"] - leg["knee"]).rotated(shin_rotation)
	parts[prefix + "_shin"].position = knee
	parts[prefix + "_shin"].rotation = shin_rotation
	parts[prefix + "_foot"].position = ankle
	parts[prefix + "_foot"].rotation = shin_rotation + pose["foot_roll"]
	parts[prefix + "_thigh"].position = hip
	parts[prefix + "_thigh"].rotation = -(pose["t"] - _ang(leg["hip"], leg["knee"]))

func _update_action_parts(state: String, body_position: Vector2, body_rotation: float) -> void:
	var active = state in ["light", "heavy", "parry", "special", "execute"]
	parts["body"].visible = not active
	for part_name in ["torso", "head", "arm_upper", "arm_lower", "sword_near", "sword_far"]:
		parts[part_name].visible = active
	if not active:
		return
	var angles = _attack_angles(state)
	var upper_angle = angles[0]
	var lower_angle = angles[1]
	var weapon_angle = angles[2]
	var torso_position = body_position + Vector2(-upper_angle * 18.0, 0)
	var torso_rotation = body_rotation - upper_angle * 0.08
	parts["torso"].position = torso_position
	parts["torso"].rotation = torso_rotation
	var head_position = torso_position + (action_joints["head"] - origin).rotated(torso_rotation)
	parts["head"].position = head_position
	parts["head"].rotation = body_rotation * 0.55 - upper_angle * 0.12 + sin(time * 2.5) * 0.025
	var shoulder_position = torso_position + (action_joints["shoulder"] - origin).rotated(torso_rotation)
	parts["arm_upper"].position = shoulder_position
	parts["arm_upper"].rotation = torso_rotation + upper_angle
	var elbow_position = shoulder_position + (action_joints["elbow"] - action_joints["shoulder"]).rotated(torso_rotation + upper_angle)
	parts["arm_lower"].position = elbow_position
	parts["arm_lower"].rotation = torso_rotation + upper_angle + lower_angle
	var grip_position = elbow_position + (action_joints["grip"] - action_joints["elbow"]).rotated(torso_rotation + upper_angle + lower_angle)
	parts["sword_near"].position = grip_position
	parts["sword_near"].rotation = torso_rotation + upper_angle + lower_angle + weapon_angle
	parts["sword_far"].position = torso_position + (action_joints["far_grip"] - origin).rotated(torso_rotation)
	parts["sword_far"].rotation = torso_rotation - upper_angle * 0.12

func _attack_angles(state: String) -> Array:
	match state:
		"light":
			return _keyframe(fighter.state_time / 0.34, 0.28, 0.52, 0.55, -1.45, 0.25, -0.65, 0.2, -0.55)
		"heavy":
			return _keyframe(fighter.state_time / 0.62, 0.38, 0.60, 0.95, -1.75, 0.5, -0.85, 0.4, -0.85)
		"parry":
			return [-0.9, -1.3, 0.55]
		"special":
			return [sin(fighter.state_time * 12.0) * 1.2, cos(fighter.state_time * 12.0) * 0.8, fighter.state_time * 12.0]
		"execute":
			return _keyframe(fighter.state_time / 0.85, 0.32, 0.55, 0.8, -1.55, 0.45, -0.8, 0.35, -0.7)
		"windup":
			return [0.7 * _smooth(clampf(fighter.state_time / maxf(fighter.attack_windup, 0.01), 0.0, 1.0)), 0.3, 0.2]
		"strike":
			return [lerpf(0.7, -1.3, _smooth(clampf(fighter.state_time / 0.18, 0.0, 1.0))), -0.6, -0.4]
		"recover":
			return [lerpf(-1.3, 0.0, _smooth(clampf(fighter.state_time / maxf(fighter.attack_recover, 0.01), 0.0, 1.0))), 0.0, 0.0]
	return [0.0, 0.0, 0.0]

func _keyframe(progress: float, windup: float, strike: float, back_upper: float, hit_upper: float, back_lower: float, hit_lower: float, back_weapon: float, hit_weapon: float) -> Array:
	var p = clampf(progress, 0.0, 1.0)
	if p < windup:
		var eased = _smooth(p / windup)
		return [back_upper * eased, back_lower * eased, back_weapon * eased]
	if p < strike:
		var eased = _smooth((p - windup) / (strike - windup))
		return [lerpf(back_upper, hit_upper, eased), lerpf(back_lower, hit_lower, eased), lerpf(back_weapon, hit_weapon, eased)]
	var eased = _smooth((p - strike) / (1.0 - strike))
	return [lerpf(hit_upper, 0.0, eased), lerpf(hit_lower, 0.0, eased), lerpf(hit_weapon, 0.0, eased)]

func _attack_roll(progress: float, windup: float, strike: float, back_roll: float, hit_roll: float) -> float:
	var p = clampf(progress, 0.0, 1.0)
	if p < windup:
		return back_roll * _smooth(p / windup)
	if p < strike:
		return lerpf(back_roll, hit_roll, _smooth((p - windup) / (strike - windup)))
	return lerpf(hit_roll, 0.0, _smooth((p - strike) / (1.0 - strike)))

func _smooth(value: float) -> float:
	var t = clampf(value, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func _leg_data(data: Dictionary) -> Dictionary:
	return {
		"hip": _vec(data["hip"]),
		"knee": _vec(data["knee"]),
		"ankle": _vec(data["ankle"]),
		"sole": float(data["sole"]),
	}

func _vec(data: Array) -> Vector2:
	return Vector2(float(data[0]), float(data[1]))

func _ang(a: Vector2, b: Vector2) -> float:
	return atan2(b.x - a.x, b.y - a.y)
