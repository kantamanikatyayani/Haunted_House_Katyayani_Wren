extends CanvasLayer

@onready var inventory_panel = $TextureRect # Your inventory grid panel
@onready var slots = $TextureRect/GridContainer.get_children()
@onready var notification_box = $PickupNotification
@onready var notif_icon = $PickupNotification/HBoxContainer/ItemIcon
@onready var notif_label = $PickupNotification/HBoxContainer/ItemLabel

# Timer and End-of-Game UI nodes
@onready var timer_label = $TimerLabel
@onready var win_screen = $WinScreen
@onready var time_expired_screen = $TimeExpiredScreen # Shows "+30s" or "Main Menu" buttons
@onready var lose_screen = $LoseScreen                # Added: Triggers when final extra time expires

var notif_tween: Tween

func _ready():
	# Start with the inventory grid, pickup toast, and end screens hidden
	inventory_panel.visible = false
	notification_box.visible = false
	notification_box.modulate.a = 0.0
	win_screen.visible = false
	time_expired_screen.visible = false
	lose_screen.visible = false # Added: Ensure LoseScreen is hidden initially
	
	for slot in slots:
		_set_slot_texture(slot, null)
	
	# Load previously collected items from GlobalInventory across scene/room changes
	for item in GlobalInventory.collected_items:
		var tex = item
		if item is Dictionary and item.has("texture"):
			tex = item["texture"]
			
		for slot in slots:
			if _get_slot_texture(slot) == null:
				_set_slot_texture(slot, tex)
				break

	# Connect to GlobalInventory timer, win, choice, and lose signals
	GlobalInventory.time_updated.connect(_on_time_updated)
	GlobalInventory.game_won.connect(_on_game_won)
	GlobalInventory.time_expired_choice.connect(_on_time_expired_choice)
	GlobalInventory.game_lost.connect(_on_game_lost) # Added: Connect lose signal
	
	# Initialize the timer label with the current remaining time
	_on_time_updated(GlobalInventory.time_remaining)

func _input(event):
	# Toggle the inventory grid open/closed with 'I' or the input action
	if not GlobalInventory.is_game_over:
		if event.is_action_pressed("inventory") or (event is InputEventKey and event.pressed and event.keycode == KEY_I):
			inventory_panel.visible = not inventory_panel.visible

func add_item(item_texture: Texture2D, item_name: String = "Item") -> bool:
	if item_texture == null:
		return false
	for slot in slots:
		if _get_slot_texture(slot) == null:
			_set_slot_texture(slot, item_texture)
			show_pickup_notification(item_texture, item_name)
			return true
	return false

func show_pickup_notification(item_texture: Texture2D, item_name: String):
	notif_icon.texture = item_texture
	notif_label.text = item_name + " Acquired!"
	notification_box.visible = true
	
	if notif_tween:
		notif_tween.kill()
		
	notif_tween = create_tween()
	notif_tween.tween_property(notification_box, "modulate:a", 1.0, 0.2)
	notif_tween.tween_interval(2.0)
	notif_tween.tween_property(notification_box, "modulate:a", 0.0, 0.4)
	notif_tween.tween_callback(func(): notification_box.visible = false)

# --- Timer & Choice UI Handlers ---

func _on_time_updated(seconds_left: float) -> void:
	var mins: int = int(seconds_left) / 60
	var secs: int = int(seconds_left) % 60
	timer_label.text = "%02d:%02d" % [mins, secs]

func _on_game_won() -> void:
	inventory_panel.visible = false
	win_screen.visible = true

func _on_time_expired_choice() -> void:
	inventory_panel.visible = false
	win_screen.visible = false
	lose_screen.visible = false
	time_expired_screen.visible = true

func _on_game_lost() -> void:
	inventory_panel.visible = false
	win_screen.visible = false
	time_expired_screen.visible = false
	lose_screen.visible = true

# Connect your "+30 Seconds" Button's pressed() signal to this function:
func _on_add_time_button_pressed() -> void:
	print("--- BUTTON CLICKED ---")
	if time_expired_screen:
		print("TimeExpiredScreen node found! Hiding now...")
		time_expired_screen.visible = false
	else:
		print("ERROR: time_expired_screen is NULL!")
	
	get_tree().paused = false
	GlobalInventory.add_extra_time(30.0)

# Connect your "Main Menu" / "Start Over" Button's pressed() signal to this function:
func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false # Ensure pause is lifted when returning to menu
	GlobalInventory.reset_game()
	get_tree().change_scene_to_file("res://Scenes/Menu.tscn") # Replace with your main menu scene path

# --- Slot Helpers ---

func _get_slot_texture(slot: Node) -> Texture2D:
	if slot is TextureRect:
		return slot.texture
	for child in slot.get_children():
		if child is TextureRect:
			return child.texture
	return null

func _set_slot_texture(slot: Node, tex: Texture2D) -> void:
	if slot is TextureRect:
		slot.texture = tex
		return
	for child in slot.get_children():
		if child is TextureRect:
			child.texture = tex
			return
