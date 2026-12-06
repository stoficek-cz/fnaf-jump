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

	# Skok na nepřítele shora -> zničení nepřítele a odraz hráče
	if body.velocity.y > 0.0 and body.global_position.y < global_position.y:
		body.boost_jump(body.JUMP_VELOCITY * 1.3)
		queue_free()
	else:
		# Náraz z boku nebo zespodu -> konec hry
		var scene := get_tree().current_scene
		if scene and scene.has_method("trigger_game_over"):
			scene.trigger_game_over()
