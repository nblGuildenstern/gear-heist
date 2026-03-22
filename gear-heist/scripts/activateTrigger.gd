extends Area2D

@export var node: Node2D

func _on_body_entered(body: Node2D) -> void:
	if(body.name == "Player"):
		node.visible = true
