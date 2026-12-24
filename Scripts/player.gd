extends CharacterBody2D

@export var visual_fps: float = 30.0

const GRAVITY := 1400.0
const JUMP_VELOCITY := -1050.0
const BOOST_VELOCITY := -2050.0
const MAX_SPEED := 420.0
const GAME_WIDTH := 540.0
const SCREEN_CENTER_X := 270.0
const DEADZONE := 15.0
const MAX_CONTROL_DISTANCE := 180.0
const FALLBACK_SKIN_TEXTURE := "res://Assets/fnaf1assets/fnaf1_animatronics/night_guard.png"
const EXCLUDED_TEXTURE_TOKENS := ["faztoken", "freddyove", "purpleguy"]
var is_invincible := false

var _visual_accum: float = 0.0
var _visual_node: Node2D = null
var _visual_offset: Vector2 = Vector2.ZERO
var _snapped_world_pos: Vector2 = Vector2.ZERO
var _visual_base_scale: Vector2 = Vector2.ONE

func _ready() -> void:
	add_to_group("player")
	_visual_node = _find_visual_node()
	if _visual_node != null and is_instance_valid(_visual_node):
		_visual_offset = _visual_node.position
		_visual_base_scale = _visual_node.scale
		_apply_skin()
		_snap_visual_to_body()

func _apply_skin() -> void:
	if _visual_node == null or not is_instance_valid(_visual_node):
		return
	var sprite: Sprite2D = _visual_node as Sprite2D
	if sprite == null:
		return

	var game_data: Node = get_node_or_null("/root/GameData")
	var skins: Dictionary = {}
	var skin_id: String = ""
	if game_data != null:
		if game_data.has_method("get_valid_skins"):
			skins = game_data.get_valid_skins()
		elif game_data.get("SKINS") is Dictionary:
			skins = game_data.get("SKINS")
		skin_id = str(game_data.get("selected_skin"))
	var path: String = ""
	if skins.has(skin_id) and skins[skin_id] is Dictionary:
		path = str(skins[skin_id].get("texture", ""))
	if not _is_valid_skin_texture(path):
		path = FALLBACK_SKIN_TEXTURE

	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		texture = load(FALLBACK_SKIN_TEXTURE) as Texture2D
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _is_valid_skin_texture(path: String) -> bool:
	if path.is_empty():
		return false
	var lower_path: String = path.to_lower()
	for raw_token in EXCLUDED_TEXTURE_TOKENS:
		var token: String = str(raw_token)
		if lower_path.contains(token):
			return false
	if OS.has_feature("editor"):
		return FileAccess.file_exists(path)
	return ResourceLoader.exists(path)

func _find_visual_node() -> Node2D:
	var n := get_node_or_null("Sprite2D")
	if n is Node2D:
		return n as Node2D
	n = get_node_or_null("AnimatedSprite2D")
	if n is Node2D:
		return n as Node2D
	for child in get_children():
		if is_instance_valid(child) and (child is Sprite2D or child is AnimatedSprite2D):
			return child as Node2D
	return null

func _physics_process(delta: float) -> void:
	# 1. Gravitace
	velocity.y += GRAVITY * delta

	# 2. Proporcionální ovládání s plynulým dobržďováním
	var move_factor := 0.0
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var pointer_x := get_global_mouse_position().x
		var offset_from_center := pointer_x - SCREEN_CENTER_X
		if abs(offset_from_center) > DEADZONE:
			move_factor = clamp(offset_from_center / MAX_CONTROL_DISTANCE, -1.0, 1.0)

	velocity.x = move_toward(velocity.x, move_factor * MAX_SPEED, 2200.0 * delta)

	# 3. Pohyb a kolize
	move_and_slide()

	# 4. Odraz od plošiny (vypne nezranitelnost z pružiny a aktivuje speciální plošiny)
	if is_on_floor():
		for i in range(get_slide_collision_count()):
			var col := get_slide_collision(i)
			if col == null:
				continue
			var collider := col.get_collider()
			if collider != null and is_instance_valid(collider) and collider.has_method("on_player_landed"):
				collider.on_player_landed(self)
				break

		is_invincible = false
		velocity.y = JUMP_VELOCITY
		squash_stretch()

	# Vizuální blikání během nezranitelnosti z pružiny
	if _visual_node != null and is_instance_valid(_visual_node):
		if is_invincible:
			_visual_node.modulate.a = 0.55 if int(Time.get_ticks_msec() / 70.0) % 2 == 0 else 1.0
		else:
			_visual_node.modulate.a = 1.0

	# 5. Průchod okraji obrazovky
	var wrapped := false
	if position.x < 0.0:
		position.x = GAME_WIDTH
		wrapped = true
	elif position.x > GAME_WIDTH:
		position.x = 0.0
		wrapped = true

	_update_visual(delta, wrapped)

func _update_visual(delta: float, force_snap: bool) -> void:
	if _visual_node == null or not is_instance_valid(_visual_node):
		return
	if visual_fps <= 0.0 or force_snap:
		_visual_accum = 0.0
		_snap_visual_to_body()
	else:
		_visual_accum += delta
		var step := 1.0 / visual_fps
		if _visual_accum >= step:
			# Keep remainder for stable pacing, but avoid a big backlog after long frames.
			_visual_accum = fmod(_visual_accum, step)
			_snap_visual_to_body()
	# Keep the sprite frozen at the last snapped world position between ticks,
	# while still inheriting the Player's scale (no top_level).
	_visual_node.global_position = _snapped_world_pos

func _snap_visual_to_body() -> void:
	if _visual_node != null and is_instance_valid(_visual_node):
		_snapped_world_pos = to_global(_visual_offset)
		_visual_node.global_position = _snapped_world_pos

func boost_jump(custom_velocity: float = BOOST_VELOCITY) -> void:
	velocity.y = custom_velocity
	if custom_velocity <= BOOST_VELOCITY:
		is_invincible = true
	squash_stretch()

func squash_stretch() -> void:
	if _visual_node == null or not is_instance_valid(_visual_node):
		return
	# Scale relative to the sprite's authored base scale (scene uses 0.5),
	# so landing/boosts never blow it up to a hardcoded oversized value.
	_visual_node.scale = Vector2(_visual_base_scale.x * 1.24, _visual_base_scale.y * 0.76)
	if not is_inside_tree():
		return
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(_visual_node, "scale", _visual_base_scale, 0.18)
