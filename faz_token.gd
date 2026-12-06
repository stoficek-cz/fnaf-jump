extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var scene = get_tree().current_scene
		if scene and has_method("add_token"):
			scene.call_vmethod("add_token")
		queue_free()
