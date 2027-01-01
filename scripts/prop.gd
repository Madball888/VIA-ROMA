class_name DestructibleProp
extends StaticBody2D

signal broken(prop)

const Data = preload("res://scripts/data.gd")

var kind = "crate"
var depth = 0.5
var hp = 24.0
var max_hp = 24.0
var is_broken = false

func setup(prop_kind: String, prop_depth: float) -> void:
	kind = prop_kind
	depth = prop_depth

func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	var shape = RectangleShape2D.new()
	shape.size = Vector2(42, 58)
	var collision = CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(0, -29)
	add_child(collision)

func take_damage(amount: float) -> bool:
	if is_broken:
		return false
	hp -= amount
	if hp <= 0.0:
		is_broken = true
		collision_layer = 0
		visible = false
		broken.emit(self)
		return true
	queue_redraw()
	return false

func _draw() -> void:
	if is_broken:
		return
	var y = Data.depth_y(depth) - Data.GROUND
	var scale_factor = 0.84 + depth * 0.16
	draw_set_transform(Vector2(0, y), 0.0, Vector2(scale_factor, scale_factor))
	draw_set_transform(Vector2(0, y + 2), 0.0, Vector2(scale_factor, scale_factor * 0.25))
	draw_circle(Vector2.ZERO, 28.0, Color(0.02, 0.01, 0.01, 0.35))
	draw_set_transform(Vector2(0, y), 0.0, Vector2(scale_factor, scale_factor))
	var damage_ratio = 1.0 - hp / max_hp
	if kind == "crate":
		draw_rect(Rect2(-23, -48, 46, 48), Color("#6f451f"))
		draw_rect(Rect2(-23, -48, 46, 48), Color("#b07a3c"), false, 4.0)
		draw_line(Vector2(-20, -45), Vector2(20, -3), Color("#3f2818"), 5.0, true)
		draw_line(Vector2(20, -45), Vector2(-20, -3), Color("#3f2818"), 5.0, true)
	elif kind == "barrel":
		draw_rect(Rect2(-20, -52, 40, 52), Color("#69401f"))
		_fill_ellipse(Vector2(0, -52), Vector2(20, 7), Color("#8f5c2c"))
		draw_line(Vector2(-20, -40), Vector2(20, -40), Color("#34302c"), 5.0)
		draw_line(Vector2(-20, -12), Vector2(20, -12), Color("#34302c"), 5.0)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(-13, -58), Vector2(13, -58), Vector2(11, -45), Vector2(22, -25), Vector2(15, -3), Vector2(-15, -3), Vector2(-22, -25), Vector2(-11, -45)]), Color("#9a5d3c"))
		draw_arc(Vector2(0, -30), 20.0, 0.2, PI - 0.2, 20, Color("#d09a68"), 3.0, true)
	if damage_ratio > 0.25:
		draw_line(Vector2(-8, -42), Vector2(4, -28), Color("#241710"), 2.0, true)
		draw_line(Vector2(4, -28), Vector2(-5, -14), Color("#241710"), 2.0, true)
	draw_set_transform(Vector2.ZERO)

func _fill_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points = PackedVector2Array()
	for i in range(24):
		var angle = TAU * i / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
