extends CharacterBody2D
class_name Player

@export var speed: float = 200.0
@export var acceleration: float = 0.05
@export var deceleration: float = 0.08
@export var smack_cooldown: float = 2.5

@onready var animated_sprite = $AnimatedSprite2D
@onready var flashlight: PointLight2D = $PointLight2D
@onready var panic_audio: AudioStreamPlayer2D = $PanicAudio

var flicker_timer: float = 0.0
var smack_cooldown_timer: float = 0.0

func _process(delta: float) -> void:
	# 1. Handle smack cooldown timer
	if smack_cooldown_timer > 0.0:
		smack_cooldown_timer -= delta

	# 2. Handle flashlight flickering & random energy dips
	if flashlight:
		flicker_timer -= delta
		if flicker_timer <= 0.0:
			if randf() < 0.2:
				flashlight.energy = randf_range(0.0, 0.2)
				flicker_timer = randf_range(0.05, 0.15)
			else:
				flashlight.energy = randf_range(1.1, 1.2)
				flicker_timer = randf_range(0.2, 0.8)

	# 3. Handle panic audio and ticking clock synchronization
	if GlobalInventory and "time_remaining" in GlobalInventory:
		var t = GlobalInventory.time_remaining
		if t > 0.0 and t <= 10.0:
			if panic_audio and not panic_audio.playing:
				panic_audio.play()
			if has_node("ClockAudio") and not $ClockAudio.playing:
				$ClockAudio.play()
		else:
			# Stops the sound immediately at 0s AND stays silent after adding +30s
			if panic_audio and panic_audio.playing:
				panic_audio.stop()
			if has_node("ClockAudio") and $ClockAudio.playing:
				$ClockAudio.stop()

func _physics_process(_delta: float) -> void:
	get_input()
	
	# Start the countdown timer the moment any movement key is pressed
	if Input.is_action_pressed("A") or Input.is_action_pressed("D") or Input.is_action_pressed("W") or Input.is_action_pressed("S") or Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") != Vector2.ZERO:
		if GlobalInventory and GlobalInventory.has_method("start_timer_on_movement"):
			GlobalInventory.start_timer_on_movement()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			try_smack_flashlight()

func try_smack_flashlight() -> void:
	if smack_cooldown_timer > 0.0:
		return # On cooldown
		
	smack_cooldown_timer = smack_cooldown
	
	# Play smack sound with pitch variation
	if has_node("SmackAudio") and $SmackAudio.stream != null:
		$SmackAudio.pitch_scale = randf_range(0.9, 1.1)
		$SmackAudio.play()
		
	# Trigger visual flash and shake juice
	smack_flashlight_visual()
	
	# Temporarily boost flashlight energy back up
	if flashlight:
		flashlight.energy = 1.4
		flicker_timer = randf_range(0.5, 1.0)

func smack_flashlight_visual() -> void:
	if not flashlight:
		return
		
	var original_offset = flashlight.position
	
	# Create tween for flash burst and shake juice
	var tween = create_tween().set_parallel(true)
	tween.tween_property(flashlight, "energy", 1.8, 0.05)
	tween.chain().tween_property(flashlight, "energy", 1.2, 0.2)
	
	var shake_tween = create_tween()
	shake_tween.tween_property(flashlight, "position", original_offset + Vector2(randf_range(-4, 4), randf_range(-4, 4)), 0.04)
	shake_tween.tween_property(flashlight, "position", original_offset + Vector2(randf_range(-3, 3), randf_range(-3, 3)), 0.04)
	shake_tween.tween_property(flashlight, "position", original_offset + Vector2(randf_range(-2, 2), randf_range(-2, 2)), 0.04)
	shake_tween.tween_property(flashlight, "position", original_offset, 0.04)

func get_input() -> void:
	if Input.is_action_pressed("Shift"):
		speed = 130
	else:
		speed = 95
		
	if Input.is_action_pressed("D"):
		velocity.x = lerp(velocity.x, speed, acceleration)
		animated_sprite.play("walk")
		animated_sprite.flip_h = false
	elif Input.is_action_pressed("A"):
		velocity.x = lerp(velocity.x, -speed, acceleration)
		animated_sprite.play("walk")
		animated_sprite.flip_h = true
	else:
		velocity.x = lerp(velocity.x, 0.0, deceleration)

	if Input.is_action_pressed("S"):
		velocity.y = lerp(velocity.y, speed, acceleration)
		animated_sprite.play("walk")
	elif Input.is_action_pressed("W"):
		velocity.y = lerp(velocity.y, -speed, acceleration)
		animated_sprite.play("walk")
	else:
		velocity.y = lerp(velocity.y, 0.0, deceleration)
	
	if velocity.x == 0 and velocity.y == 0:
		animated_sprite.play("idle")
	
	move_and_slide()

func stop_panic_audio() -> void:
	if panic_audio and panic_audio.playing:
		panic_audio.stop()
	if has_node("ClockAudio") and $ClockAudio.playing:
		$ClockAudio.stop()
