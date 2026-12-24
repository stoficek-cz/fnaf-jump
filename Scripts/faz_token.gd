extends Area2D

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _process(_delta: float) -> void:
	# Jemné vznášení mince na místě
	var sprite := get_node_or_null("Sprite2D")
	if sprite != null and is_instance_valid(sprite):
		sprite.position.y = sin(Time.get_ticks_msec() * 0.005 + global_position.x) * 2.5

func _on_body_entered(body: Node2D) -> void:
	if body == null or not is_instance_valid(body) or not body.is_in_group("player"):
		return
	var game_data: Node = get_node_or_null("/root/GameData")
	if game_data != null and game_data.has_method("add_token"):
		game_data.add_token(1)
	var tree := get_tree()
	if tree != null:
		tree.call_group("main", "update_tokens_ui")
	queue_free()
