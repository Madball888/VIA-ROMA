class_name FighterPortrait
extends Control

var kind = "gladiator"

func _ready() -> void:
	custom_minimum_size = Vector2(180, 150)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var center = Vector2(size.x * 0.5, size.y * 0.58)
	var skin = Color("#b8845e") if kind == "gladiator" else Color("#c89a72")
	var cloth = Color("#463826") if kind == "gladiator" else Color("#3a4a32")
	var armor = Color("#6a6a72") if kind == "gladiator" else Color("#7a7a62")
	draw_circle(center + Vector2(0, 30), 68.0, Color(0.08, 0.05, 0.04, 0.65))
	draw_colored_polygon(PackedVector2Array([center + Vector2(-62, 72), center + Vector2(-45, 10), center + Vector2(45, 10), center + Vector2(62, 72)]), cloth)
	draw_colored_polygon(PackedVector2Array([center + Vector2(-42, 22), center + Vector2(42, 22), center + Vector2(34, 70), center + Vector2(-34, 70)]), armor)
	draw_circle(center + Vector2(0, -22), 34.0, skin)
	draw_arc(center + Vector2(0, -28), 34.0, PI, TAU, 28, Color("#1a1008"), 12.0, true)
	if kind == "gladiator":
		draw_line(center + Vector2(-34, -34), center + Vector2(34, -34), Color("#8a5a24"), 9.0, true)
		draw_line(center + Vector2(52, 64), center + Vector2(72, -62), Color("#3a2818"), 7.0, true)
		draw_colored_polygon(PackedVector2Array([center + Vector2(58, -62), center + Vector2(86, -62), center + Vector2(82, -38), center + Vector2(62, -38)]), Color("#b8bcc8"))
	else:
		draw_arc(center + Vector2(0, -22), 34.0, 0.0, TAU, 32, Color("#3a2414"), 8.0, true)
	draw_line(center + Vector2(-12, -18), center + Vector2(-5, -18), Color("#1a1008"), 2.0, true)
	draw_line(center + Vector2(5, -18), center + Vector2(12, -18), Color("#1a1008"), 2.0, true)
