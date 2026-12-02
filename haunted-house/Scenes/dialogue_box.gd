extends CanvasLayer

@onready var text_label: Label = $PanelContainer/Label

var pages: Array[String] = []
var current_page: int = 0

func _ready() -> void:
	visible = false

func start_dialogue(new_pages: Array[String]) -> void:
	pages = new_pages
	current_page = 0
	visible = true
	get_tree().paused = true # Pause game so the player doesn't wander off while reading
	_show_page()

func _show_page() -> void:
	if current_page < pages.size():
		text_label.text = pages[current_page] + "\n\n[Press Space / Enter to continue]"
	else:
		visible = false
		get_tree().paused = false # Unpause when finished reading

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
		
	var next_pressed = event.is_action_pressed("ui_accept")
	if InputMap.has_action("interact"):
		next_pressed = next_pressed or event.is_action_pressed("interact")
		
	if next_pressed:
		current_page += 1
		_show_page()
		get_viewport().set_input_as_handled()
