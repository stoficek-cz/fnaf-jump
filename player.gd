extends CharacterBody2D

const GRAVITY := 1400.0
const JUMP_VELOCITY := -1050.0
const BOOST_VELOCITY := -2050.0
const MAX_SPEED := 420.0
const GAME_WIDTH := 540.0
const SCREEN_CENTER_X := 270.0
const DEADZONE := 15.0
const MAX_CONTROL_DISTANCE := 180.0
var is_invincible := false

func _ready() -> void:
	add_to_group("player")
	_generate_pixel_skin()

func _generate_pixel_skin() -> void:
	var sprite := get_node_or_null("Sprite2D")
	if not sprite:
		return

	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var skin_id: String = GameData.selected_skin
	var base_color: Color = GameData.SKINS[skin_id]["color"]
	var outline_color: Color = base_color.darkened(0.45)

	# 1. Obrys a hlava (x: 3..12, y: 4..13)
	for x in range(2, 14):
		for y in range(3, 15):
			if x == 2 or x == 13 or y == 3 or y == 14:
				img.set_pixel(x, y, outline_color)
			else:
				img.set_pixel(x, y, base_color)

	# 2. Oči (bílé + černé zorničky)
	for x in [5, 6, 9, 10]:
		for y in [7, 8]:
			img.set_pixel(x, y, Color.WHITE)
	img.set_pixel(6, 8, Color.BLACK)
	img.set_pixel(9, 8, Color.BLACK)

	# 3. Čumáček / pusa
	for x in range(6, 10):
		img.set_pixel(x, 11, base_color.lightened(0.25))
		img.set_pixel(x, 12, Color.BLACK)
	img.set_pixel(7, 10, Color.BLACK)
	img.set_pixel(8, 10, Color.BLACK)

	# 4. Detaily podle vybraného animatronika
	if skin_id == "freddy":
		# Černý cylindr nahoře + ouška
		for x in range(5, 11):
			for y in range(0, 3):
				img.set_pixel(x, y, Color(0.12, 0.12, 0.12))
		for x in range(4, 12):
			img.set_pixel(x, 2, Color(0.12, 0.12, 0.12))
		img.set_pixel(2, 3, base_color)
		img.set_pixel(13, 3, base_color)

	elif skin_id == "bonnie":
		# Dlouhé fialové uši + červený motýlek
		for y in range(0, 3):
			img.set_pixel(4, y, base_color)
			img.set_pixel(5, y, base_color)
			img.set_pixel(10, y, base_color)
			img.set_pixel(11, y, base_color)
		img.set_pixel(7, 15, Color.RED)
		img.set_pixel(8, 15, Color.RED)

	elif skin_id == "chica":
		# Chocholka + oranžový zobák
		img.set_pixel(7, 1, base_color)
		img.set_pixel(8, 2, base_color)
		for x in range(6, 10):
			for y in range(10, 12):
				img.set_pixel(x, y, Color.ORANGE)

	elif skin_id == "foxy":
		# Špičaté uši + pirátská páska přes oko
		for y in range(1, 3):
			img.set_pixel(3, y, base_color)
			img.set_pixel(12, y, base_color)
		for x in range(9, 12):
			for y in range(6, 9):
				img.set_pixel(x, y, Color.BLACK)

	sprite.texture = ImageTexture.create_from_image(img)
	sprite.scale = Vector2(2.5, 2.5)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var rect := get_node_or_null("ColorRect")
	if rect:
		rect.visible = false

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
			var collider := col.get_collider()
			if collider and collider.has_method("on_player_landed"):
				collider.on_player_landed(self)
				break

		is_invincible = false
		velocity.y = JUMP_VELOCITY
		squash_stretch()

	# Vizuální blikání během nezranitelnosti z pružiny
	var sprite := get_node_or_null("Sprite2D")
	if sprite:
		if is_invincible:
			sprite.modulate.a = 0.55 if int(Time.get_ticks_msec() / 70.0) % 2 == 0 else 1.0
		else:
			sprite.modulate.a = 1.0

	# 5. Průchod okraji obrazovky
	if position.x < 0.0:
		position.x = GAME_WIDTH
	elif position.x > GAME_WIDTH:
		position.x = 0.0

func boost_jump(custom_velocity: float = BOOST_VELOCITY) -> void:
	velocity.y = custom_velocity
	if custom_velocity <= BOOST_VELOCITY:
		is_invincible = true
	squash_stretch()

func squash_stretch() -> void:
	var sprite := get_node_or_null("Sprite2D")
	if sprite:
		sprite.scale = Vector2(3.1, 1.9)
		var tween := create_tween()
		tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(sprite, "scale", Vector2(2.5, 2.5), 0.18)
