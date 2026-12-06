extends Node2D

const PLATFORM_SCENE = preload("res://platform.tscn")
const GAME_WIDTH = 540.0

var highest_y := 400.0
var last_platform_y := 600.0

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var platforms_container: Node2D = $Platforms

func _ready() -> void:
	# Výchozí pozice kamery
	camera.position = Vector2(GAME_WIDTH / 2.0, 480.0)
	highest_y = player.position.y

	# Startovní plošina přímo pod hráčem
	spawn_platform(Vector2(GAME_WIDTH / 2.0, 600.0))

	# Vygenerování prvních 12 plošin směrem nahoru
	for i in range(12):
		last_platform_y -= randf_range(95.0, 130.0)
		var random_x := randf_range(65.0, GAME_WIDTH - 65.0)
		spawn_platform(Vector2(random_x, last_platform_y))

func _process(_delta: float) -> void:
	# 1. Posun kamery pouze směrem nahoru
	if player.position.y < highest_y:
		highest_y = player.position.y
		camera.position.y = highest_y

	# 2. Generování nových plošin nad horním okrajem obrazovky
	while last_platform_y > camera.position.y - 600.0:
		last_platform_y -= randf_range(95.0, 130.0)
		var random_x := randf_range(65.0, GAME_WIDTH - 65.0)
		spawn_platform(Vector2(random_x, last_platform_y))

	# 3. Mazání starých plošin pod spodním okrajem kamery
	for platform in platforms_container.get_children():
		if platform.position.y > camera.position.y + 550.0:
			platform.queue_free()

	# 4. Pád pod obrazovku -> restart hry
	if player.position.y > camera.position.y + 520.0:
		get_tree().reload_current_scene()

func spawn_platform(pos: Vector2) -> void:
	var platform := PLATFORM_SCENE.instantiate()
	platform.position = pos
	platforms_container.add_child(platform)
