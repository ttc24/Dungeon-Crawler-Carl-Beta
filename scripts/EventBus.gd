extends Node

## Global event bus for decoupled system communication
## Reduces direct dependencies between game systems and improves maintainability

# =============================================================================
# PLAYER EVENTS
# =============================================================================

## Emitted when player moves to a new room
signal player_moved(new_position: Vector2i)

## Emitted when player enters combat
signal combat_started(player_data: Dictionary, enemy_data: Dictionary)

## Emitted when combat ends
signal combat_ended(result: Dictionary)

## Emitted when player dies
signal player_died(cause: String)

## Emitted when player levels up
signal player_leveled_up(new_level: int, stat_gains: Dictionary)

## Emitted when player's HP changes
signal player_hp_changed(new_hp: int, max_hp: int)

# =============================================================================
# FLOOR/DUNGEON EVENTS
# =============================================================================

## Emitted when entering a new floor
signal floor_entered(floor_number: int)

## Emitted when floor generation completes
signal floor_generated(floor_data: Dictionary)

## Emitted when boss room is entered
signal boss_room_entered(boss_data: Dictionary)

## Emitted when floor is completed
signal floor_completed(floor_number: int, completion_data: Dictionary)

## Emitted when game is completed
signal game_completed(final_stats: Dictionary)

# =============================================================================
# ITEM/INVENTORY EVENTS
# =============================================================================

## Emitted when player picks up an item
signal item_picked_up(item_data: Dictionary)

## Emitted when player equips an item
signal item_equipped(item_data: Dictionary, slot: String)

## Emitted when player uses a consumable item
signal item_used(item_data: Dictionary)

## Emitted when inventory changes
signal inventory_changed(inventory_data: Array)

# =============================================================================
# UI EVENTS
# =============================================================================

## Emitted when game needs to show a message to player
signal message_displayed(message: String, type: String)

## Emitted when UI needs to be updated
signal ui_update_requested(data: Dictionary)

## Emitted when menu state changes
signal menu_state_changed(menu_name: String, is_open: bool)

# =============================================================================
# GAME STATE EVENTS
# =============================================================================

## Emitted when game is saved
signal game_saved(save_data: Dictionary)

## Emitted when game is loaded
signal game_loaded(save_data: Dictionary)

## Emitted when game is paused/unpaused
signal game_paused(is_paused: bool)

## Emitted when settings change
signal settings_changed(setting_name: String, new_value: Variant)

# =============================================================================
# AUDIO EVENTS
# =============================================================================

## Emitted to request audio playback
signal audio_requested(sound_id: String, volume: float, pitch: float)

## Emitted to request music change
signal music_requested(track_id: String, fade_time: float)

## Emitted when audio settings change
signal audio_settings_changed(master_volume: float, sfx_volume: float, music_volume: float)

# =============================================================================
# ERROR/DEBUG EVENTS
# =============================================================================

## Emitted when a system error occurs
signal system_error(system_name: String, error_message: String)

## Emitted for debug information
signal debug_message(message: String, level: String)

## Emitted when performance issues are detected
signal performance_warning(system_name: String, issue_description: String)

# =============================================================================
# UTILITY FUNCTIONS
# =============================================================================

## Emit a message with optional type classification
func emit_message(message: String, type: String = "info") -> void:
	message_displayed.emit(message, type)

## Emit UI update with data
func emit_ui_update(update_data: Dictionary) -> void:
	ui_update_requested.emit(update_data)

## Emit error with system context
func emit_system_error(system: String, error: String) -> void:
	system_error.emit(system, error)
	push_error("[%s] %s" % [system, error])

## Emit debug information
func emit_debug(message: String, level: String = "info") -> void:
	debug_message.emit(message, level)
	if level == "warning":
		push_warning(message)
	elif level == "error":
		push_error(message)

## Emit performance warning
func emit_performance_warning(system: String, issue: String) -> void:
	performance_warning.emit(system, issue)
	push_warning("[Performance] %s: %s" % [system, issue])

# =============================================================================
# CONNECTION HELPERS
# =============================================================================

## Helper to safely connect signals with error handling
func safe_connect(signal_name: Signal, target: Callable, flags: int = 0) -> bool:
	if signal_name.is_connected(target):
		push_warning("Signal already connected: %s" % signal_name)
		return false
	
	var error = signal_name.connect(target, flags)
	if error != OK:
		push_error("Failed to connect signal: %s (Error code: %d)" % [signal_name, error])
		return false
	
	return true

## Helper to safely disconnect signals
func safe_disconnect(signal_name: Signal, target: Callable) -> bool:
	if not signal_name.is_connected(target):
		push_warning("Signal not connected: %s" % signal_name)
		return false
	
	signal_name.disconnect(target)
	return true

# =============================================================================
# EVENT BATCHING (Performance optimization)
# =============================================================================

## Batch multiple UI updates into a single event to improve performance
var _ui_update_batch: Dictionary = {}
var _batch_timer: Timer

func _ready() -> void:
	# Initialize batch timer for UI updates
	_batch_timer = Timer.new()
	_batch_timer.wait_time = 0.016  # ~60 FPS
	_batch_timer.timeout.connect(_flush_ui_batch)
	add_child(_batch_timer)

## Add data to UI update batch
func batch_ui_update(key: String, value: Variant) -> void:
	_ui_update_batch[key] = value
	if not _batch_timer.is_stopped():
		_batch_timer.start()

## Flush batched UI updates
func _flush_ui_batch() -> void:
	if _ui_update_batch.size() > 0:
		ui_update_requested.emit(_ui_update_batch.duplicate())
		_ui_update_batch.clear()
	_batch_timer.stop()

# =============================================================================
# EVENT LOGGING (Debug feature)
# =============================================================================

var _event_log_enabled: bool = false
var _event_log: Array[String] = []
const MAX_EVENT_LOG_SIZE: int = 1000

## Enable/disable event logging for debugging
func set_event_logging(enabled: bool) -> void:
	_event_log_enabled = enabled
	if not enabled:
		_event_log.clear()

## Log an event if logging is enabled
func _log_event(event_name: String, data: String = "") -> void:
	if not _event_log_enabled:
		return
	
	var timestamp = Time.get_ticks_msec()
	var log_entry = "[%d] %s: %s" % [timestamp, event_name, data]
	
	_event_log.append(log_entry)
	
	# Keep log size manageable
	if _event_log.size() > MAX_EVENT_LOG_SIZE:
		_event_log.pop_front()

## Get recent event log entries
func get_event_log(count: int = 50) -> Array[String]:
	var start_index = max(0, _event_log.size() - count)
	return _event_log.slice(start_index)