extends Area2D

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	_generate_spring_sprite()

func _generate_spring_sprite() -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "Sprite2D"
		add_child(sprite)

	var img := Image.create(12, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var red_top := Color(0.95, 0.18, 0.18)
	var red_dark := Color(0.62, 0.08, 0.08)
	var metal_light := Color(0.82, 0.85, 0.90)
	var metal_dark := Color(0.42, 0.46, 0.52)
	var base_c := Color(0.22, 0.24, 0.28)

	# 1. Horní červená odrazová deska (y: 0..2)
	for x in range(1, 11):
		img.set_pixel(x, 0, red_top)
		img.set_pixel(x, 1, red_top)
		img.set_pixel(x, 2, red_dark)

	# 2. Kovová spirála pružiny (y: 3..7)
	for x in range(3, 9):
		img.set_pixel(x, 3, metal_dark)
		img.set_pixel(x, 4, metal_light)
		img.set_pixel(x, 5, metal_dark)
		img.set_pixel(x, 6, metal_light)
		img.set_pixel(x, 7, metal_dark)

	# 3. Spodní kovová základna (y: 8..9)
	for x in range(2, 10):
		img.set_pixel(x, 8, base_c)
		img.set_pixel(x, 9, base_c)

	sprite.texture = ImageTexture.create_from_image(img)
	sprite.scale = Vector2(2.6, 2.4)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var rect := get_node_or_null("ColorRect")
	if rect != null and is_instance_valid(rect):
		rect.visible = false

func _on_body_entered(body: Node2D) -> void:
	if body == null or not is_instance_valid(body):
		return
	if body.is_in_group("player") and body.has_method("boost_jump") and "JUMP_VELOCITY" in body:
		# Odpálí hráče jen pokud je nad pružinou a padá dolů (nebo se právě odrazil od plošiny pod ní)
		var is_above := body.global_position.y < global_position.y
		var is_landing: bool = body.velocity.y > 0.0 or abs(body.velocity.y - body.JUMP_VELOCITY) < 40.0
		if is_above and is_landing:
			body.boost_jump()
			var sprite := get_node_or_null("Sprite2D") as Sprite2D
			if sprite != null and is_instance_valid(sprite):
				sprite.scale = Vector2(2.2, 3.4)
				if is_inside_tree():
					var tween := create_tween()
					tween.tween_property(sprite, "scale", Vector2(2.6, 2.4), 0.2)
