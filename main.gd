extends Node2D

const PLATFORM_SCENE = preload("res://platform.tscn")
const GAME_WIDTH = 540.0

var start_y := 400.0
var score := 0
var is_game_over := false

var highest_y := 400.0
var last_platform_y := 600.0

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var platforms_container: Node2D = $Platforms
@onready var score_label: Label = $UI/ScoreLabel
@onready var death_screen: Panel = $UI/DeathScreen
@onready var final_score_label: Label = $UI/DeathScreen/FinalScoreLabel
@onready var restart_button: Button = $UI/DeathScreen/RestartButton
@onready var menu_button: Button = $UI/DeathScreen/MenuButton

func _ready() -> void:
	# Výchozí pozice kamery
	camera.position = Vector2(GAME_WIDTH / 2.0, 480.0)
	start_y = player.position.y
	score = 0
	is_game_over = false
	highest_y = player.position.y

	# Skrytí death_screen při zahájení hry a propojení tlačítek
	death_screen.visible = false
	restart_button.pressed.connect(_on_restart_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)

	# Startovní plošina přímo pod hráčem
	spawn_platform(Vector2(GAME_WIDTH / 2.0, 600.0))

	# Vygenerování prvních 12 plošin směrem nahoru
	for i in range(12):
		last_platform_y -= randf_range(95.0, 130.0)
		var random_x := randf_range(65.0, GAME_WIDTH - 65.0)
		spawn_platform(Vector2(random_x, last_platform_y))

func _process(_delta: float) -> void:
	if is_game_over:
		return

	# 1. Posun kamery pouze směrem nahoru a přepočet skóre
	if player.position.y < highest_y:
		highest_y = player.position.y
		camera.position.y = highest_y
		score = int((start_y - highest_y) / 10.0)
		score_label.text = str(score)

	# 2. Generování nových plošin nad horním okrajem obrazovky
	while last_platform_y > camera.position.y - 600.0:
		last_platform_y -= randf_range(95.0, 130.0)
		var random_x := randf_range(65.0, GAME_WIDTH - 65.0)
		spawn_platform(Vector2(random_x, last_platform_y))

	# 3. Mazání starých plošin pod spodním okrajem kamery
	for platform in platforms_container.get_children():
		if platform.position.y > camera.position.y + 550.0:
			platform.queue_free()

	# 4. Pád pod obrazovku -> game over
	if player.position.y > camera.position.y + 520.0:
		is_game_over = true
		player.set_physics_process(false)
		score_label.visible = false
		final_score_label.text = "Skóre: " + str(score)
		death_screen.visible = true

func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menu.tscn")

func spawn_platform(pos: Vector2) -> void:
	var platform := PLATFORM_SCENE.instantiate()
	platform.position = pos
	platforms_container.add_child(platform)
