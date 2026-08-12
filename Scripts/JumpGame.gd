extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var platforms_node: Node2D = $Platforms
@onready var score_label: Label = $UI/ScoreLabel

const PLAT_SPACING := 130.0
const PLAT_W_MIN := 80.0
const PLAT_W_MAX := 220.0
const PLAT_H := 16.0

var start_y: float
var spawn_top_y: float

func _ready():
	player.global_position = Vector2(320, 460)
	player.jump_force = 1100.0
	start_y = player.global_position.y
	camera.global_position = Vector2(320, start_y + 150)
	spawn_top_y = start_y
	for i in range(25):
		spawn_top_y -= PLAT_SPACING
		_spawn_platform(spawn_top_y)

func _process(delta):
	_update_camera(delta)
	_wrap_player()
	_spawn_ahead()
	_cleanup_below()
	_check_death()
	_update_score()

func _update_camera(delta: float):
	# камера двигается вверх только когда игрок поднимается выше верхней трети экрана
	var upper_threshold = camera.global_position.y - 150.0
	if player.global_position.y < upper_threshold:
		var target_y = player.global_position.y + 150.0
		camera.global_position.y = lerp(camera.global_position.y, target_y, delta * 5.0)

func _wrap_player():
	var vp_w = get_viewport_rect().size.x
	if player.global_position.x < -30:
		player.global_position.x = vp_w + 30
	elif player.global_position.x > vp_w + 30:
		player.global_position.x = -30

func _spawn_ahead():
	var cam_top = camera.global_position.y - get_viewport_rect().size.y * 0.6
	while spawn_top_y > cam_top - 200:
		spawn_top_y -= PLAT_SPACING
		_spawn_platform(spawn_top_y)

func _cleanup_below():
	var cam_bottom = camera.global_position.y + get_viewport_rect().size.y * 0.6 + 200
	for p in platforms_node.get_children():
		if p.global_position.y > cam_bottom:
			p.queue_free()

func _check_death():
	var cam_bottom = camera.global_position.y + get_viewport_rect().size.y * 0.6
	if player.global_position.y > cam_bottom + 50:
		get_tree().reload_current_scene()

func _update_score():
	var meters = max(0, int((start_y - player.global_position.y) / 50))
	score_label.text = str(meters) + " m"

func _spawn_platform(y: float):
	var vp_w = get_viewport_rect().size.x
	var width = randf_range(PLAT_W_MIN, PLAT_W_MAX)
	var x = randf_range(width / 2.0 + 20.0, vp_w - width / 2.0 - 20.0)

	var body = StaticBody2D.new()
	body.position = Vector2(x, y)
	platforms_node.add_child(body)

	var shape_node = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = Vector2(width, PLAT_H)
	shape_node.shape = rect
	shape_node.one_way_collision = true
	body.add_child(shape_node)

	var visual = ColorRect.new()
	visual.size = Vector2(width, PLAT_H)
	visual.position = Vector2(-width / 2.0, -PLAT_H / 2.0)
	visual.color = Color(0.25, 0.8, 0.3)
	body.add_child(visual)
