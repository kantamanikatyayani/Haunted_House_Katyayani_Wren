extends Node2D


func _on_bathroom_2d_body_entered(body) -> void:
	if body is Player:
		get_tree().change_scene_to_file("res://Scenes/levels/bathroom.tscn")


func _on_hallway_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		get_tree().change_scene_to_file("res://Scenes/levels/hallway.tscn")
