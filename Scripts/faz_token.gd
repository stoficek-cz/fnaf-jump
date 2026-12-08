extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_generate_pixel_token()

func _generate_pixel_token() -> void:
	var sprite := get_node_or_null("Sprite2D")
	if not sprite:
		sprite = Sprite2D.new()
		sprite.name = "Sprite2D"
		add_child(sprite)

	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var gold_main := Color(1.0, 0.82, 0.12)
	var gold_edge := Color(0.75, 0.48, 0.05)
	var gold_light := Color(1.0, 0.96, 0.55)
	var letter_color := Color(0.32, 0.16, 0.02)

	# 1. Kulatý tvar mince 12x12
	for x in range(12):
		for y in range(12):
			var dx := x - 5.5
			var dy := y - 5.5
			var dist := sqrt(dx * dx + dy * dy)
			if dist <= 5.6:
				if dist >= 4.4:
					img.set_pixel(x, y, gold_edge)
				else:
					img.set_pixel(x, y, gold_main)

	# 2. Horní světelný odlesk
	for x in range(4, 8):
		img.set_pixel(x, 2, gold_light)

	# 3. Tmavé písmeno "F" uprostřed
	for y in range(3, 9):
		img.set_pixel(4, y, letter_color)
	for x in range(5, 8):
		img.set_pixel(x, 3, letter_color)
	img.set_pixel(5, 6, letter_color)
	img.set_pixel(6, 6, letter_color)

	sprite.texture = ImageTexture.create_from_image(img)
	sprite.scale = Vector2(2.2, 2.2)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var rect := get_node_or_null("ColorRect")
	if rect:
		rect.visible = false

func _process(_delta: float) -> void:
	# Jemné vznášení mince na místě
	var sprite := get_node_or_null("Sprite2D")
	if sprite:
		sprite.position.y = sin(Time.get_ticks_msec() * 0.005 + global_position.x) * 2.5

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameData.add_token(1)
		get_tree().call_group("main", "update_tokens_ui")
		queue_free()
