class_name GamePickup
extends Node2D

const Data = preload("res://scripts/data.gd")

var kind = "knife"
var depth = 0.5
var time = 0.0

func setup(pickup_kind: String, pickup_depth: float) -> void:
	kind = pickup_kind
	depth = pickup_depth

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var y = Data.depth_y(depth) - Data.GROUND
	var bob = sin(time * 4.0) * 3.0
	draw_set_transform(Vector2(0, y + 2), 0.0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, 22.0, Color(0.02, 0.01, 0.01, 0.35))
	draw_set_transform(Vector2(0, y - 12 + bob), -0.25, Vector2.ONE)
	if kind == "health":
		draw_circle(Vector2.ZERO, 13.0, Color("#e7d8b4"))
		draw_rect(Rect2(-3, -9, 6, 18), Color("#a31621"))
		draw_rect(Rect2(-9, -3, 18, 6), Color("#a31621"))
	else:
		draw_line(Vector2(-18, 8), Vector2(15, -10), Color("#17110d"), 8.0, true)
		draw_line(Vector2(-18, 8), Vector2(15, -10), Color("#c8ccd8"), 3.0, true)
		draw_line(Vector2(-18, 8), Vector2(-25, 13), Color("#6a4426"), 7.0, true)
		if kind == "club":
			draw_circle(Vector2(17, -11), 10.0, Color("#6a4426"))
	draw_arc(Vector2.ZERO, 24.0 + sin(time * 5.0) * 3.0, 0.0, TAU, 32, Color(0.84, 0.66, 0.24, 0.45), 2.0, true)
	draw_set_transform(Vector2.ZERO)
