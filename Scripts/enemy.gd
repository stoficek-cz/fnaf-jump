extends Area2D

# Vizuál hráče (buff_helpy.png 145x191 @ scale 0.5) je ~72.5 x 95.5 px.
const TARGET_HEIGHT := 92.0
const MAX_WIDTH := 76.0
const FOOT_Y := 46.0

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	for node_name in ["ColorRect", "Visual"]:
		var old_rect := get_node_or_null(node_name)
		if old_rect != null and is_instance_valid(old_rect):
			old_rect.visible = false

func apply_level(theme: LevelTheme) -> void:
	if theme == null or not is_instance_valid(theme):
		return

	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "Sprite2D"
		add_child(sprite)

	var usable_textures: Array[Texture2D] = []
	for candidate in theme.enemy_textures:
		if candidate != null and is_instance_valid(candidate):
			usable_textures.append(candidate)

	var tex_size := Vector2.ZERO
	if not usable_textures.is_empty():
		var tex: Texture2D = usable_textures.pick_random()
		sprite.texture = tex
		sprite.modulate = Color.WHITE
		tex_size = Vector2(tex.get_size())
	elif not theme.enemy_colors.is_empty():
		var img := Image.create(36, 36, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		sprite.texture = ImageTexture.create_from_image(img)
		sprite.modulate = theme.enemy_colors.pick_random()
		tex_size = Vector2(img.get_size())

	# Nastaví měřítko a hitbox až po přiřazení textury, aby je nic neresetovalo.
	sprite.region_enabled = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_visual_size(sprite, tex_size)

func _apply_visual_size(sprite: Sprite2D, tex_size: Vector2) -> void:
	if sprite == null or not is_instance_valid(sprite):
		return
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return

	var scale_factor: float = minf(TARGET_HEIGHT / tex_size.y, MAX_WIDTH / tex_size.x)
	var draw_w: float = tex_size.x * scale_factor
	var draw_h: float = tex_size.y * scale_factor
	sprite.scale = Vector2(scale_factor, scale_factor)
	# Spodní okraj sprite i kolize je stále na FOOT_Y bez ohledu na poměr stran.
	sprite.position = Vector2(0.0, FOOT_Y - draw_h * 0.5)

	var collision := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision != null and is_instance_valid(collision):
		var shape := RectangleShape2D.new()
		shape.size = Vector2(draw_w, draw_h)
		collision.shape = shape
		collision.position = sprite.position

func _on_body_entered(body: Node2D) -> void:
	if body == null or not is_instance_valid(body):
		return
	if not body.is_in_group("player"):
		return

	if body.velocity.y > 0.0 and body.global_position.y < global_position.y and body.has_method("boost_jump") and "JUMP_VELOCITY" in body:
		body.is_invincible = false
		body.boost_jump(body.JUMP_VELOCITY * 1.3)
		set_deferred("monitoring", false)
		queue_free()
	else:
		if body.get("is_invincible"):
			return
		var tree := get_tree()
		if tree == null:
			return
		var scene := tree.current_scene
		if scene != null and is_instance_valid(scene) and scene.has_method("trigger_game_over"):
			scene.trigger_game_over()
