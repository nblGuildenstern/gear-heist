extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if(body.name == "Player"):
		CutsceneManager.start_cutscene("intro")
		queue_free()
	pass # Replace with function body.
