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
	top_detector.body_entered.connect(_on_top_detector_body_entered)
	setup_appearance()

func setup_appearance() -> void:
	match type:
		PlatformType.NORMAL:
			visual.color = Color(0.2, 0.8, 0.2, 1.0)
		PlatformType.MOVING:
			visual.color = Color(0.2, 0.6, 1.0, 1.0)
		PlatformType.DISAPPEARING:
			visual.color = Color(0.95, 0.95, 0.95, 1.0)
		PlatformType.BREAKABLE:
			visual.color = Color(0.55, 0.3, 0.15, 1.0)
			collision.disabled = true

func _physics_process(delta: float) -> void:
	if type == PlatformType.MOVING:
		position.x += move_speed * move_dir * delta
		if position.x < 55.0:
			move_dir = 1.0
		elif position.x > 485.0:
			move_dir = -1.0

	if is_broken:
		position.y += 450.0 * delta

	if is_fading:
		visual.modulate.a -= delta * 2.8
		if visual.modulate.a <= 0.0:
			queue_free()

func _on_top_detector_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	if type == PlatformType.DISAPPEARING and not is_fading:
		# Spustí se jen pokud hráč přichází shora (nezespodu při výskoku skrz)
		if body.global_position.y < global_position.y:
			is_fading = true
			collision.set_deferred("disabled", true)
			body.boost_jump(body.JUMP_VELOCITY)
	elif type == PlatformType.BREAKABLE and body.velocity.y > 0.0:
		is_broken = true
