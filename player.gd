extends CharacterBody2D

const SPEED = 400.0
const JUMP_VELOCITY = -750.0
const GRAVITY = 1200.0

# Šířka našeho herního sloupce (nastavili jsme v Project Settings)
const GAME_WIDTH = 540.0

func _physics_process(delta: float) -> void:
	# 1. Gravitace (přičítá rychlost pádu každý snímek)
	velocity.y += GRAVITY * delta

	# 2. Ovládání do stran (šipky vlevo/vpravo nebo A/D)
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# 3. Samotný pohyb a detekce kolizí
	move_and_slide()

	# 4. Odraz od země/plošiny při dopadu
	if is_on_floor():
		velocity.y = JUMP_VELOCITY

	# 5. Průchod okraji obrazovky (vyjedeš vlevo -> objevíš se vpravo)
	if position.x < 0:
		position.x = GAME_WIDTH
	elif position.x > GAME_WIDTH:
		position.x = 0
