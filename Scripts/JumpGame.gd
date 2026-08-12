extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var platforms_node: Node2D = $Platforms
@onready var score_label: Label = $UI/ScoreLabel

const PLAT_SPACING := 130.0
const PLAT_W_MIN := 80.0
const PLAT_W_MAX := 220.0
const PLAT_H := 16.0
const SAVE_PATH = "user://jump_record.dat"

var start_y: float
var spawn_top_y: float
var dead := false
var was_on_floor := false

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
	_check_landing()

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
	if dead:
		return
	var cam_bottom = camera.global_position.y + get_viewport_rect().size.y * 0.6
	if player.global_position.y > cam_bottom + 50:
		dead = true
		_game_over()

func _game_over():
	var score = max(0, int((start_y - player.global_position.y) / 50))
	var best = _load_record()
	if score > best:
		best = score
		_save_record(best)
	var game_over_scene = load("res://Scenes/Levels/GameOver.tscn")
	var go = game_over_scene.instantiate()
	$UI.add_child(go)
	go.setup(score, best)

func _load_record() -> int:
	if FileAccess.file_exists(SAVE_PATH):
		var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
		return f.get_32()
	return 0

func _save_record(value: int) -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	f.store_32(value)

func _update_score():
	var meters = max(0, int((start_y - player.global_position.y) / 50))
	score_label.text = str(meters) + " m"

func _check_landing():
	var on_floor = player.is_on_floor()
	if on_floor and not was_on_floor:
		var feet = player.global_position + Vector2(0, 33)
		_spawn_dust(feet - Vector2(20, 0))
		_spawn_dust(feet + Vector2(20, 0))
	was_on_floor = on_floor

func _spawn_dust(pos: Vector2):
	var p = CPUParticles2D.new()
	p.global_position = pos
	p.amount = 8
	p.lifetime = 0.35
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 70.0
	p.gravity = Vector2(0, 300)
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 120.0
	p.scale_amount_min = 2.5
	p.scale_amount_max = 5.0
	var gradient = Gradient.new()
	gradient.set_color(0, Color(0.72, 0.74, 0.77, 1.0))
	gradient.set_color(1, Color(0.55, 0.57, 0.60, 0.0))
	p.color_ramp = gradient
	add_child(p)
	p.restart()
	get_tree().create_timer(0.5).timeout.connect(p.queue_free)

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

	var top = ColorRect.new()
	top.size = Vector2(width, PLAT_H - 4)
	top.position = Vector2(-width / 2.0, -PLAT_H / 2.0)
	top.color = Color(0.82, 0.84, 0.87)
	body.add_child(top)

	var shadow = ColorRect.new()
	shadow.size = Vector2(width, 4)
	shadow.position = Vector2(-width / 2.0, PLAT_H / 2.0 - 4)
	shadow.color = Color(0.50, 0.52, 0.56)
	body.add_child(shadow)
