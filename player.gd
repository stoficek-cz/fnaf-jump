extends CharacterBody2D

const MAX_SPEED = 500.0
const JUMP_VELOCITY = -950.0
const GRAVITY = 1200.0

# Šířka a střed herního sloupce
const GAME_WIDTH = 540.0
const SCREEN_CENTER_X = GAME_WIDTH / 2.0

# Vzdálenost od středu (v pixelech), kde postavička dosáhne plné rychlosti
const MAX_CONTROL_DISTANCE = 200.0
# Malá klidová zóna uprostřed, aby šlo snadno skákat rovně nahoru
const DEADZONE = 15.0

func _physics_process(delta: float) -> void:
	# 1. Gravitace
	velocity.y += GRAVITY * delta

	# 2. Ovládání pouze při držení levého tlačítka myši (nebo dotyku prstem na mobilu)
	var move_factor := 0.0

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var pointer_x := get_global_mouse_position().x
		var offset_from_center := pointer_x - SCREEN_CENTER_X

		if abs(offset_from_center) > DEADZONE:
			move_factor = clamp(offset_from_center / MAX_CONTROL_DISTANCE, -1.0, 1.0)

	# 3. Plynulé nastavení horizontální rychlosti
	velocity.x = move_toward(velocity.x, move_factor * MAX_SPEED, 2500.0 * delta)

	# 4. Pohyb a detekce kolizí
	move_and_slide()

	# 5. Odraz od plošiny při dopadu shora
	if is_on_floor():
		velocity.y = JUMP_VELOCITY

	# 6. Průchod okraji obrazovky
	if position.x < 0.0:
		position.x = GAME_WIDTH
	elif position.x > GAME_WIDTH:
		position.x = 0.0
