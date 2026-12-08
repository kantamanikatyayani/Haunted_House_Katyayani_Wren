#extends Area2D
#
#@export var note_title: String = "Torn Diary Page"
#@export var item_to_find: String = ""
#@export_multiline var note_text: String = "Write the room hint or lore here..."
#
#@onready var prompt_label: Label = $PromptLabel
#@onready var paper_audio: AudioStreamPlayer2D = $PaperAudio
#@onready var note_canvas: CanvasLayer = $NoteCanvas
#@onready var note_panel: PanelContainer = $NoteCanvas/NotePanel
#@onready var title_label: Label = $NoteCanvas/NotePanel/MarginContainer/VBoxContainer/TitleLabel
#@onready var body_label: Label = $NoteCanvas/NotePanel/MarginContainer/VBoxContainer/BodyLabel
#@onready var close_hint: Label = $NoteCanvas/NotePanel/MarginContainer/VBoxContainer/CloseHint
#
#var player_in_range: bool = false
#var is_reading: bool = false
#var _tween: Tween
#
#
#func _ready() -> void:
	#process_mode = Node.PROCESS_MODE_ALWAYS
	#if note_canvas:
		#note_canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	#if note_panel:
		#note_panel.process_mode = Node.PROCESS_MODE_ALWAYS
		#note_panel.visible = false
#
	#if prompt_label:
		#prompt_label.visible = false
#
	#if close_hint:
		#close_hint.text = "[E] Close"
#
	#_refresh_note_content()
#
	#if not body_entered.is_connected(_on_body_entered):
		#body_entered.connect(_on_body_entered)
	#if not body_exited.is_connected(_on_body_exited):
		#body_exited.connect(_on_body_exited)
#
#
#func _refresh_note_content() -> void:
	#if title_label:
		#title_label.text = note_title
#
	#var clean_item := item_to_find.strip_edges()
	#var clean_lore := note_text.strip_edges()
#
	#if body_label:
		#if clean_item != "" and clean_lore != "":
			#body_label.text = "Find: %s\n\n%s" % [clean_item, clean_lore]
		#elif clean_item != "":
			#body_label.text = "Find: %s" % clean_item
		#else:
			#body_label.text = clean_lore
#
#
#func _on_body_entered(body: Node2D) -> void:
	#if body.name == "Player" or body.is_in_group("player"):
		#player_in_range = true
		#if not is_reading and prompt_label:
			#prompt_label.visible = true
#
#
#func _on_body_exited(body: Node2D) -> void:
	#if body.name == "Player" or body.is_in_group("player"):
		#player_in_range = false
		#if prompt_label:
			#prompt_label.visible = false
		#if is_reading:
			#close_note()
#
#
#func _unhandled_input(event: InputEvent) -> void:
	#if event is InputEventKey and event.pressed and not event.echo:
		#if event.keycode == KEY_E:
			#if is_reading:
				#get_viewport().set_input_as_handled()
				#close_note()
			#elif player_in_range:
				#get_viewport().set_input_as_handled()
				#open_note()
#
#
#func open_note() -> void:
	#if not note_panel:
		#return
#
	#is_reading = true
	#if prompt_label:
		#prompt_label.visible = false
#
	#_refresh_note_content()
#
	#note_panel.visible = true
	#note_panel.modulate.a = 0.0
	#note_panel.scale = Vector2(0.82, 0.82)
#
	#await get_tree().process_frame
	#note_panel.pivot_offset = note_panel.size * 0.5
#
	#if paper_audio and paper_audio.stream != null:
		#paper_audio.play()
#
	#if _tween and _tween.is_valid():
		#_tween.kill()
#
	#_tween = create_tween().set_parallel(true)
	#_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	#_tween.tween_property(note_panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	#_tween.tween_property(note_panel, "modulate:a", 1.0, 0.14)
#
	#get_tree().paused = true
#
#
#func close_note() -> void:
	#is_reading = false
	#get_tree().paused = false
#
	#if player_in_range and prompt_label:
		#prompt_label.visible = true
#
	#if not note_panel:
		#return
#
	#if _tween and _tween.is_valid():
		#_tween.kill()
#
	#_tween = create_tween().set_parallel(true)
	#_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	#_tween.tween_property(note_panel, "scale", Vector2(0.88, 0.88), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	#_tween.tween_property(note_panel, "modulate:a", 0.0, 0.12)
	#_tween.chain().tween_callback(func() -> void:
		#if not is_reading and note_panel:
			#note_panel.visible = false
	#)
extends Area2D

@export var note_title: String = "Torn Diary Page"
@export var item_to_find: String = ""
@export_multiline var note_text: String = "Write the room hint or lore here..."
@export var open_anim_name: String = "default"
@export var wait_for_scroll_anim: bool = true

@onready var scroll_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var prompt_label: Label = $PromptLabel
@onready var paper_audio: AudioStreamPlayer2D = $PaperAudio
@onready var note_canvas: CanvasLayer = $NoteCanvas
@onready var note_panel: PanelContainer = $NoteCanvas/NotePanel
@onready var title_label: Label = $NoteCanvas/NotePanel/MarginContainer/VBoxContainer/TitleLabel
@onready var body_label: Label = $NoteCanvas/NotePanel/MarginContainer/VBoxContainer/BodyLabel
@onready var close_hint: Label = $NoteCanvas/NotePanel/MarginContainer/VBoxContainer/CloseHint

var player_in_range: bool = false
var is_reading: bool = false
var _is_opening: bool = false
var _tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	if scroll_sprite:
		scroll_sprite.process_mode = Node.PROCESS_MODE_ALWAYS
		if scroll_sprite.sprite_frames and scroll_sprite.sprite_frames.has_animation(open_anim_name):
			scroll_sprite.stop()
			scroll_sprite.frame = 0

	if note_canvas:
		note_canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	if note_panel:
		note_panel.process_mode = Node.PROCESS_MODE_ALWAYS
		note_panel.visible = false

	if prompt_label:
		prompt_label.visible = false

	if close_hint:
		close_hint.text = "[E] Close"

	_refresh_note_content()

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


func _refresh_note_content() -> void:
	if title_label:
		title_label.text = note_title

	var clean_item := item_to_find.strip_edges()
	var clean_lore := note_text.strip_edges()

	if body_label:
		if clean_item != "" and clean_lore != "":
			body_label.text = "Find: %s\n\n%s" % [clean_item, clean_lore]
		elif clean_item != "":
			body_label.text = "Find: %s" % clean_item
		else:
			body_label.text = clean_lore


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		player_in_range = true
		if not is_reading and not _is_opening and prompt_label:
			prompt_label.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		player_in_range = false
		if prompt_label:
			prompt_label.visible = false
		if is_reading or _is_opening:
			close_note()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			if is_reading:
				get_viewport().set_input_as_handled()
				close_note()
			elif player_in_range and not _is_opening:
				get_viewport().set_input_as_handled()
				open_note()


func open_note() -> void:
	if not note_panel or _is_opening or is_reading:
		return

	_is_opening = true
	if prompt_label:
		prompt_label.visible = false

	_refresh_note_content()
	get_tree().paused = true

	if paper_audio and paper_audio.stream != null:
		paper_audio.play()

	if scroll_sprite and scroll_sprite.sprite_frames and scroll_sprite.sprite_frames.has_animation(open_anim_name):
		scroll_sprite.stop()
		scroll_sprite.frame = 0
		scroll_sprite.play(open_anim_name)
		if wait_for_scroll_anim:
			await scroll_sprite.animation_finished

	if not _is_opening:
		return

	is_reading = true
	_is_opening = false

	note_panel.visible = true
	note_panel.modulate.a = 0.0
	note_panel.scale = Vector2(0.45, 0.45)

	await get_tree().process_frame
	note_panel.pivot_offset = note_panel.size * 0.5

	if _tween and _tween.is_valid():
		_tween.kill()

	_tween = create_tween().set_parallel(true)
	_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(note_panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(note_panel, "modulate:a", 1.0, 0.16)


func close_note() -> void:
	_is_opening = false
	is_reading = false
	get_tree().paused = false

	if scroll_sprite and scroll_sprite.sprite_frames and scroll_sprite.sprite_frames.has_animation(open_anim_name):
		scroll_sprite.stop()
		scroll_sprite.frame = 0

	if player_in_range and prompt_label:
		prompt_label.visible = true

	if not note_panel:
		return

	if _tween and _tween.is_valid():
		_tween.kill()

	_tween = create_tween().set_parallel(true)
	_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(note_panel, "scale", Vector2(0.88, 0.88), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_property(note_panel, "modulate:a", 0.0, 0.12)
	_tween.chain().tween_callback(func() -> void:
		if not is_reading and note_panel:
			note_panel.visible = false
	)
	
