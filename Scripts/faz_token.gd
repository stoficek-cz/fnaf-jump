extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _process(_delta: float) -> void:
	# Jemné vznášení mince na místě
	var sprite := get_node_or_null("Sprite2D")
	if sprite:
		sprite.position.y = sin(Time.get_ticks_msec() * 0.005 + global_position.x) * 2.5

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameData.add_token(1)
		get_tree().call_group("main", "update_tokens_ui")
		queue_free()
