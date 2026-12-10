extends Node

signal time_updated(seconds_left: float)
signal game_won
signal time_expired_choice
signal game_lost

const TOTAL_ITEMS_NEEDED: int = 6
@export var time_limit: float = 120.0

var time_remaining: float = 120.0
var is_timer_running: bool = false
var has_started_moving: bool = false
var is_game_over: bool = false
var has_used_extra_time: bool = false

var collected_items: Array = []
var picked_up_ids: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	time_remaining = time_limit

func start_timer_on_movement() -> void:
	if not has_started_moving and not is_game_over:
		has_started_moving = true
		is_timer_running = true

func _process(delta: float) -> void:
	if get_tree().paused or not is_timer_running or is_game_over:
		return
		
	time_remaining -= delta
	time_updated.emit(max(time_remaining, 0.0))
	
	if time_remaining <= 0.0:
		time_remaining = 0.0
		is_timer_running = false
		is_game_over = true
		get_tree().paused = true
		
		if collected_items.size() >= TOTAL_ITEMS_NEEDED:
			game_won.emit()
		elif not has_used_extra_time:
			time_expired_choice.emit()
		else:
			game_lost.emit()

func add_item(item_data) -> void:
	if is_game_over:
		return
	collected_items.append(item_data)
	
	if collected_items.size() >= TOTAL_ITEMS_NEEDED:
		is_timer_running = false
		is_game_over = true
		game_won.emit()
		get_tree().paused = true

func add_extra_time(seconds: float) -> void:
	has_used_extra_time = true
	time_remaining += seconds
	is_game_over = false       # Clear the game over lock so gameplay resumes
	is_timer_running = true    # Ensure the countdown timer is active again
	get_tree().paused = false  # Unpause the scene tree

func has_picked_up(item_id: String) -> bool:
	return item_id in picked_up_ids

func mark_picked_up(item_id: String) -> void:
	if not item_id in picked_up_ids:
		picked_up_ids.append(item_id)

func reset_game() -> void:
	collected_items.clear()
	picked_up_ids.clear()
	time_remaining = time_limit
	has_started_moving = false
	is_timer_running = false
	is_game_over = false
	has_used_extra_time = false
	get_tree().paused = false
