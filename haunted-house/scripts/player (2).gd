extends CharacterBody2D
class_name Player

@export var speed: float = 200.0
@export var acceleration: float = 0.05
@export var deceleration: float = 0.08
@onready var animated_sprite = $AnimatedSprite2D

@warning_ignore("unused_parameter")
func _physics_process(delta):
	# Call your movement function every frame
	get_input()
	
	# Start the countdown timer the moment any movement key is pressed
	if Input.is_action_pressed("A") or Input.is_action_pressed("D") or Input.is_action_pressed("W") or Input.is_action_pressed("S") or Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") != Vector2.ZERO:
		GlobalInventory.start_timer_on_movement()

func get_input() -> void:
	if Input.is_action_pressed("Shift"):
		speed = 130
	else:
		speed = 95
		
	if Input.is_action_pressed("D"):
		velocity.x = lerp(velocity.x, speed, acceleration)
		animated_sprite.play("walk")
		$AnimatedSprite2D.flip_h = false
		
	elif Input.is_action_pressed("A"):
		velocity.x = lerp(velocity.x, -speed, acceleration)
		animated_sprite.play("walk")
		$AnimatedSprite2D.flip_h = true

	else:
		velocity.x=lerp(velocity.x, 0.0, deceleration)


	
	if Input.is_action_pressed("S"):
		velocity.y = lerp(velocity.y, speed, acceleration)
		animated_sprite.play("walk")
		
	elif Input.is_action_pressed("W"):
		velocity.y = lerp(velocity.y, -speed, acceleration)
		animated_sprite.play("walk")
		
	else:
		velocity.y=lerp(velocity.y,0.0,deceleration)
	
	
	if velocity.x == 0 and velocity.y == 0:
		animated_sprite.play("idle")
	
	
	
	move_and_slide()
