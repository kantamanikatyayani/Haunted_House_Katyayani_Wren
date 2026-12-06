extends CharacterBody2D

func _on_health_health_depleted(diff: int) -> void:
	animated_sprite.play("fading")
	await get_tree().create_timer(10).timeout
	queue_free()

@export var speed = 700
var player_chase = false
var player = null
@export var acceleration: float = 0.05
@export var deceleration: float = 0.08
@onready var animated_sprite = $enemyghost

func _physics_process(delta):
	if player_chase:
		position += (player.position - position)/speed
		animated_sprite.play("normal")


func _on_detection_area_body_entered(body):
	player = body
	player_chase = true
	
	if (player.position.x - position.x) < 0:
		$enemyghost.flip_h = false
			
	else:
		$enemyghost.flip_h = true
	

func _on_detection_area_body_exited(body):
	player = null
	player_chase = false
	
