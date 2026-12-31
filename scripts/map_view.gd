class_name CampaignMapView
extends Control

const Data = preload("res://scripts/data.gd")

var cleared: Array = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var map_scale = Vector2(size.x / 1000.0, size.y / 500.0)
	for from_id in Data.LEVEL_EDGES:
		for to_id in Data.LEVEL_EDGES[from_id]:
			var a = Data.NODE_POS[from_id] * map_scale
			var b = Data.NODE_POS[to_id] * map_scale
			var color = Color("#d7a93c") if cleared.has(from_id) else Color("#4b322b")
			draw_dashed_line(a, b, color, 2.0, 8.0, true)
	for stage in Data.STAGES:
		var id = stage["id"]
		var point = Data.NODE_POS[id] * map_scale
		var done = cleared.has(id)
		var open = Data.is_unlocked(id, cleared)
		var color = Color("#d7a93c") if done or open else Color("#4b322b")
		draw_circle(point, 25.0, Color("#1c110e"))
		draw_arc(point, 25.0, 0.0, TAU, 40, color, 3.0, true)
