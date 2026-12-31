class_name PaintedPuppet
extends Node2D

const Data = preload("res://scripts/data.gd")

var fighter: Node
var rig: Dictionary = {}
var parts: Dictionary = {}
var near: Dictionary = {}
var far: Dictionary = {}
var action_joints: Dictionary = {}
var origin = Vector2(365, 800)
var source_height = 1418.0
var cycle = 0.0
var time = 0.0

func _ready() -> void:
	var path = "res://art/puppets/%s/rig.json" % fighter.kind
	rig = JSON.parse_string(FileAccess.get_file_as_string(path))
	origin = _vec(rig["origin"])
	source_height = float(rig["source_height"])
	near = _leg_data(rig["near"])
	far = _leg_data(rig["far"])
	for key in rig["action_joints"]:
		action_joints[key] = _vec(rig["action_joints"][key])
	_add_part("far_shin", 0)
	_add_part("far_thigh", 1)
	_add_part("near_shin", 2)
	_add_part("near_thigh", 3)
	_add_part("body", 4)
	_add_part("sword_far", 3)
	_add_part("torso", 4)
	_add_part("head", 5)
	_add_part("arm_upper", 6)
	_add_part("arm_lower", 7)
	_add_part("sword_near", 8)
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
	var speed_ratio = clampf(absf(fighter.velocity.x) / maxf(fighter.move_speed, 1.0), 0.0, 1.0)
	var blend = speed_ratio
	var bob = 0.0
	var roll = 0.0
	rotation = 0.0
	if state == "idle":
		blend = 0.0
		bob = sin(time * 2.0) * 2.0
	elif state == "walk":
		cycle += delta * 3.2 * clampf(absf(fighter.velocity.x) / 130.0, 0.35, 1.8)
		blend = maxf(blend, 0.75)
	else:
		blend = 0.15
	if state == "jump":
		blend = 0.65
	elif state == "dash":
		blend = 1.0
		roll -= 0.28
	elif state == "parry":
		roll += 0.08
	elif state == "light":
		roll -= 0.22 * sin(clampf(fighter.state_time / 0.34, 0.0, 1.0) * PI)
	elif state == "heavy":
		roll -= 0.32 * sin(clampf(fighter.state_time / 0.62, 0.0, 1.0) * PI)
		bob += 8.0 * sin(clampf(fighter.state_time / 0.62, 0.0, 1.0) * PI)
	elif state == "kick":
		roll -= 0.18 * sin(clampf(fighter.state_time / 0.38, 0.0, 1.0) * PI)
	elif state == "execute":
		roll -= 0.35 * sin(clampf(fighter.state_time / 0.85, 0.0, 1.0) * PI)
	elif state == "hurt":
		roll += 0.25 * sin(fighter.state_time * 22.0) * maxf(0.0, 1.0 - fighter.state_time / 0.32)
	elif state == "stunned":
		roll += 0.12 * sin(time * 8.0)
	elif state == "special":
		rotation = fighter.state_time * 12.0
	elif state == "dead":
		rotation = -minf(fighter.state_time * 2.2, 1.0) * 1.45
	var a = _pose(near, cycle, blend)
	var b = _pose(far, cycle + PI, blend)
	if state == "jump":
		a = _pose_from_angles(near, 0.55, -0.85)
		b = _pose_from_angles(far, -0.35, -0.65)
	elif state == "kick":
		var progress = clampf(fighter.state_time / 0.38, 0.0, 1.0)
		var kick_angle = 1.15 * sin(progress * PI)
		a = _pose_from_angles(near, lerpf(a["t"], kick_angle, 0.85), lerpf(a["s"], kick_angle - 0.75 * sin(progress * PI), 0.85))
	var hy = -maxf(a["drop"], b["drop"])
	var near_hip = Vector2(lerpf(near["hip"].x - origin.x, -20.0, blend), hy + lerpf(near["hip"].y - origin.y, 0.0, blend))
	var far_hip = Vector2(lerpf(far["hip"].x - origin.x, 20.0, blend), hy + lerpf(far["hip"].y - origin.y, 0.0, blend))
	_set_leg("far", far, b, far_hip)
	_set_leg("near", near, a, near_hip)
	var body_position = Vector2(0, hy + 5.0 + bob)
	var body_rotation = -0.02 * sin(2.0 * cycle) * blend + roll
	parts["body"].position = body_position
	parts["body"].rotation = body_rotation
	_update_action_parts(state, body_position, body_rotation)
	var visual_y = Data.depth_y(fighter.depth) - Data.GROUND
	position = Vector2(0, visual_y)
	var depth_scale = 0.84 + fighter.depth * 0.16
	var factor = Data.sprite_height(fighter.kind) / source_height
	scale = Vector2(fighter.facing * factor * depth_scale, factor * depth_scale)
	var tint = Color(1.45, 1.45, 1.45) if fighter.flash > 0.0 else Color.WHITE
	for part in parts.values():
		part.modulate = tint
	parts["far_shin"].modulate = tint * Color(0.72, 0.72, 0.72, 1.0)
	parts["far_thigh"].modulate = tint * Color(0.72, 0.72, 0.72, 1.0)

func _update_action_parts(state: String, body_position: Vector2, body_rotation: float) -> void:
	var active = state in ["light", "heavy", "parry", "special", "execute"]
	parts["body"].visible = not active
	for part_name in ["torso", "head", "arm_upper", "arm_lower", "sword_near", "sword_far"]:
		parts[part_name].visible = active
	if not active:
		return
	var upper_angle = 0.0
	var lower_angle = 0.0
	var weapon_angle = 0.0
	match state:
		"light":
			var progress = clampf(fighter.state_time / 0.34, 0.0, 1.0)
			upper_angle = -1.25 * sin(progress * PI)
			lower_angle = -0.75 * sin(progress * PI)
			weapon_angle = -0.45 * sin(progress * PI)
		"heavy":
			var progress = clampf(fighter.state_time / 0.62, 0.0, 1.0)
			upper_angle = -1.85 * sin(progress * PI)
			lower_angle = -1.0 * sin(progress * PI)
			weapon_angle = -0.75 * sin(progress * PI)
		"parry":
			upper_angle = -0.75
			lower_angle = -1.1
			weapon_angle = 0.35
		"special":
			upper_angle = sin(fighter.state_time * 12.0) * 1.2
			lower_angle = cos(fighter.state_time * 12.0) * 0.8
			weapon_angle = fighter.state_time * 12.0
		"execute":
			var progress = clampf(fighter.state_time / 0.85, 0.0, 1.0)
			upper_angle = -1.5 * sin(progress * PI)
			lower_angle = -0.9 * sin(progress * PI)
			weapon_angle = -0.65 * sin(progress * PI)
	parts["torso"].position = body_position
	parts["torso"].rotation = body_rotation
	var head_position = body_position + (action_joints["head"] - origin).rotated(body_rotation)
	parts["head"].position = head_position
	parts["head"].rotation = body_rotation * 0.75
	var shoulder_position = body_position + (action_joints["shoulder"] - origin).rotated(body_rotation)
	parts["arm_upper"].position = shoulder_position
	parts["arm_upper"].rotation = body_rotation + upper_angle
	var elbow_position = shoulder_position + (action_joints["elbow"] - action_joints["shoulder"]).rotated(body_rotation + upper_angle)
	parts["arm_lower"].position = elbow_position
	parts["arm_lower"].rotation = body_rotation + upper_angle + lower_angle
	var grip_position = elbow_position + (action_joints["grip"] - action_joints["elbow"]).rotated(body_rotation + upper_angle + lower_angle)
	parts["sword_near"].position = grip_position
	parts["sword_near"].rotation = body_rotation + upper_angle + lower_angle + weapon_angle
	parts["sword_far"].position = body_position + (action_joints["far_grip"] - origin).rotated(body_rotation)
	parts["sword_far"].rotation = body_rotation

func _pose(leg: Dictionary, phase: float, blend: float) -> Dictionary:
	var walk_t = 0.36 * sin(phase)
	var knee_bend = 0.06 + 0.75 * pow(maxf(0.0, cos(phase)), 2.0)
	var walk_s = walk_t - knee_bend
	var rest_t = _ang(leg["hip"], leg["knee"])
	var rest_s = _ang(leg["knee"], leg["ankle"])
	return _pose_from_angles(leg, lerpf(rest_t, walk_t, blend), lerpf(rest_s, walk_s, blend))

func _pose_from_angles(leg: Dictionary, t: float, s: float) -> Dictionary:
	var l1 = leg["hip"].distance_to(leg["knee"])
	var l2 = leg["knee"].distance_to(leg["ankle"])
	return {
		"t": t,
		"s": s,
		"knee": Vector2(sin(t) * l1, cos(t) * l1),
		"drop": cos(t) * l1 + cos(s) * l2 + leg["sole"],
	}

func _set_leg(prefix: String, leg: Dictionary, pose: Dictionary, hip: Vector2) -> void:
	var knee = hip + pose["knee"]
	parts[prefix + "_shin"].position = knee
	parts[prefix + "_shin"].rotation = -(pose["s"] - _ang(leg["knee"], leg["ankle"]))
	parts[prefix + "_thigh"].position = hip
	parts[prefix + "_thigh"].rotation = -(pose["t"] - _ang(leg["hip"], leg["knee"]))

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
