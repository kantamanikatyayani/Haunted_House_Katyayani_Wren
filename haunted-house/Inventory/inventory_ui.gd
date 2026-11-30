extends Control

@onready var inventory_panel = $TextureRect # Your inventory grid panel
@onready var slots = $TextureRect/GridContainer.get_children()
@onready var notification_box = $PickupNotification
@onready var notif_icon = $PickupNotification/HBoxContainer/ItemIcon
@onready var notif_label = $PickupNotification/HBoxContainer/ItemLabel

var notif_tween: Tween

func _ready():
	# Start with ONLY the inventory grid hidden on start
	inventory_panel.visible = false
	notification_box.visible = false
	notification_box.modulate.a = 0.0
	
	for slot in slots:
		_set_slot_texture(slot, null)

func _input(event):
	# Press 'I' to toggle ONLY the inventory grid open/closed
	if event.is_action_pressed("inventory"):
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
