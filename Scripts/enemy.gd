extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	for node_name in ["ColorRect", "Visual"]:
		var old_rect := get_node_or_null(node_name)
		if old_rect:
			old_rect.visible = false

func apply_level(theme: LevelTheme) -> void:
	if not theme:
		return

	var sprite := get_node_or_null("Sprite2D")
	if not sprite:
		sprite = Sprite2D.new()
		sprite.name = "Sprite2D"
		add_child(sprite)

	if not theme.enemy_textures.is_empty():
		var tex: Texture2D = theme.enemy_textures.pick_random()
		sprite.texture = tex
		sprite.modulate = Color.WHITE
		var tex_size := tex.get_size()
		if tex_size.x > 0 and tex_size.y > 0:
			var scale_factor = 44.0 / maxf(tex_size.x, tex_size.y)
			sprite.scale = Vector2(scale_factor, scale_factor)
	elif not theme.enemy_colors.is_empty():
		var img := Image.create(36, 36, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		sprite.texture = ImageTexture.create_from_image(img)
		sprite.scale = Vector2.ONE
		sprite.modulate = theme.enemy_colors.pick_random()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	if body.velocity.y > 0.0 and body.global_position.y < global_position.y:
		body.is_invincible = false
		body.boost_jump(body.JUMP_VELOCITY * 1.3)
		set_deferred("monitoring", false)
		queue_free()
	else:
		if body.get("is_invincible"):
			return
		var scene := get_tree().current_scene
		if scene and scene.has_method("trigger_game_over"):
			scene.trigger_game_over()
