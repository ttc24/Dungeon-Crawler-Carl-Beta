extends Node
class_name Settings

## Comprehensive settings and accessibility system

signal settings_changed(setting_name: String, value: Variant)

# Settings categories
var display_settings := {
	"fullscreen": false,
	"window_scale": 1.0,
	"vsync": true,
	"show_fps": false,
	"colorblind_mode": false,
	"high_contrast": false,
	"ui_scale": 1.0,
	"text_size": "normal", # small, normal, large, huge
	"screen_shake": true,
	"particle_effects": true
}

var audio_settings := {
	"master_volume": 1.0,
	"sfx_volume": 1.0,
	"music_volume": 0.7,
	"ui_volume": 0.8,
	"mute_when_unfocused": true,
	"audio_descriptions": false
}

var gameplay_settings := {
	"auto_save": true,
	"auto_save_frequency": 300, # seconds
	"confirm_dangerous_actions": true,
	"show_damage_numbers": true,
	"animation_speed": 1.0,
	"turn_timer": false,
	"tutorial_hints": true,
	"inventory_auto_sort": false,
	"pause_on_focus_lost": true
}

var control_settings := {
	"mouse_controls": true,
	"keyboard_repeat_delay": 0.3,
	"gamepad_enabled": true,
	"custom_keybinds": {},
	"hold_to_move": false,
	"move_confirmation": false,
	"one_handed_mode": false
}

var accessibility_settings := {
	"screen_reader": false,
	"ui_narration": false,
	"high_contrast_ui": false,
	"large_cursors": false,
	"reduced_motion": false,
	"simplified_ui": false,
	"color_blind_assist": "none", # none, protanopia, deuteranopia, tritanopia
	"font_dyslexic": false,
	"auto_pause_combat": false,
	"extended_timeouts": false
}

const SETTINGS_FILE := "user://settings.cfg"

func _ready() -> void:
	load_settings()
	apply_all_settings()

func save_settings() -> void:
	var config := ConfigFile.new()
	
	# Save all setting categories
	_save_settings_category(config, "display", display_settings)
	_save_settings_category(config, "audio", audio_settings)
	_save_settings_category(config, "gameplay", gameplay_settings)
	_save_settings_category(config, "controls", control_settings)
	_save_settings_category(config, "accessibility", accessibility_settings)
	
	config.save(SETTINGS_FILE)
	print("Settings saved to: " + SETTINGS_FILE)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_FILE) != OK:
		print("No settings file found, using defaults")
		return
	
	# Load all setting categories
	_load_settings_category(config, "display", display_settings)
	_load_settings_category(config, "audio", audio_settings)
	_load_settings_category(config, "gameplay", gameplay_settings)
	_load_settings_category(config, "controls", control_settings)
	_load_settings_category(config, "accessibility", accessibility_settings)
	
	print("Settings loaded from: " + SETTINGS_FILE)

func _save_settings_category(config: ConfigFile, section: String, settings: Dictionary) -> void:
	for key in settings:
		config.set_value(section, key, settings[key])

func _load_settings_category(config: ConfigFile, section: String, settings: Dictionary) -> void:
	for key in settings:
		if config.has_section_key(section, key):
			settings[key] = config.get_value(section, key, settings[key])

func apply_all_settings() -> void:
	apply_display_settings()
	apply_audio_settings()
	apply_gameplay_settings()
	apply_control_settings()
	apply_accessibility_settings()

func apply_display_settings() -> void:
	# Fullscreen
	if display_settings.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	
	# VSync
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if display_settings.vsync else DisplayServer.VSYNC_DISABLED
	)
	
	# Window scale
	var base_size := Vector2i(800, 600)
	var new_size := Vector2i(base_size * display_settings.window_scale)
	if not display_settings.fullscreen:
		DisplayServer.window_set_size(new_size)
	
	# Apply colorblind settings to game
	Config.instance._data["colorblind_mode"] = display_settings.colorblind_mode

func apply_audio_settings() -> void:
	if Audio:
		Audio.set_master_volume(audio_settings.master_volume)
		Audio.set_sfx_volume(audio_settings.sfx_volume)
		Audio.set_music_volume(audio_settings.music_volume)
		
		# Mute when unfocused
		if audio_settings.mute_when_unfocused:
			get_tree().set_auto_accept_quit(true)

func apply_gameplay_settings() -> void:
	# Apply to game config
	Config.instance._data["key_repeat_delay"] = control_settings.keyboard_repeat_delay
	
	# Auto-save setup
	if gameplay_settings.auto_save:
		_setup_auto_save()

func apply_control_settings() -> void:
	# Update input repeat delay
	Input.set_use_accumulated_input(not control_settings.hold_to_move)

func apply_accessibility_settings() -> void:
	# High contrast mode
	if accessibility_settings.high_contrast_ui:
		_apply_high_contrast_theme()
	
	# Reduced motion
	if accessibility_settings.reduced_motion:
		display_settings.screen_shake = false
		display_settings.particle_effects = false
		gameplay_settings.animation_speed = 0.5

# Setting update functions
func set_setting(category: String, key: String, value: Variant) -> void:
	var settings_dict: Dictionary
	match category:
		"display":
			settings_dict = display_settings
		"audio":
			settings_dict = audio_settings
		"gameplay":
			settings_dict = gameplay_settings
		"controls":
			settings_dict = control_settings
		"accessibility":
			settings_dict = accessibility_settings
		_:
			print("Unknown settings category: " + category)
			return
	
	if settings_dict.has(key):
		settings_dict[key] = value
		settings_changed.emit(key, value)
		
		# Apply immediately for certain settings
		match category:
			"display":
				apply_display_settings()
			"audio":
				apply_audio_settings()
			"accessibility":
				apply_accessibility_settings()
	else:
		print("Unknown setting key: " + key + " in category: " + category)

func get_setting(category: String, key: String) -> Variant:
	match category:
		"display":
			return display_settings.get(key)
		"audio":
			return audio_settings.get(key)
		"gameplay":
			return gameplay_settings.get(key)
		"controls":
			return control_settings.get(key)
		"accessibility":
			return accessibility_settings.get(key)
		_:
			return null

func reset_to_defaults() -> void:
	print("Resetting all settings to defaults...")
	
	# Reset all categories to their initial values
	display_settings = {
		"fullscreen": false,
		"window_scale": 1.0,
		"vsync": true,
		"show_fps": false,
		"colorblind_mode": false,
		"high_contrast": false,
		"ui_scale": 1.0,
		"text_size": "normal",
		"screen_shake": true,
		"particle_effects": true
	}
	
	audio_settings = {
		"master_volume": 1.0,
		"sfx_volume": 1.0,
		"music_volume": 0.7,
		"ui_volume": 0.8,
		"mute_when_unfocused": true,
		"audio_descriptions": false
	}
	
	gameplay_settings = {
		"auto_save": true,
		"auto_save_frequency": 300,
		"confirm_dangerous_actions": true,
		"show_damage_numbers": true,
		"animation_speed": 1.0,
		"turn_timer": false,
		"tutorial_hints": true,
		"inventory_auto_sort": false,
		"pause_on_focus_lost": true
	}
	
	control_settings = {
		"mouse_controls": true,
		"keyboard_repeat_delay": 0.3,
		"gamepad_enabled": true,
		"custom_keybinds": {},
		"hold_to_move": false,
		"move_confirmation": false,
		"one_handed_mode": false
	}
	
	accessibility_settings = {
		"screen_reader": false,
		"ui_narration": false,
		"high_contrast_ui": false,
		"large_cursors": false,
		"reduced_motion": false,
		"simplified_ui": false,
		"color_blind_assist": "none",
		"font_dyslexic": false,
		"auto_pause_combat": false,
		"extended_timeouts": false
	}
	
	apply_all_settings()
	save_settings()

func _setup_auto_save() -> void:
	if get_tree():
		var timer := Timer.new()
		timer.wait_time = gameplay_settings.auto_save_frequency
		timer.timeout.connect(_auto_save)
		timer.autostart = true
		add_child(timer)

func _auto_save() -> void:
	print("Auto-saving game...")
	# Auto-save would integrate with the existing Save system
	# This is a placeholder for the actual auto-save logic

func _apply_high_contrast_theme() -> void:
	# Apply high contrast theme to the game
	print("Applying high contrast theme...")
	# This would modify the game's visual theme

func get_keybind_for_action(action: String) -> Array[InputEvent]:
	if control_settings.custom_keybinds.has(action):
		return control_settings.custom_keybinds[action]
	else:
		return InputMap.action_get_events(action)

func set_custom_keybind(action: String, events: Array[InputEvent]) -> void:
	control_settings.custom_keybinds[action] = events
	
	# Clear existing mapping
	InputMap.action_erase_events(action)
	
	# Add new events
	for event in events:
		InputMap.action_add_event(action, event)
	
	save_settings()

func export_settings() -> String:
	var export_data := {
		"display": display_settings,
		"audio": audio_settings,
		"gameplay": gameplay_settings,
		"controls": control_settings,
		"accessibility": accessibility_settings,
		"export_date": Time.get_datetime_string_from_system(),
		"game_version": ProjectSettings.get_setting("application/config/version", "1.0")
	}
	
	return JSON.stringify(export_data, "\t")

func import_settings(json_string: String) -> bool:
	var json := JSON.new()
	var result := json.parse(json_string)
	
	if result != OK:
		print("Failed to parse settings JSON")
		return false
	
	var imported_data := json.data
	if typeof(imported_data) != TYPE_DICTIONARY:
		print("Invalid settings format")
		return false
	
	# Import each category if present
	if imported_data.has("display"):
		_merge_settings(display_settings, imported_data.display)
	if imported_data.has("audio"):
		_merge_settings(audio_settings, imported_data.audio)
	if imported_data.has("gameplay"):
		_merge_settings(gameplay_settings, imported_data.gameplay)
	if imported_data.has("controls"):
		_merge_settings(control_settings, imported_data.controls)
	if imported_data.has("accessibility"):
		_merge_settings(accessibility_settings, imported_data.accessibility)
	
	apply_all_settings()
	save_settings()
	print("Settings imported successfully!")
	return true

func _merge_settings(target: Dictionary, source: Dictionary) -> void:
	for key in source:
		if target.has(key):
			target[key] = source[key]

# Accessibility helpers
func get_readable_setting_name(category: String, key: String) -> String:
	var readable_names := {
		"display": {
			"fullscreen": "Full Screen Mode",
			"window_scale": "Window Size",
			"vsync": "Vertical Sync",
			"show_fps": "Show FPS Counter",
			"colorblind_mode": "Colorblind Support",
			"high_contrast": "High Contrast Mode",
			"ui_scale": "Interface Size",
			"text_size": "Text Size",
			"screen_shake": "Screen Shake Effects",
			"particle_effects": "Particle Effects"
		},
		"audio": {
			"master_volume": "Master Volume",
			"sfx_volume": "Sound Effects Volume",
			"music_volume": "Music Volume",
			"ui_volume": "Interface Sounds Volume",
			"mute_when_unfocused": "Mute When Minimized",
			"audio_descriptions": "Audio Descriptions"
		},
		"accessibility": {
			"screen_reader": "Screen Reader Support",
			"ui_narration": "Interface Narration",
			"high_contrast_ui": "High Contrast Interface",
			"large_cursors": "Large Cursor",
			"reduced_motion": "Reduce Motion Effects",
			"simplified_ui": "Simplified Interface",
			"color_blind_assist": "Color Blind Assistance",
			"font_dyslexic": "Dyslexia-Friendly Font"
		}
	}
	
	if readable_names.has(category) and readable_names[category].has(key):
		return readable_names[category][key]
	else:
		return key.capitalize().replace("_", " ")

func get_setting_description(category: String, key: String) -> String:
	var descriptions := {
		"display": {
			"colorblind_mode": "Adjusts colors to be more distinguishable for colorblind players",
			"high_contrast": "Increases contrast for better visibility",
			"screen_shake": "Visual feedback when taking damage or performing actions"
		},
		"accessibility": {
			"reduced_motion": "Reduces or disables motion effects that may cause motion sickness",
			"simplified_ui": "Reduces visual clutter and focuses on essential elements",
			"color_blind_assist": "Provides alternative visual indicators for color-coded information"
		}
	}
	
	if descriptions.has(category) and descriptions[category].has(key):
		return descriptions[category][key]
	else:
		return "No description available"