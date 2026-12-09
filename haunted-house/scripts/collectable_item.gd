@tool
extends Area2D

@export var item_name: String = "Item"
@export var item_id: String = "" # <-- Add this unique ID for saving across levels!

@export var item_texture: Texture2D:
	set(value):
		item_texture = value
		if has_node("Sprite2D"):
			$Sprite2D.texture = item_texture

@export var pickup_sound: AudioStream

@export_group("Visual Polishes")
@export var enable_glow: bool = false
@export var glow_color: Color = Color(1.0, 0.85, 0.4)
@export var glow_energy: float = 0.8
@export var pulse_glow: bool = true

@export var enable_glint: bool = false
@export var glint_interval: float = 4.0

@export var enable_bobbing: bool = false
@export var enable_wiggle: bool = false

func _ready():
	# If this item was already collected in another room/visit, destroy it immediately
	if item_id != "" and GlobalInventory.has_picked_up(item_id):
		queue_free()
		return

	if item_texture and has_node("Sprite2D"):
		$Sprite2D.texture = item_texture
		
	# Don't run game animations inside the editor viewport
	if Engine.is_editor_hint():
		return
		
	if pickup_sound and has_node("PickupAudio"):
		$PickupAudio.stream = pickup_sound
		
	_setup_polishes()

func _setup_polishes():
	# 1. Fire-style Glow & Pulse (Ring Box, Golden Apple, Doll, Dress)
	if enable_glow and has_node("PointLight2D"):
		$PointLight2D.visible = true
		$PointLight2D.color = glow_color
		$PointLight2D.energy = glow_energy
		if pulse_glow:
			var glow_tween = create_tween().set_loops()
			glow_tween.tween_property($PointLight2D, "energy", glow_energy * 1.4, 1.0).set_trans(Tween.TRANS_SINE)
			glow_tween.tween_property($PointLight2D, "energy", glow_energy * 0.6, 1.0).set_trans(Tween.TRANS_SINE)

	# 2. Periodic Metallic Glint (Key, Bag of Cash)
	if enable_glint and has_node("Sprite2D"):
		var glint_tween = create_tween().set_loops()
		glint_tween.tween_interval(glint_interval)
		glint_tween.tween_property($Sprite2D, "modulate", Color(2.2, 2.2, 2.2), 0.12)
		glint_tween.tween_property($Sprite2D, "modulate", Color(1.0, 1.0, 1.0), 0.18)

	# 3. Gentle Floating Bob (Porcelain Doll, Dress)
	if enable_bobbing and has_node("Sprite2D"):
		var start_y = $Sprite2D.position.y
		var bob_tween = create_tween().set_loops()
		bob_tween.tween_property($Sprite2D, "position:y", start_y - 4.0, 1.2).set_trans(Tween.TRANS_SINE)
		bob_tween.tween_property($Sprite2D, "position:y", start_y, 1.2).set_trans(Tween.TRANS_SINE)

	# 4. Subtle Treasure Shake (Chest)
	if enable_wiggle and has_node("Sprite2D"):
		var wiggle_tween = create_tween().set_loops()
		wiggle_tween.tween_interval(3.0)
		wiggle_tween.tween_property($Sprite2D, "rotation_degrees", -4.0, 0.08)
		wiggle_tween.tween_property($Sprite2D, "rotation_degrees", 4.0, 0.08)
		wiggle_tween.tween_property($Sprite2D, "rotation_degrees", -3.0, 0.08)
		wiggle_tween.tween_property($Sprite2D, "rotation_degrees", 0.0, 0.08)

func _on_body_entered(body):
	if body.name == "Player" or body.is_in_group("player"):
		var inventory = get_tree().get_first_node_in_group("inventory_ui")
		if inventory and inventory.add_item(item_texture, item_name):
			
			# Save across rooms
			GlobalInventory.add_item({"name": item_name, "texture": item_texture})
			if item_id != "":
				GlobalInventory.mark_picked_up(item_id)
			
			# Disable collision immediately so it can't be triggered twice
			if has_node("CollisionShape2D"):
				$CollisionShape2D.set_deferred("disabled", true)
			
			# Turn off the light immediately if present
			if has_node("PointLight2D"):
				$PointLight2D.visible = false
			
			# Play the pickup sound
			if has_node("PickupAudio") and $PickupAudio.stream != null:
				$PickupAudio.play()
			
			# Smooth pickup animation: pop up and fade out instead of vanishing
			if has_node("Sprite2D"):
				var tween = create_tween().set_parallel(true)
				tween.tween_property($Sprite2D, "scale", $Sprite2D.scale * 1.35, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tween.tween_property($Sprite2D, "position:y", $Sprite2D.position.y - 12.0, 0.25)
				tween.tween_property($Sprite2D, "modulate:a", 0.0, 0.25)
				await tween.finished
			
			# Ensure audio finishes playing before freeing the node
			if has_node("PickupAudio") and $PickupAudio.playing:
				await $PickupAudio.finished
				
			queue_free()
