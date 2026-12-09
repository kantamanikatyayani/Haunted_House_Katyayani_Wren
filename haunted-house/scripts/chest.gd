extends Area2D

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var prompt_label: Label = $PromptLabel

@export var open_sound: AudioStream
@export var prompt_text: String = "Press [Space]"
@export_multiline var book_pages: Array[String] = [
	"You pry open the dusty wooden chest and find a worn leather journal inside...",
	"You flip open the pages and read the warning written in faded ink:",
	"'Midnight approaches, and the doors are sealed. Find all the hidden treasures scattered across the house before the clock strikes twelve, or you will be trapped here forever!'"
]

var player_in_range: bool = false
var is_opened: bool = false

func _ready() -> void:
	if prompt_label:
		prompt_label.text = prompt_text
		prompt_label.visible = false

	# Ensure the chest starts in its closed state
	if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("closed"):
		anim_sprite.play("closed")

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		player_in_range = true
		if not is_opened and prompt_label:
			prompt_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		player_in_range = false
		if prompt_label:
			prompt_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	# Checks if the player presses interact (E, Space, or Enter)
	var pressed_interact = event.is_action_pressed("ui_accept")
	if InputMap.has_action("interact"):
		pressed_interact = pressed_interact or event.is_action_pressed("interact")
		
	if player_in_range and not is_opened and pressed_interact:
		get_viewport().set_input_as_handled()
		open_chest()

func open_chest() -> void:
	is_opened = true
	if prompt_label:
		prompt_label.visible = false
	
	# Play the chest opening + book animation
	if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("open"):
		anim_sprite.play("open")
		
	# Play opening sound if attached
	if open_sound and audio_player:
		audio_player.stream = open_sound
		audio_player.play()
		
	# Wait until the animation finishes showing the book
	await anim_sprite.animation_finished
	
	# Trigger your dialogue box system to show the instructions
	var dialogue_box = get_tree().get_first_node_in_group("dialogue_box")
	if dialogue_box:
		dialogue_box.start_dialogue(book_pages)
	else:
		print("Journal read: Find all treasures before midnight!")
