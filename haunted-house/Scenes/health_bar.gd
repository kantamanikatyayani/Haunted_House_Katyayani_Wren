extends Control

@export var health_node: Health

func _ready() -> void:
	await get_tree().create_timer(0.1).timeout 
	update_health_ui()

func update_health_ui():
	set_health_bar()

func set_health_bar():
	$HealthBar.value = health_node.health
	print("healthset!!!")
