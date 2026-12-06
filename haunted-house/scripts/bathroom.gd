extends Node2D


func _on_back_2_bedroom_body_entered(body: Node2D) -> void:
	if body is Player:
		get_tree().change_scene_to_file("res://Scenes/levels/bedroom.tscn")
