extends StaticBody2D

enum PlatformType { NORMAL, MOVING, DISAPPEARING, BREAKABLE }

var type: PlatformType = PlatformType.NORMAL
var move_speed := 120.0
var move_dir := 1.0
var is_broken := false
var is_fading := false

@onready var visual: ColorRect = $Visual
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var top_detector: Area2D = $TopDetector

func _ready() -> void:
	setup_appearance()
	# Hnědá rozbitná plošina nemá pevnou kolizi (hráč skrz ni propadne, když praskne)
	if type == PlatformType.BREAKABLE:
		collision.disabled = true
		top_detector.body_entered.connect(_on_breakable_touched)

func _on_breakable_touched(body: Node2D) -> void:
	if body.is_in_group("player") and body.velocity.y > 0.0 and not is_broken:
		is_broken = true

# Tuto funkci zavolá přímo hráč v momentě, kdy se nohama dotkne plošiny shora
func on_player_landed(_player: Node2D) -> void:
	if type == PlatformType.DISAPPEARING and not is_fading:
		is_fading = true
		collision.set_deferred("disabled", true)

func setup_appearance() -> void:
	var sprite := get_node_or_null("Sprite2D")
	if not sprite:
		sprite = Sprite2D.new()
		sprite.name = "Sprite2D"
		add_child(sprite)

	var img := Image.create(24, 6, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	if type == PlatformType.NORMAL:
		var main_c := Color(0.22, 0.78, 0.25)
		var top_c := Color(0.45, 0.95, 0.45)
		var bot_c := Color(0.10, 0.48, 0.14)
		for x in range(24):
			img.set_pixel(x, 0, top_c)
			for y in range(1, 5):
				img.set_pixel(x, y, main_c)
			img.set_pixel(x, 5, bot_c)

	elif type == PlatformType.MOVING:
		var main_c := Color(0.20, 0.55, 0.95)
		var edge_c := Color(0.10, 0.28, 0.58)
		var light_c := Color(0.65, 0.85, 1.0)
		for x in range(24):
			for y in range(6):
				img.set_pixel(x, y, edge_c if (x == 0 or x == 23 or y == 0 or y == 5) else main_c)
		# Kovové šipky / nýty na pohyblivém pásu
		for x in [4, 11, 18]:
			img.set_pixel(x, 2, light_c)
			img.set_pixel(x + 1, 3, light_c)
			img.set_pixel(x, 4, light_c)

	elif type == PlatformType.DISAPPEARING:
		var cloud_c := Color(0.95, 0.97, 1.0)
		var shade_c := Color(0.72, 0.80, 0.90)
		for x in range(1, 23):
			for y in range(1, 5):
				img.set_pixel(x, y, cloud_c)
		for x in range(3, 21):
			img.set_pixel(x, 0, cloud_c)
			img.set_pixel(x, 5, shade_c)

	elif type == PlatformType.BREAKABLE:
		var wood_c := Color(0.58, 0.34, 0.14)
		var dark_c := Color(0.32, 0.16, 0.05)
		for x in range(24):
			for y in range(6):
				img.set_pixel(x, y, dark_c if (y == 0 or y == 5) else wood_c)
		# Prasklina uprostřed prkna
		img.set_pixel(11, 1, dark_c)
		img.set_pixel(12, 2, dark_c)
		img.set_pixel(11, 3, dark_c)
		img.set_pixel(12, 4, dark_c)

	sprite.texture = ImageTexture.create_from_image(img)
	sprite.scale = Vector2(4.17, 3.67)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	if visual:
		visual.visible = false

	var rect := get_node_or_null("ColorRect")
	if rect:
		rect.visible = false

func _physics_process(delta: float) -> void:
	if type == PlatformType.MOVING:
		position.x += move_speed * move_dir * delta
		if position.x < 55.0:
			move_dir = 1.0
		elif position.x > 485.0:
			move_dir = -1.0

	if is_broken:
		position.y += 450.0 * delta
		rotation += 2.5 * delta
		if position.y > 2000.0:
			queue_free()

	if is_fading:
		modulate.a -= delta * 2.8
		if modulate.a <= 0.0:
			queue_free()

func _on_top_detector_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	if type == PlatformType.DISAPPEARING and not is_fading:
		# Spustí se jen pokud je hráč nad středem plošiny (ne zespodu)
		if body.global_position.y < global_position.y - 8.0:
			is_fading = true
			collision.set_deferred("disabled", true)
			body.boost_jump(body.JUMP_VELOCITY)
	elif type == PlatformType.BREAKABLE and not is_broken:
		if body.global_position.y < global_position.y - 8.0:
			is_broken = true
			collision.set_deferred("disabled", true)
