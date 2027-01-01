class_name GameStage
extends Node2D

signal prop_broken(prop)

const Data = preload("res://scripts/data.gd")
const Prop = preload("res://scripts/prop.gd")

var stage_data: Dictionary
var props: Array = []
var time = 0.0

func setup(data: Dictionary) -> void:
	stage_data = data

func _ready() -> void:
	_build_background()
	_build_floor()
	_build_props()

func _build_background() -> void:
	var background = ParallaxBackground.new()
	background.layer = -10
	var layer = ParallaxLayer.new()
	layer.motion_scale = Vector2(0.22, 0.0)
	layer.motion_mirroring = Vector2(Data.WIDTH, 0)
	var sprite = Sprite2D.new()
	var path = "res://assets/backgrounds/%s.jpg" % stage_data["deco"]
	if ResourceLoader.exists(path):
		sprite.texture = load(path)
		sprite.centered = false
		sprite.scale = Vector2(4.0 / 3.0, 4.0 / 3.0)
	layer.add_child(sprite)
	background.add_child(layer)
	add_child(background)

func _build_floor() -> void:
	var floor_body = StaticBody2D.new()
	floor_body.name = "Floor"
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
	floor_body.position = Vector2(Data.STAGE_LENGTH * 0.5, Data.GROUND + 20.0)
	var floor_shape = RectangleShape2D.new()
	floor_shape.size = Vector2(Data.STAGE_LENGTH + 400.0, 40.0)
	var floor_collision = CollisionShape2D.new()
	floor_collision.shape = floor_shape
	floor_body.add_child(floor_collision)
	add_child(floor_body)
	for x in [-20.0, Data.STAGE_LENGTH + 20.0]:
		var wall = StaticBody2D.new()
		wall.collision_layer = 4
		wall.collision_mask = 0
		wall.position = Vector2(x, 250)
		var wall_shape = RectangleShape2D.new()
		wall_shape.size = Vector2(40, 500)
		var wall_collision = CollisionShape2D.new()
		wall_collision.shape = wall_shape
		wall.add_child(wall_collision)
		add_child(wall)

func _build_props() -> void:
	for prop_data in stage_data["props"]:
		var prop = Prop.new()
		prop.position = Vector2(prop_data["x"], Data.GROUND)
		prop.setup(prop_data["kind"], prop_data["d"])
		prop.broken.connect(_on_prop_broken)
		add_child(prop)
		props.append(prop)

func _on_prop_broken(prop: DestructibleProp) -> void:
	prop_broken.emit(prop)

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	if stage_data.is_empty():
		return
	draw_rect(Rect2(0, Data.GROUND, Data.STAGE_LENGTH, Data.HEIGHT - Data.GROUND), Color(stage_data["ground"]))
	draw_rect(Rect2(0, Data.GROUND, Data.STAGE_LENGTH, 4), Color(0.12, 0.08, 0.05, 0.45))
	for i in range(1, 5):
		var y = Data.FLOOR_TOP + i * 25.0
		draw_line(Vector2(0, y), Vector2(Data.STAGE_LENGTH, y), Color(1, 1, 1, 0.055), 1.0)
	var deco = stage_data["deco"]
	for i in range(70):
		var x = fmod(i * 173.0 + time * (18.0 if deco == "snow" else 45.0), Data.STAGE_LENGTH)
		var y = fmod(i * 83.0 + time * (32.0 if deco == "snow" else 95.0), Data.GROUND)
		if deco == "snow":
			draw_circle(Vector2(x, y), 1.5 + i % 3, Color(0.9, 0.95, 1.0, 0.55))
		elif deco == "city":
			draw_line(Vector2(x, y), Vector2(x - 8, y + 24), Color(0.55, 0.65, 0.8, 0.2), 1.0)
		elif deco == "forest" and i % 3 == 0:
			draw_circle(Vector2(x, y), 2.0, Color(0.9, 0.75, 0.3, 0.35 + sin(time * 3.0 + i) * 0.2))
