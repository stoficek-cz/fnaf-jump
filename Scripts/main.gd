extends Node2D

@export var levels: Array[LevelTheme] = []

const SPRING_SCENE = preload("res://Scenes/spring.tscn")
const PLATFORM_SCENE = preload("res://Scenes/platform.tscn")
const TOKEN_SCENE = preload("res://Scenes/faz_token.tscn")
const ENEMY_SCENE = preload("res://Scenes/enemy.tscn")
const GAME_WIDTH = 540.0
const GAME_HEIGHT = 960.0
const LEVEL_STEP_SCORE := 1500

var current_level: LevelTheme
var level_banner: Label
var start_y := 400.0
var score := 0
var is_game_over := false
var last_was_breakable := false
var active_zones: Array[Dictionary] = []
var last_zone_index: int = -1
var last_zone_theme: LevelTheme
var highest_y := 400.0
var last_platform_y := 600.0

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var platforms_container: Node2D = $Platforms
@onready var score_label: Label = $UI/ScoreLabel
@onready var tokens_label: Label = $UI/TokensLabel
@onready var pause_button: Button = $UI/PauseButton
@onready var pause_menu: Control = $UI/PauseMenu
@onready var pause_continue_button: Button = $UI/PauseMenu/Center/VBox/ContinueButton
@onready var pause_restart_button: Button = $UI/PauseMenu/Center/VBox/ButtonsRow/RestartButton
@onready var pause_main_menu_button: Button = $UI/PauseMenu/Center/VBox/ButtonsRow/MainMenuButton
@onready var death_screen: Panel = $UI/DeathScreen
@onready var final_score_label: Label = $UI/DeathScreen/FinalScoreLabel
@onready var restart_button: Button = $UI/DeathScreen/RestartButton
@onready var menu_button: Button = $UI/DeathScreen/MenuButton

func _ready() -> void:
	camera.position = Vector2(GAME_WIDTH / 2.0, GAME_HEIGHT / 2.0)
	start_y = player.position.y
	score = 0
	is_game_over = false
	highest_y = player.position.y
	tokens_label.text = "Tokens: " + str(GameData.total_tokens)

	death_screen.visible = false
	pause_menu.visible = false
	restart_button.pressed.connect(_on_restart_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)
	pause_button.pressed.connect(_on_pause_button_pressed)
	pause_continue_button.pressed.connect(_on_pause_continue_button_pressed)
	pause_restart_button.pressed.connect(_on_pause_restart_button_pressed)
	pause_main_menu_button.pressed.connect(_on_pause_main_menu_button_pressed)

	_create_level_banner()

	var start_zone := _get_or_create_zone(0)
	if not start_zone.is_empty():
		current_level = start_zone["theme"]
		_show_level_banner(current_level.level_name)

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
	if is_game_over:
		return

	var player_zone_idx := _get_zone_index_at_y(player.position.y)
	if player_zone_idx > last_zone_index:
		last_zone_index = player_zone_idx
		var z := _get_or_create_zone(player_zone_idx)
		if not z.is_empty():
			current_level = z["theme"]
			_show_level_banner(current_level.level_name)

	for i in range(active_zones.size() - 1, -1, -1):
		var z := active_zones[i]
		var zone_node: Control = z["node"]
		if zone_node.position.y > camera.position.y + 1200.0:
			zone_node.queue_free()
			active_zones.remove_at(i)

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

	for child in platforms_container.get_children():
		if child.position.y > camera.position.y + 600.0:
			child.queue_free()

	if player.position.y > camera.position.y + 520.0:
		trigger_game_over()

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")

func _on_pause_button_pressed() -> void:
	if is_game_over:
		return
	get_tree().paused = true
	pause_menu.visible = true
	pause_button.text = "||"

func _on_pause_continue_button_pressed() -> void:
	get_tree().paused = false
	pause_menu.visible = false

func _on_pause_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_pause_main_menu_button_pressed() -> void:
	get_tree().paused = false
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

	var zone := _get_or_create_zone(_get_zone_index_at_y(pos.y))
	var platform_theme: LevelTheme = zone.get("theme", current_level)

	platforms_container.add_child(platform)
	platform.apply_level(platform_theme)

	if pos.y < 550.0 and (platform.type == platform.PlatformType.NORMAL or platform.type == platform.PlatformType.MOVING):
		if randf() < 0.15:
			var spring := SPRING_SCENE.instantiate()
			spring.position = Vector2(randf_range(-30.0, 30.0), -10.0)
			platform.add_child(spring)
		elif score > 30 and randf() < lerp(0.08, 0.20, diff):
			var walker := ENEMY_SCENE.instantiate()
			walker.position = Vector2(randf_range(-25.0, 25.0), -28.0)
			platform.add_child(walker)
			walker.apply_level(platform_theme)

	if pos.y < 450.0 and randf() < 0.25:
		var token := TOKEN_SCENE.instantiate()
		token.position = pos + Vector2(0.0, -45.0)
		platforms_container.add_child(token)

func _get_score_at_y(world_y: float) -> int:
	return int(maxf(0.0, (start_y - world_y) / 10.0))

func _get_zone_index_at_y(world_y: float) -> int:
	return int(_get_score_at_y(world_y) / float(LEVEL_STEP_SCORE))

func _scaled_texture_height(tex: Texture2D) -> float:
	if tex == null or tex.get_width() <= 0:
		return 0.0
	return float(tex.get_height()) * (GAME_WIDTH / float(tex.get_width()))

func _get_or_create_zone(zone_idx: int) -> Dictionary:
	for z in active_zones:
		if z["index"] == zone_idx:
			return z

	if levels.is_empty():
		return {}

	var chosen_theme: LevelTheme = levels[0]
	if levels.size() > 1:
		chosen_theme = levels.pick_random()
		while chosen_theme == last_zone_theme:
			chosen_theme = levels.pick_random()
	last_zone_theme = chosen_theme

	var start_score := zone_idx * LEVEL_STEP_SCORE
	var end_score := (zone_idx + 1) * LEVEL_STEP_SCORE

	var bottom_y := start_y - (float(start_score) * 10.0)
	var top_y := start_y - (float(end_score) * 10.0)
	if zone_idx == 0:
		# The first zone must reach the bottom edge of the starting viewport.
		# The old arbitrary +1000 extension pushed the start art (and its floor
		# details) below the visible screen.
		bottom_y = maxf(bottom_y, camera.position.y + GAME_HEIGHT / 2.0)

	var zone_top := floorf(top_y)
	var zone_bottom := ceilf(bottom_y)
	var zone_height := maxf(0.0, zone_bottom - zone_top)

	var zone_node := Control.new()
	zone_node.position = Vector2(0.0, zone_top)
	zone_node.size = Vector2(GAME_WIDTH, zone_height)
	zone_node.z_index = -100
	zone_node.clip_contents = true
	add_child(zone_node)

	var has_parts: bool = chosen_theme.bg_start_texture != null or chosen_theme.bg_middle_texture != null or chosen_theme.bg_end_texture != null
	if has_parts:
		var end_h: float = floorf(minf(zone_height, _scaled_texture_height(chosen_theme.bg_end_texture)))
		var start_h: float = floorf(minf(maxf(0.0, zone_height - end_h), _scaled_texture_height(chosen_theme.bg_start_texture)))
		var mid_top := end_h
		var mid_bottom := zone_height - start_h
		var mid_h := maxf(0.0, mid_bottom - mid_top)
		var seam_overlap := 2.0

		# Middle is added first so the start/end art can sit cleanly on top of it.
		if mid_h > 0.0:
			if chosen_theme.bg_middle_texture != null:
				var mid_tex: Texture2D = chosen_theme.bg_middle_texture
				var tex_w := float(mid_tex.get_width())
				var tex_h := float(mid_tex.get_height())
				if tex_w > 0.0 and tex_h > 0.0:
					# Fit exactly one texture column across the viewport, then repeat
					# a whole number of tiles vertically. This prevents the old
					# duplicate side-by-side column and keeps motifs from being cut
					# at the seams above the start art.
					var x_scale: float = GAME_WIDTH / tex_w
					var tile_h: float = tex_h * x_scale
					var tile_count: int = maxi(1, roundi(mid_h / tile_h))
					var y_scale: float = mid_h / (tex_h * float(tile_count))
					# Overlap middle slightly into the start segment to hide subpixel seams.
					var mid_draw_h := minf(zone_height - mid_top, mid_h + seam_overlap)
					var mid_draw_tile_count: int = maxi(tile_count, ceili(mid_draw_h / maxf(tile_h, 0.001)))
					var mid_rect := TextureRect.new()
					mid_rect.position = Vector2(0.0, floorf(mid_top))
					mid_rect.size = Vector2(tex_w, tex_h * float(mid_draw_tile_count))
					mid_rect.scale = Vector2(x_scale, y_scale)
					mid_rect.texture = mid_tex
					mid_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					mid_rect.stretch_mode = TextureRect.STRETCH_TILE
					mid_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					zone_node.add_child(mid_rect)
			else:
				var mid_color := ColorRect.new()
				mid_color.position = Vector2(0.0, floorf(mid_top))
				mid_color.size = Vector2(GAME_WIDTH, ceilf(minf(zone_height - mid_top, mid_h + seam_overlap)))
				mid_color.color = chosen_theme.bg_color
				zone_node.add_child(mid_color)

		if start_h > 0.0:
			var start_rect := TextureRect.new()
			# Anchor the bottom of the start art exactly on bottom_y. Its floor
			# details (the bed in FNaF 4, etc.) stay inside the viewport.
			# Overlap 2px into middle to prevent a horizontal seam during camera movement.
			var start_overlap := minf(seam_overlap, mid_h)
			var start_y_pos := floorf(mid_bottom - start_overlap)
			var start_draw_h := ceilf(start_h + (mid_bottom - start_y_pos))
			start_rect.position = Vector2(0.0, start_y_pos)
			start_rect.size = Vector2(GAME_WIDTH, start_draw_h)
			start_rect.texture = chosen_theme.bg_start_texture
			start_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			start_rect.stretch_mode = TextureRect.STRETCH_SCALE
			start_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			zone_node.add_child(start_rect)

		if end_h > 0.0:
			var end_rect := TextureRect.new()
			end_rect.position = Vector2(0.0, 0.0)
			end_rect.size = Vector2(GAME_WIDTH, ceilf(end_h))
			end_rect.texture = chosen_theme.bg_end_texture
			end_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			end_rect.stretch_mode = TextureRect.STRETCH_SCALE
			end_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			zone_node.add_child(end_rect)
	elif chosen_theme.bg_texture != null:
		var full_tex: Texture2D = chosen_theme.bg_texture
		var tex_w := float(full_tex.get_width())
		var tex_h := float(full_tex.get_height())
		if tex_w > 0.0 and tex_h > 0.0:
			var x_scale: float = GAME_WIDTH / tex_w
			var tile_h: float = tex_h * x_scale
			var tile_count: int = maxi(1, roundi(zone_height / tile_h))
			var y_scale: float = zone_height / (tex_h * float(tile_count))
			var full_rect := TextureRect.new()
			full_rect.position = Vector2(0.0, 0.0)
			full_rect.size = Vector2(tex_w, tex_h * float(tile_count))
			full_rect.scale = Vector2(x_scale, y_scale)
			full_rect.texture = full_tex
			full_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			full_rect.stretch_mode = TextureRect.STRETCH_TILE
			full_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			zone_node.add_child(full_rect)
		else:
			var bg_rect := ColorRect.new()
			bg_rect.position = Vector2(0.0, 0.0)
			bg_rect.size = Vector2(GAME_WIDTH, ceilf(zone_height))
			bg_rect.color = chosen_theme.bg_color
			zone_node.add_child(bg_rect)
	else:
		var bg_rect := ColorRect.new()
		bg_rect.position = Vector2(0.0, 0.0)
		bg_rect.size = Vector2(GAME_WIDTH, ceilf(zone_height))
		bg_rect.color = chosen_theme.bg_color
		zone_node.add_child(bg_rect)

	var zone_data := {
		"index": zone_idx,
		"theme": chosen_theme,
		"node": zone_node
	}
	active_zones.append(zone_data)
	return zone_data

func _create_level_banner() -> void:
	level_banner = Label.new()
	level_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_banner.position = Vector2(20, 95)
	level_banner.size = Vector2(500, 50)
	level_banner.add_theme_font_size_override("font_size", 26)
	level_banner.add_theme_color_override("font_outline_color", Color.BLACK)
	level_banner.add_theme_constant_override("outline_size", 6)
	level_banner.modulate.a = 0.0
	$UI.add_child(level_banner)

func _show_level_banner(text_to_show: String) -> void:
	level_banner.text = text_to_show
	level_banner.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(2.2)
	tween.tween_property(level_banner, "modulate:a", 0.0, 0.8)
