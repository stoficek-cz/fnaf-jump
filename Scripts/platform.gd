extends StaticBody2D

enum PlatformType { NORMAL, MOVING, DISAPPEARING, BREAKABLE }

var type: PlatformType = PlatformType.NORMAL
var move_speed := 120.0
var move_dir := 1.0
var is_broken := false
var is_fading := false

@onready var collision: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
@onready var top_detector: Area2D = get_node_or_null("TopDetector") as Area2D

func _ready() -> void:
	for node_name in ["ColorRect", "Visual"]:
		var old_rect := get_node_or_null(node_name)
		if old_rect != null and is_instance_valid(old_rect):
			old_rect.visible = false

	if type == PlatformType.BREAKABLE:
		if collision != null and is_instance_valid(collision):
			collision.disabled = true
		if top_detector != null and is_instance_valid(top_detector) and not top_detector.body_entered.is_connected(_on_breakable_touched):
			top_detector.body_entered.connect(_on_breakable_touched)

func apply_level(theme: LevelTheme) -> void:
	if theme == null or not is_instance_valid(theme):
		return

	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "Sprite2D"
		add_child(sprite)

	# Vygeneruje čistě bílý podklad 100x22 px
	var img := Image.create(100, 22, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	sprite.texture = ImageTexture.create_from_image(img)

	# Obarví podklad (nebo vymění za texturu) podle typu plošiny
	match type:
		PlatformType.NORMAL:
			if theme.tex_normal:
				sprite.texture = theme.tex_normal
				sprite.modulate = Color.WHITE
			else:
				sprite.modulate = theme.color_normal
		PlatformType.MOVING:
			if theme.tex_moving:
				sprite.texture = theme.tex_moving
				sprite.modulate = Color.WHITE
			else:
				sprite.modulate = theme.color_moving
		PlatformType.DISAPPEARING:
			if theme.tex_disappearing:
				sprite.texture = theme.tex_disappearing
				sprite.modulate = Color.WHITE
			else:
				sprite.modulate = theme.color_disappearing
		PlatformType.BREAKABLE:
			if theme.tex_breakable:
				sprite.texture = theme.tex_breakable
				sprite.modulate = Color.WHITE
			else:
				sprite.modulate = theme.color_breakable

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

func _on_breakable_touched(body: Node2D) -> void:
	if body != null and is_instance_valid(body) and body.is_in_group("player") and body.velocity.y > 0.0 and not is_broken:
		is_broken = true

func on_player_landed(_player: Node2D) -> void:
	if type == PlatformType.DISAPPEARING and not is_fading:
		is_fading = true
		if collision != null and is_instance_valid(collision):
			collision.set_deferred("disabled", true)
