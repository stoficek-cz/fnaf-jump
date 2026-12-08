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
