extends Area2D

var move_speed := 90.0
var move_dir := 1.0
var is_platform_walker := false

@onready var visual: ColorRect = $Visual

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if is_platform_walker:
		move_speed = 0.0
		visual.color = Color(1.0, 0.45, 0.1, 1.0) # Oranžový statický nepřítel
	_generate_enemy_sprite()

func _generate_enemy_sprite() -> void:
	var sprite := get_node_or_null("Sprite2D")
	if not sprite:
		sprite = Sprite2D.new()
		sprite.name = "Sprite2D"
		add_child(sprite)

	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var metal_dark := Color(0.22, 0.24, 0.28)
	var metal_light := Color(0.48, 0.52, 0.58)
	var eye_red := Color(1.0, 0.12, 0.12)
	var eye_glow := Color(1.0, 0.75, 0.2)
	var teeth_c := Color(0.92, 0.92, 0.90)

	# 1. Kovová lebka Endoskeletona (x: 3..12, y: 2..13)
	for x in range(3, 13):
		for y in range(2, 14):
			if x == 3 or x == 12 or y == 2 or y == 13:
				img.set_pixel(x, y, metal_dark)
			else:
				img.set_pixel(x, y, metal_light)

	# Kovové anténky / uši nahoře
	for y in range(0, 3):
		img.set_pixel(4, y, metal_dark)
		img.set_pixel(11, y, metal_dark)

	# 2. Černé oční důlky + zářící červené oči
	for x in [5, 6, 9, 10]:
		for y in [5, 6, 7]:
			img.set_pixel(x, y, Color.BLACK)
	img.set_pixel(6, 6, eye_red)
	img.set_pixel(9, 6, eye_red)
	img.set_pixel(5, 6, eye_glow)
	img.set_pixel(10, 6, eye_glow)

	# 3. Otevřená čelist se zuby (y: 10..12)
	for x in range(5, 11):
		img.set_pixel(x, 10, Color.BLACK)
		img.set_pixel(x, 11, Color.BLACK)
	for x in [5, 7, 9]:
		img.set_pixel(x, 10, teeth_c)
	for x in [6, 8, 10]:
		img.set_pixel(x, 11, teeth_c)

	sprite.texture = ImageTexture.create_from_image(img)
	sprite.scale = Vector2(2.6, 2.6)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var rect := get_node_or_null("ColorRect")
	if rect:
		rect.visible = false

func _physics_process(delta: float) -> void:
	if is_platform_walker:
		return

	# Létající nepřítel jezdí po celé šířce obrazovky
	position.x += move_speed * move_dir * delta
	if position.x < 45.0:
		move_dir = 1.0
	elif position.x > 495.0:
		move_dir = -1.0

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	# Skok na nepřítele shora -> ukončení štítu, zničení nepřítele a odraz hráče
	if body.velocity.y > 0.0 and body.global_position.y < global_position.y:
		body.is_invincible = false
		body.boost_jump(body.JUMP_VELOCITY * 1.3)
		set_deferred("monitoring", false)
		queue_free()
	else:
		# Náraz z boku nebo zespodu -> přežije, pokud má štít z pružiny
		if body.get("is_invincible"):
			return
		var scene := get_tree().current_scene
		if scene and scene.has_method("trigger_game_over"):
			scene.trigger_game_over()
