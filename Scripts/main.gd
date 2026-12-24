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

@onready var player: CharacterBody2D = get_node_or_null("Player") as CharacterBody2D
@onready var camera: Camera2D = get_node_or_null("Camera2D") as Camera2D
@onready var platforms_container: Node2D = get_node_or_null("Platforms") as Node2D
@onready var score_label: Label = get_node_or_null("UI/ScoreLabel") as Label
@onready var tokens_label: Label = get_node_or_null("UI/TokensLabel") as Label
@onready var pause_button: Button = get_node_or_null("UI/PauseButton") as Button
@onready var pause_menu: Control = get_node_or_null("UI/PauseMenu") as Control
@onready var pause_continue_button: Button = get_node_or_null("UI/PauseMenu/Center/VBox/ContinueButton") as Button
@onready var pause_restart_button: Button = get_node_or_null("UI/PauseMenu/Center/VBox/ButtonsRow/RestartButton") as Button
@onready var pause_main_menu_button: Button = get_node_or_null("UI/PauseMenu/Center/VBox/ButtonsRow/MainMenuButton") as Button
@onready var death_screen: Panel = get_node_or_null("UI/DeathScreen") as Panel
@onready var final_score_label: Label = get_node_or_null("UI/DeathScreen/Center/VBox/FinalScoreLabel") as Label
@onready var restart_button: Button = get_node_or_null("UI/DeathScreen/Center/VBox/ButtonsRow/RestartButton") as Button
@onready var menu_button: Button = get_node_or_null("UI/DeathScreen/Center/VBox/ButtonsRow/MenuButton") as Button

func _ready() -> void:
	if camera == null or player == null or platforms_container == null:
		push_warning("Main: missing required nodes (Player, Camera2D, Platforms); aborting setup.")
		return

	camera.position = Vector2(GAME_WIDTH / 2.0, GAME_HEIGHT / 2.0)
	start_y = player.position.y
	score = 0
	is_game_over = false
	highest_y = player.position.y
	update_tokens_ui()

	if death_screen != null:
		death_screen.visible = false
	if pause_menu != null:
		pause_menu.visible = false
	_connect_pressed(restart_button, _on_restart_button_pressed)
	_connect_pressed(menu_button, _on_menu_button_pressed)
	_connect_pressed(pause_button, _on_pause_button_pressed)
	_connect_pressed(pause_continue_button, _on_pause_continue_button_pressed)
	_connect_pressed(pause_restart_button, _on_pause_restart_button_pressed)
	_connect_pressed(pause_main_menu_button, _on_pause_main_menu_button_pressed)

	_create_level_banner()

	var start_zone := _get_or_create_zone(0)
	if not start_zone.is_empty():
		var zone_theme: LevelTheme = start_zone.get("theme")
		if zone_theme != null:
			current_level = zone_theme
			_show_level_banner(zone_theme.level_name)

	spawn_platform(Vector2(GAME_WIDTH / 2.0, 600.0))

	for i in range(12):
		last_platform_y -= randf_range(95.0, 130.0)
		var random_x := randf_range(65.0, GAME_WIDTH - 65.0)
		spawn_platform(Vector2(random_x, last_platform_y))

func _connect_pressed(button: Button, callable: Callable) -> void:
	if button == null or not is_instance_valid(button):
		return
	if not button.pressed.is_connected(callable):
		button.pressed.connect(callable)

func _set_label_text(label: Label, text: String) -> void:
	if label == null or not is_instance_valid(label):
		return
	label.text = text

func _get_game_data() -> Node:
	return get_node_or_null("/root/GameData")

func get_difficulty() -> float:
	return clampf(float(score) / 1500.0, 0.0, 1.0)

func update_tokens_ui() -> void:
	var game_data: Node = _get_game_data()
	var token_count: int = int(game_data.get("total_tokens")) if game_data != null else 0
	_set_label_text(tokens_label, "Tokens: " + str(token_count))

func trigger_game_over() -> void:
	if is_game_over:
		return
	is_game_over = true
	if player != null and is_instance_valid(player):
		player.set_physics_process(false)
	if score_label != null and is_instance_valid(score_label):
		score_label.visible = false
	_set_label_text(final_score_label, "Final score: " + str(score))
	if death_screen != null and is_instance_valid(death_screen):
		death_screen.visible = true

func _process(_delta: float) -> void:
	if is_game_over or player == null or camera == null or platforms_container == null:
		return
	if not is_instance_valid(player) or not is_instance_valid(camera) or not is_instance_valid(platforms_container):
		return

	var player_zone_idx := _get_zone_index_at_y(player.position.y)
	if player_zone_idx > last_zone_index:
		last_zone_index = player_zone_idx
		var z := _get_or_create_zone(player_zone_idx)
		if not z.is_empty():
			var zone_theme: LevelTheme = z.get("theme")
			if zone_theme != null:
				current_level = zone_theme
				_show_level_banner(zone_theme.level_name)

	for i in range(active_zones.size() - 1, -1, -1):
		var z: Dictionary = active_zones[i]
		var zone_node: Control = z.get("node") as Control
		var zone_is_gone: bool = zone_node == null or not is_instance_valid(zone_node)
		if zone_is_gone or zone_node.position.y > camera.position.y + 1200.0:
			if not zone_is_gone:
				zone_node.queue_free()
			active_zones.remove_at(i)

	if player.position.y < highest_y:
		highest_y = player.position.y
		camera.position.y = highest_y
		score = int((start_y - highest_y) / 10.0)
		_set_label_text(score_label, str(score))

	if not is_nan(camera.position.y) and not is_inf(camera.position.y) and not is_nan(last_platform_y) and not is_inf(last_platform_y):
		var spawn_guard := 0
		while last_platform_y > camera.position.y - 600.0 and spawn_guard < 64:
			spawn_guard += 1
			var diff := get_difficulty()
			var min_gap: float = lerpf(95.0, 135.0, diff)
			var max_gap: float = lerpf(130.0, 185.0, diff)
			last_platform_y -= randf_range(min_gap, max_gap)
			var random_x := randf_range(65.0, GAME_WIDTH - 65.0)
			spawn_platform(Vector2(random_x, last_platform_y))

	for child in platforms_container.get_children():
		if is_instance_valid(child) and child.position.y > camera.position.y + 600.0:
			child.queue_free()

	if player.position.y > camera.position.y + 520.0:
		trigger_game_over()

func _on_restart_button_pressed() -> void:
	var tree := get_tree()
	if tree == null:
		return
	tree.paused = false
	tree.reload_current_scene()

func _on_menu_button_pressed() -> void:
	var tree := get_tree()
	if tree == null:
		return
	tree.paused = false
	tree.change_scene_to_file("res://Scenes/menu.tscn")

func _on_pause_button_pressed() -> void:
	if is_game_over:
		return
	var tree := get_tree()
	if tree == null:
		return
	tree.paused = true
	if pause_menu != null and is_instance_valid(pause_menu):
		pause_menu.visible = true
	if pause_button != null and is_instance_valid(pause_button):
		pause_button.text = "||"

func _on_pause_continue_button_pressed() -> void:
	var tree := get_tree()
	if tree == null:
		return
	tree.paused = false
	if pause_menu != null and is_instance_valid(pause_menu):
		pause_menu.visible = false

func _on_pause_restart_button_pressed() -> void:
	var tree := get_tree()
	if tree == null:
		return
	tree.paused = false
	tree.reload_current_scene()

func _on_pause_main_menu_button_pressed() -> void:
	var tree := get_tree()
	if tree == null:
		return
	tree.paused = false
	tree.change_scene_to_file("res://Scenes/menu.tscn")

func spawn_platform(pos: Vector2) -> void:
	if platforms_container == null or not is_instance_valid(platforms_container) or PLATFORM_SCENE == null:
		return
	var platform := PLATFORM_SCENE.instantiate()
	if platform == null or not platform.has_method("apply_level"):
		return
	platform.position = pos
	var diff := get_difficulty()

	if pos.y < 500.0:
		if last_was_breakable:
			platform.type = platform.PlatformType.NORMAL
			last_was_breakable = false
		else:
			var moving_chance: float = lerpf(0.15, 0.35, diff)
			var disappearing_chance: float = lerpf(0.10, 0.25, diff)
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
	var platform_theme: LevelTheme = zone.get("theme")
	if platform_theme == null:
		platform_theme = current_level

	platforms_container.add_child(platform)
	platform.apply_level(platform_theme)

	if pos.y < 550.0 and (platform.type == platform.PlatformType.NORMAL or platform.type == platform.PlatformType.MOVING):
		if SPRING_SCENE != null and randf() < 0.15:
			var spring := SPRING_SCENE.instantiate()
			if spring != null:
				spring.position = Vector2(randf_range(-30.0, 30.0), -10.0)
				platform.add_child(spring)
		elif ENEMY_SCENE != null and score > 30 and randf() < lerpf(0.08, 0.20, diff):
			var walker := ENEMY_SCENE.instantiate()
			if walker != null and walker.has_method("apply_level"):
				walker.position = Vector2(randf_range(-12.0, 12.0), -56.0)
				platform.add_child(walker)
				walker.apply_level(platform_theme)

	if TOKEN_SCENE != null and pos.y < 450.0 and randf() < 0.25:
		var token := TOKEN_SCENE.instantiate()
		if token != null:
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

	var valid_levels: Array[LevelTheme] = []
	for candidate in levels:
		if candidate != null and is_instance_valid(candidate):
			valid_levels.append(candidate)
	if valid_levels.is_empty():
		return {}

	var chosen_theme: LevelTheme = valid_levels[0]
	if valid_levels.size() > 1:
		chosen_theme = valid_levels.pick_random()
		var attempts := 0
		while chosen_theme == last_zone_theme and attempts < 8:
			chosen_theme = valid_levels.pick_random()
			attempts += 1
	last_zone_theme = chosen_theme

	var start_score := zone_idx * LEVEL_STEP_SCORE
	var end_score := (zone_idx + 1) * LEVEL_STEP_SCORE

	var bottom_y := start_y - (float(start_score) * 10.0)
	var top_y := start_y - (float(end_score) * 10.0)
	if zone_idx == 0 and camera != null and is_instance_valid(camera):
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

		if start_h > 0.0 and chosen_theme.bg_start_texture != null:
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

		if end_h > 0.0 and chosen_theme.bg_end_texture != null:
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
	var ui := get_node_or_null("UI")
	if ui == null or not is_instance_valid(ui):
		return
	level_banner = Label.new()
	level_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_banner.position = Vector2(20, 95)
	level_banner.size = Vector2(500, 50)
	level_banner.add_theme_font_size_override("font_size", 26)
	level_banner.add_theme_color_override("font_outline_color", Color.BLACK)
	level_banner.add_theme_constant_override("outline_size", 6)
	level_banner.modulate.a = 0.0
	ui.add_child(level_banner)

func _show_level_banner(text_to_show: String) -> void:
	if level_banner == null or not is_instance_valid(level_banner):
		return
	level_banner.text = text_to_show
	level_banner.modulate.a = 1.0
	if not is_inside_tree():
		return
	var tween := create_tween()
	tween.tween_interval(2.2)
	tween.tween_property(level_banner, "modulate:a", 0.0, 0.8)
