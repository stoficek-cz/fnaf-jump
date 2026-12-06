extends CharacterBody2D

const MAX_SPEED = 500.0
const JUMP_VELOCITY = -850.0
const SPRING_VELOCITY = -1450.0
const GRAVITY = 1200.0

const GAME_WIDTH = 540.0
const SCREEN_CENTER_X = GAME_WIDTH / 2.0
const MAX_CONTROL_DISTANCE = 200.0
const DEADZONE = 15.0

func _ready() -> void:
	add_to_group("player")

func _physics_process(delta: float) -> void:
	# 1. Gravitace
	velocity.y += GRAVITY * delta

	# 2. Proporcionální ovládání při držení tlačítka myši / prstu
	var move_factor := 0.0
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var pointer_x := get_global_mouse_position().x
		var offset_from_center := pointer_x - SCREEN_CENTER_X
		if abs(offset_from_center) > DEADZONE:
			move_factor = clamp(offset_from_center / MAX_CONTROL_DISTANCE, -1.0, 1.0)

	velocity.x = move_factor * MAX_SPEED

	# 3. Pohyb a detekce kolizí
	move_and_slide()

	# 4. Běžný odraz od plošiny
	if is_on_floor():
		velocity.y = JUMP_VELOCITY

	# 5. Průchod okraji obrazovky
	if position.x < 0.0:
		position.x = GAME_WIDTH
	elif position.x > GAME_WIDTH:
		position.x = 0.0

# Tuto funkci zavolá pružina (nebo později nepřítel při skoku na hlavu)
func boost_jump(force: float = SPRING_VELOCITY) -> void:
	velocity.y = force
