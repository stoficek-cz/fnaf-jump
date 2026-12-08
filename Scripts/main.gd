extends Node2D

var bg_rect: ColorRect
var bg_stars: Array[ColorRect] = []
var bg_layer: Node2D

const SPRING_SCENE = preload("res://Scenes/spring.tscn")
const PLATFORM_SCENE = preload("res://Scenes/platform.tscn")
const TOKEN_SCENE = preload("res://Scenes/faz_token.tscn")
const ENEMY_SCENE = preload("res://Scenes/enemy.tscn")
const GAME_WIDTH = 540.0

var start_y := 400.0
var score := 0
var is_game_over := false
var last_was_breakable := false

var highest_y := 400.0
var last_platform_y := 600.0

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var platforms_container: Node2D = $Platforms
@onready var score_label: Label = $UI/ScoreLabel
@onready var tokens_label: Label = $UI/TokensLabel
@onready var death_screen: Panel = $UI/DeathScreen
@onready var final_score_label: Label = $UI/DeathScreen/FinalScoreLabel
@onready var restart_button: Button = $UI/DeathScreen/RestartButton
@onready var menu_button: Button = $UI/DeathScreen/MenuButton

func _ready() -> void:
	camera.position = Vector2(GAME_WIDTH / 2.0, 480.0)
	start_y = player.position.y
	score = 0
	is_game_over = false
	highest_y = player.position.y
	tokens_label.text = "Tokens: " + str(GameData.total_tokens)

	death_screen.visible = false
	restart_button.pressed.connect(_on_restart_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)

# Background layer
	bg_layer = Node2D.new()
	bg_layer.z_index = -100
	add_child(bg_layer)

	bg_rect = ColorRect.new()
	bg_rect.size = Vector2(540, 960)
	bg_rect.color = Color(0.36, 0.72, 0.78, 1.0)
	bg_layer.add_child(bg_rect)
	bg_stars.clear()
	for i in range(35):
		var star := ColorRect.new()
		star.size = Vector2(6, 6)
		star.color = Color(1.0, 1.0, 1.0, 0.9)
		star.position = Vector2(randf_range(0, 540), randf_range(0, 960))
		bg_layer.add_child(star)
		bg_stars.append(star)

	spawn_platform(Vector2(GAME_WIDTH / 2.0, 600.0))

	for i in range(12):
		last_platform_y -= randf_range(95.0, 130.0)
		var random_x := randf_range(65.0, GAME_WIDTH - 65.0)
		spawn_platform(Vector2(random_x, last_platform_y))

func get_difficulty() -> float:
	return clamp(float(score) / 1500.0, 0.0, 1.0)

func update_tokens_ui() -> void:
	tokens_label.text = "Tokens: " + str(GameData.total_tokens)

func trigger_game_over() -> void:
	if is_game_over:
		return
	is_game_over = true
	player.set_physics_process(false)
	score_label.visible = false
	final_score_label.text = "Skóre: " + str(score)
	death_screen.visible = true

func _process(_delta: float) -> void:
	bg_layer.global_position.y = camera.global_position.y - 480.0
	if is_game_over:
		return

	if player.position.y < highest_y:
		highest_y = player.position.y
		camera.position.y = highest_y
		score = int((start_y - highest_y) / 10.0)
		score_label.text = str(score)

	var diff := get_difficulty()
	while last_platform_y > camera.position.y - 600.0:
		var min_gap: float = lerp(95.0, 135.0, diff)
		var max_gap: float = lerp(130.0, 185.0, diff)
		last_platform_y -= randf_range(min_gap, max_gap)
		var random_x := randf_range(65.0, GAME_WIDTH - 65.0)
		spawn_platform(Vector2(random_x, last_platform_y))

		if score > 50 and randf() < lerp(0.06, 0.14, diff):
			var flyer := ENEMY_SCENE.instantiate()
			flyer.position = Vector2(randf_range(60.0, GAME_WIDTH - 60.0), last_platform_y - 50.0)
			platforms_container.add_child(flyer)

	for child in platforms_container.get_children():
		if child.position.y > camera.position.y + 600.0:
			child.queue_free()

	if player.position.y > camera.position.y + 520.0:
		trigger_game_over()

func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")

func spawn_platform(pos: Vector2) -> void:
	var platform := PLATFORM_SCENE.instantiate()
	platform.position = pos
	var diff := get_difficulty()

	if pos.y < 500.0:
		if last_was_breakable:
			platform.type = platform.PlatformType.NORMAL
			last_was_breakable = false
		else:
			var moving_chance: float = lerp(0.15, 0.35, diff)
			var disappearing_chance: float = lerp(0.10, 0.25, diff)
			var roll := randf()
			if roll < moving_chance:
				platform.type = platform.PlatformType.MOVING
				last_was_breakable = false
			elif roll < moving_chance + disappearing_chance:
				platform.type = platform.PlatformType.DISAPPEARING
				last_was_breakable = false
			elif roll < moving_chance + disappearing_chance + 0.12:
				platform.type = platform.PlatformType.BREAKABLE
				last_was_breakable = true
			else:
				platform.type = platform.PlatformType.NORMAL
				last_was_breakable = false

	platforms_container.add_child(platform)

	if pos.y < 550.0 and (platform.type == platform.PlatformType.NORMAL or platform.type == platform.PlatformType.MOVING):
		if randf() < 0.15:
			var spring := SPRING_SCENE.instantiate()
			spring.position = Vector2(randf_range(-30.0, 30.0), -10.0)
			platform.add_child(spring)
		elif score > 30 and randf() < lerp(0.08, 0.20, diff):
			var walker := ENEMY_SCENE.instantiate()
			walker.is_platform_walker = true
			walker.position = Vector2(randf_range(-25.0, 25.0), -28.0)
			platform.add_child(walker)

	if pos.y < 450.0 and randf() < 0.25:
		var token := TOKEN_SCENE.instantiate()
		token.position = pos + Vector2(0.0, -45.0)
		platforms_container.add_child(token)

	# Update background color
	var target_color: Color
	if score < 400:
		target_color = Color(0.36, 0.72, 0.78, 1.0)
	elif score < 1000:
		target_color = Color(0.14, 0.42, 0.36, 1.0)
	else:
		target_color = Color(0.12, 0.08, 0.24, 1.0)
	bg_rect.color = bg_rect.color.lerp(target_color, 0.05)

	# Update star opacity
	var target_alpha: float = 0.85 if score < 700 else 1.0
	for i in range(bg_stars.size()):
		var star := bg_stars[i]
		var blink := sin(Time.get_ticks_msec() * 0.003 + i) * 0.25 + 0.75
		star.color = star.color.lerp(Color(1.0, 1.0, 0.95, target_alpha * blink), 0.15)
