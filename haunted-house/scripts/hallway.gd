extends Node2D



func _on_attic_2d_body_entered(body) -> void:
	if body is Player:
		get_tree().change_scene_to_file("res://Scenes/levels/attic.tscn")


func _on_bedroom_2d_body_entered(body) -> void:
	if body is Player:
		get_tree().change_scene_to_file("res://Scenes/levels/bedroom.tscn")



func _on_kitchen_2d_body_entered(body) -> void:
	if body is Player:
		get_tree().change_scene_to_file("res://Scenes/levels/kitchen.tscn")
